if ($script:DotsHelperLoaded) { return }
$script:DotsHelperLoaded = $true

$ErrorActionPreference = 'Stop'

$script:DotsRoot = if ($env:DOTS_ROOT) { $env:DOTS_ROOT } else { Split-Path -Parent $PSScriptRoot }
$script:DryRun = ($env:DOTS_DRY_RUN -eq '1')
$script:BackupDir = if ($env:DOTS_BACKUP_DIR) { $env:DOTS_BACKUP_DIR } else {
    Join-Path (Join-Path $HOME '.dotfiles-backup') (Get-Date -Format 'yyyyMMdd-HHmmss')
}
$env:DOTS_ROOT = $script:DotsRoot
$env:DOTS_BACKUP_DIR = $script:BackupDir

# Run report state. Global on purpose: every module dot-sources this file into its own scope.
if (-not $global:DotsReport) {
    $global:DotsReport = @{
        Started       = Get-Date
        CurrentModule = ''
        Modules       = (New-Object System.Collections.Generic.List[object])
        Packages      = (New-Object System.Collections.Generic.List[object])
        Notes         = (New-Object System.Collections.Generic.List[object])
    }
}
function Add-ReportNote {
    param([string]$Level, [string]$Message)
    if (-not $global:DotsReport) { return }
    $global:DotsReport.Notes.Add([pscustomobject]@{ Level = $Level; Module = $global:DotsReport.CurrentModule; Message = $Message })
}
function Add-ReportPackage {
    param([string]$Id, [string]$Source, [string]$Status, [double]$Seconds = 0)
    if (-not $global:DotsReport) { return }
    $global:DotsReport.Packages.Add([pscustomobject]@{ Id = $Id; Source = $Source; Status = $Status; Seconds = [math]::Round($Seconds) })
}

function Write-Step { param([string]$Message) Write-Host ''; Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Info { param([string]$Message) Write-Host "  $Message" }
function Write-Ok { param([string]$Message) Write-Host "  [ok] $Message" -ForegroundColor Green }
# "  <label> <name>" with the package name in its own colour, so ids stand out from the surrounding text
function Write-Named {
    param([string]$Label, [string]$Name, [string]$Tick = ' ', [ConsoleColor]$TickColor = [ConsoleColor]::Gray)
    Write-Host "  $Tick " -NoNewline -ForegroundColor $TickColor
    Write-Host "$Label " -NoNewline
    Write-Host $Name -ForegroundColor Magenta
}
function Write-Warn { param([string]$Message) Add-ReportNote 'warn' $Message; Write-Host "  [!] $Message" -ForegroundColor Yellow }
function Write-Fail { param([string]$Message) Add-ReportNote 'error' $Message; Write-Host "  [x] $Message" -ForegroundColor Red }

function Test-IsWindowsHost {
    if (Get-Variable -Name IsWindows -ErrorAction SilentlyContinue) { return [bool]$IsWindows }
    return $true
}

function Test-DryRun { return $script:DryRun }

function Test-Command {
    param([Parameter(Mandatory)][string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Invoke-Dots {
    param(
        [Parameter(Mandatory)][string]$Description,
        [Parameter(Mandatory)][scriptblock]$Action
    )
    if ($script:DryRun) {
        Write-Host "    [dry-run] $Description"
        return
    }
    & $Action
}

function Update-SessionPath {
    if (-not (Test-IsWindowsHost)) { return }
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = (@($machine, $user) | Where-Object { $_ }) -join ';'
}

function Get-PackageList {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path $Path)) { throw "package list not found: $Path" }
    Get-Content $Path | ForEach-Object { ($_ -replace '#.*$', '').Trim() } | Where-Object { $_ }
}

# Windows PowerShell 5.1 turns a native command's stderr into a terminating error under
# $ErrorActionPreference = 'Stop' (code, gh and node all print warnings there). This runs it without that
# and returns the exit code.
function Invoke-Native {
    param([Parameter(Mandatory)][scriptblock]$Script)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $script:NativeOutput = (& $Script 2>&1 | Out-String) } finally { $ErrorActionPreference = $previous }
    return $LASTEXITCODE
}

function Test-WingetPackage {
    param([Parameter(Mandatory)][string]$Id)
    try {
        $winget = Get-WingetExe
        $code = Invoke-Native { & $winget list --id $Id --exact --source winget --accept-source-agreements }
    } catch {
        return $false
    }
    return ($code -eq 0 -and $script:NativeOutput -match [regex]::Escape($Id))
}

# winget sometimes cannot install PowerShell 7; fall back to the MSI from GitHub
function Install-PowerShell7Msi {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $release = Invoke-RestMethod -UseBasicParsing -Uri 'https://api.github.com/repos/PowerShell/PowerShell/releases/latest'
    $asset = $release.assets | Where-Object { $_.name -match 'win-x64\.msi$' } | Select-Object -First 1
    if (-not $asset) { throw 'no PowerShell 7 MSI found in the latest release' }
    $msi = Join-Path $env:TEMP $asset.name
    Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $msi
    $proc = Start-Process -FilePath msiexec.exe -Wait -PassThru -ArgumentList @('/i', "`"$msi`"", '/qn', 'ADD_PATH=1', 'REGISTER_MANIFEST=1', 'USE_MU=0', 'ENABLE_MU=0')
    Remove-Item -LiteralPath $msi -Force -ErrorAction SilentlyContinue
    if ($proc.ExitCode -ne 0 -and $proc.ExitCode -ne 3010) { throw "msiexec exited with $($proc.ExitCode)" }
}

# Path of a winget.exe that actually starts in this shell. The package-folder copy under Program Files\WindowsApps
# gives "Access is denied" in an elevated Windows PowerShell, the per-user alias can give "file cannot be accessed"
# while App Installer updates, so every candidate is test-run (`winget --version`) and the first that works is used.
function Get-WingetExe {
    if ($script:WingetExe) { return $script:WingetExe }
    $cands = New-Object System.Collections.Generic.List[string]
    $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'
    if (Test-Path -LiteralPath $alias) { $cands.Add($alias) }
    $cmd = Get-Command winget -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd -and $cmd.Source) { $cands.Add($cmd.Source) }
    try {
        $pkg = Get-AppxPackage -Name Microsoft.DesktopAppInstaller -AllUsers -ErrorAction Stop |
            Sort-Object Version -Descending | Select-Object -First 1
        if ($pkg) { $cands.Add((Join-Path $pkg.InstallLocation 'winget.exe')) }
    } catch { }
    try {
        foreach ($f in (Get-ChildItem -Path (Join-Path $env:ProgramFiles 'WindowsApps\Microsoft.DesktopAppInstaller_*\winget.exe') -ErrorAction Stop | Sort-Object FullName -Descending)) {
            $cands.Add($f.FullName)
        }
    } catch { }
    foreach ($c in $cands) {
        try {
            $out = & $c --version 2>$null
            if ($LASTEXITCODE -eq 0 -and ("$out" -match '^v?\d')) { $script:WingetExe = $c; return $c }
        } catch { }
    }
    throw 'no winget.exe starts in this shell'
}

function Test-WingetAvailable {
    if ($null -ne $script:WingetOk) { return $script:WingetOk }
    try {
        $null = Get-WingetExe
        $script:WingetOk = $true
    } catch {
        $script:WingetOk = $false
        Write-Warn 'winget cannot be started in this shell, using Chocolatey for everything it has an entry for (repair: open Microsoft Store, update "App Installer")'
    }
    return $script:WingetOk
}

function Install-WingetPackage {
    param([Parameter(Mandatory)][string]$Id, [switch]$SkipCheck)
    if ($script:DryRun) { Write-Host "    [dry-run] winget install --id $Id"; return $true }
    if (-not (Test-WingetAvailable)) { return $false }
    if (-not $SkipCheck -and (Test-WingetPackage -Id $Id)) { Write-Named -Label 'already installed:' -Name $Id; return $true }
    $winget = Get-WingetExe
    $wingetArgs = @(
        'install', '--id', $Id, '--exact', '--source', 'winget', '--silent', '--disable-interactivity',
        '--accept-package-agreements', '--accept-source-agreements')
    $proc = $null
    foreach ($attempt in 1..3) {
        try {
            $proc = Start-Process -FilePath $winget -NoNewWindow -PassThru -ArgumentList $wingetArgs -ErrorAction Stop
            break
        } catch {
            # "The file cannot be accessed by the system": the WindowsApps alias is not launchable right now
            # (App Installer updating, or the alias broken). Re-resolve the real exe and retry.
            Write-Warn "could not start winget for $Id (try $attempt): $($_.Exception.Message.Split("`n")[0])"
            Start-Sleep -Seconds 5
            $script:WingetExe = $null
            try { $winget = Get-WingetExe } catch { return $false }
        }
    }
    if (-not $proc) { return $false }
    # Cache the handle now, otherwise ExitCode is $null after the process exits.
    $null = $proc.Handle
    if (-not $proc.WaitForExit(20 * 60 * 1000)) {
        try { Stop-Process -Id $proc.Id -Force -ErrorAction Stop } catch { }
        Write-Warn "winget timed out for $Id after 20 minutes, continuing"
        return $false
    }
    $proc.WaitForExit()
    $proc.Refresh()
    $code = $proc.ExitCode
    # 0 ok, 3010 reboot required, 0x8A150061 already installed,
    # 0x8A15002B no applicable upgrade, 0x8A150109 restart needed to finish.
    $benign = @(0, 3010, -1978335135, -1978335189, -1978334967)
    if ($null -ne $code -and $benign -contains [int]$code) { Write-Named -Label 'installed' -Name $Id -Tick '[ok]' -TickColor Green; return $true }
    # Unknown or missing exit code: trust the system, not the code.
    if (Test-WingetPackage -Id $Id) { Write-Named -Label 'installed' -Name $Id -Tick '[ok]' -TickColor Green; return $true }
    $shown = if ($null -eq $code) { 'unknown' } else { '0x{0:X8}' -f [int]$code }
    Write-Warn "winget failed for $Id (exit $shown)"
    return $false
}

function Test-IsAdmin {
    try {
        return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

# 'key=value' lines (packages/windows-choco.txt) as a hashtable
function Read-PackageMap {
    param([Parameter(Mandatory)][string]$Path)
    $map = @{}
    if (Test-Path -LiteralPath $Path) {
        foreach ($line in (Get-PackageList -Path $Path)) {
            $k, $v = $line -split '=', 2
            if ($k -and $v) { $map[$k.Trim()] = $v.Trim() }
        }
    }
    return $map
}

# Runs a program with its output on the console and a time limit. Returns the exit code, or $null on timeout
# (the whole process tree is killed so a hung installer cannot stall the run).
function Start-TimedProcess {
    param([Parameter(Mandatory)][string]$FilePath, [string[]]$Arguments = @(), [int]$Minutes = 20)
    $proc = Start-Process -FilePath $FilePath -ArgumentList $Arguments -NoNewWindow -PassThru -ErrorAction Stop
    $null = $proc.Handle
    if (-not $proc.WaitForExit($Minutes * 60 * 1000)) {
        try { & taskkill.exe /PID $proc.Id /T /F 2>&1 | Out-Null } catch { }
        return $null
    }
    $proc.WaitForExit()
    $proc.Refresh()
    return $proc.ExitCode
}

# --- Chocolatey -------------------------------------------------------------------------------------------------
function Get-ChocoLib {
    $root = $env:ChocolateyInstall
    if (-not $root) { $root = Join-Path $env:ProgramData 'chocolatey' }
    return (Join-Path $root 'lib')
}

# Installs Chocolatey itself on first use. Needs administrator rights.
function Initialize-Choco {
    if (Get-Command choco -ErrorAction SilentlyContinue) { return $true }
    if (-not (Test-IsAdmin)) { Write-Info 'Chocolatey needs an administrator shell, skipping it'; return $false }
    Write-Info 'installing Chocolatey'
    try {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        Update-SessionPath
        $env:Path += ";$env:ALLUSERSPROFILE\chocolatey\bin"
    } catch {
        Write-Warn "could not install Chocolatey: $($_.Exception.Message)"
        return $false
    }
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) { Write-Warn 'Chocolatey is not available'; return $false }
    return $true
}

function Install-ChocoPackage {
    param([Parameter(Mandatory)][string]$WingetId, [Parameter(Mandatory)][string]$ChocoName)
    if (-not (Initialize-Choco)) { return $false }
    Write-Info "choco install $ChocoName"
    $choco = (Get-Command choco -ErrorAction Stop).Source
    try { $code = Start-TimedProcess -FilePath $choco -Arguments @('install', $ChocoName, '-y', '--no-progress', '--limit-output') -Minutes 20 } catch {
        Write-Warn "choco could not start for ${WingetId}: $($_.Exception.Message)"
        return $false
    }
    if ($null -ne $code -and @(0, 1641, 3010) -contains [int]$code) { Write-Ok "installed $WingetId via Chocolatey ($ChocoName)"; return $true }
    if ($null -eq $code) { Write-Warn "choco timed out for $ChocoName after 20 minutes" } else { Write-Warn "Chocolatey failed for $ChocoName (exit $code)" }
    return $false
}

# --- one package, three sources ---------------------------------------------------------------------------------
# One `winget list` up front instead of one per package (it is slow).
function Initialize-PackageCache {
    if ($script:PackageCacheReady) { return }
    $script:PackageCacheReady = $true
    $script:WingetListText = ''
    if (-not (Test-WingetAvailable)) { return }
    try {
        $winget = Get-WingetExe
        $code = Invoke-Native { & $winget list --source winget --accept-source-agreements --disable-interactivity }
        if ($code -eq 0) { $script:WingetListText = $script:NativeOutput }
    } catch { }
}

# Returns where the package already is ('choco', 'winget') or $null.
function Get-PackageSource {
    param([string]$WingetId, [string]$ChocoName)
    if ($ChocoName -and (Test-Path -LiteralPath (Join-Path (Get-ChocoLib) $ChocoName))) { return 'choco' }
    if ($script:WingetListText -and ($script:WingetListText -match ('(?m)(^|\s)' + [regex]::Escape($WingetId) + '(\s|$)'))) { return 'winget' }
    return $null
}

# winget first, Chocolatey as the fallback (needs an elevated shell and an entry in windows-choco.txt).
# DOTS_PKG_MANAGER=choco flips the order.
function Install-DotsPackage {
    param([Parameter(Mandatory)][string]$Id, [hashtable]$ChocoMap = @{})
    $chocoName = $ChocoMap[$Id]
    $order = @('winget')
    if ($chocoName) {
        if ($env:DOTS_PKG_MANAGER -eq 'choco') { $order = @('choco', 'winget') } else { $order = @('winget', 'choco') }
    }
    if ($script:DryRun) {
        $plan = @()
        foreach ($o in $order) { if ($o -eq 'choco') { $plan += "choco install $chocoName" } else { $plan += "winget install --id $Id" } }
        Write-Host ("    [dry-run] " + ($plan -join '  ->  '))
        return $true
    }
    $present = Get-PackageSource -WingetId $Id -ChocoName $chocoName
    if ($present) {
        Write-Named -Label "already installed ($present):" -Name $Id
        Add-ReportPackage -Id $Id -Source $present -Status 'already installed'
        return $true
    }
    $started = Get-Date
    foreach ($o in $order) {
        $done = $false
        if ($o -eq 'choco') { $done = Install-ChocoPackage -WingetId $Id -ChocoName $chocoName }
        else { $done = Install-WingetPackage -Id $Id -SkipCheck }
        if ($done) {
            Add-ReportPackage -Id $Id -Source $o -Status 'installed' -Seconds ((Get-Date) - $started).TotalSeconds
            return $true
        }
    }
    Add-ReportPackage -Id $Id -Source 'none' -Status 'FAILED' -Seconds ((Get-Date) - $started).TotalSeconds
    return $false
}

function Backup-Item {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $full = (Resolve-Path -LiteralPath $Path).ProviderPath
    $home_ = $HOME.TrimEnd('\', '/')
    $rel = if ($full.StartsWith($home_, [StringComparison]::OrdinalIgnoreCase)) {
        $full.Substring($home_.Length).TrimStart('\', '/')
    } else {
        ($full -replace '^[A-Za-z]:', '').TrimStart('\', '/')
    }
    $dest = Join-Path $script:BackupDir $rel
    Invoke-Dots -Description "backup $Path -> $dest" -Action {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
        Move-Item -LiteralPath $Path -Destination $dest -Force
    }
    Write-Info "backed up $Path -> $dest"
}

# True when every file of Source is in Destination with the same contents. Files only in Destination (Neovim's
# nvim-pack-lock.json, caches) do not count, or a folder an app writes into would be replaced on every run.
function Test-SameTree {
    param([Parameter(Mandatory)][string]$Source, [Parameter(Mandatory)][string]$Destination)
    if (-not (Test-Path -LiteralPath $Destination -PathType Container)) { return $false }
    $src = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd('\', '/')
    $dst = (Resolve-Path -LiteralPath $Destination).ProviderPath.TrimEnd('\', '/')
    $a = @(Get-ChildItem -LiteralPath $src -Recurse -File -Force | ForEach-Object { $_.FullName.Substring($src.Length) } | Sort-Object)
    foreach ($rel in $a) {
        if (-not (Test-Path -LiteralPath ($dst + $rel) -PathType Leaf)) { return $false }
        if ((Get-FileHash -LiteralPath ($src + $rel)).Hash -ne (Get-FileHash -LiteralPath ($dst + $rel)).Hash) { return $false }
    }
    return $true
}

function Set-ConfigDir {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )
    if (-not (Test-Path -LiteralPath $Source)) { throw "missing source: $Source" }
    # a second run with nothing changed must not back up and recopy the whole folder
    if (Test-SameTree -Source $Source -Destination $Destination) { Write-Info "up to date: $Destination"; return }
    Invoke-Dots -Description "mkdir $(Split-Path -Parent $Destination)" -Action {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    }
    Backup-Item -Path $Destination
    Invoke-Dots -Description "copy $Source -> $Destination" -Action {
        Copy-Item -LiteralPath $Source -Destination $Destination -Recurse -Force
    }
    Write-Ok "copied $Destination"
}

function Copy-Config {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )
    if (-not (Test-Path -LiteralPath $Source)) { throw "missing source: $Source" }
    if ((Test-Path -LiteralPath $Destination -PathType Leaf) -and
        ((Get-FileHash -LiteralPath $Source).Hash -eq (Get-FileHash -LiteralPath $Destination).Hash)) {
        Write-Info "up to date: $Destination"
        return
    }
    Invoke-Dots -Description "mkdir $(Split-Path -Parent $Destination)" -Action {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    }
    Backup-Item -Path $Destination
    Invoke-Dots -Description "copy $Source -> $Destination" -Action {
        Copy-Item -LiteralPath $Source -Destination $Destination -Force
    }
    Write-Ok "copied $Destination"
}

function Install-UserFont {
    param([Parameter(Mandatory)][string]$Path)
    $name = [IO.Path]::GetFileName($Path)
    $dir = Join-Path $env:LOCALAPPDATA 'Microsoft/Windows/Fonts'
    $target = Join-Path $dir $name
    $regPath = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    $kind = if ($name -like '*.otf') { 'OpenType' } else { 'TrueType' }
    $regName = ([IO.Path]::GetFileNameWithoutExtension($name)) + " ($kind)"
    if ((Test-Path $target) -and ((Get-FileHash $Path).Hash -eq (Get-FileHash $target).Hash)) { return $false }
    Invoke-Dots -Description "install font $name" -Action {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Copy-Item -LiteralPath $Path -Destination $target -Force
        if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
        New-ItemProperty -Path $regPath -Name $regName -Value $target -PropertyType String -Force | Out-Null
    }
    return $true
}

function Get-RepoPath {
    param([Parameter(Mandatory)][string]$Relative)
    return (Join-Path $script:DotsRoot $Relative)
}


# --- end-of-run report (Desktop\dotfiles-install-report.md) ------------------------------------------------------

function Get-ToolSource {
    param([string]$Path)
    if ($Path -match '\\chocolatey\\') { return 'choco' }
    if ($Path -match '\\WinGet\\') { return 'winget' }
    return 'system'
}

function Write-InstallReport {
    param([string]$LogFile = '', [string]$Result = '')
    $r = $global:DotsReport
    if (-not $r) { return $null }
    $desktop = [Environment]::GetFolderPath('Desktop')
    if (-not $desktop -or -not (Test-Path -LiteralPath $desktop)) { $desktop = Join-Path $HOME 'Desktop' }
    if (-not (Test-Path -LiteralPath $desktop)) { New-Item -ItemType Directory -Force -Path $desktop | Out-Null }
    $path = Join-Path $desktop 'dotfiles-install-report.md'
    $sb = New-Object System.Text.StringBuilder
    # each section is built on its own, so one bad section cannot lose the whole report
    function Add-Section([string]$Title, [scriptblock]$Body) {
        [void]$sb.AppendLine("## $Title")
        [void]$sb.AppendLine('')
        try { & $Body } catch { [void]$sb.AppendLine("(section failed: $($_.Exception.Message))") }
        [void]$sb.AppendLine('')
    }
    function Add-Line([string]$Text) { [void]$sb.AppendLine($Text) }

    $end = Get-Date
    $mins = [int][math]::Round(($end - $r.Started).TotalMinutes)
    $pk = @($r.Packages)
    $mods = @($r.Modules)
    $notes = @($r.Notes)

    Add-Line '# Dotfiles install report'
    Add-Line ''
    Add-Line ('- Finished: ' + $end.ToString('yyyy-MM-dd HH:mm') + ', took ' + $mins + ' min')
    Add-Line ('- Machine: ' + $env:COMPUTERNAME + ' / ' + $env:USERNAME + ', PowerShell ' + $PSVersionTable.PSVersion.ToString() + ', administrator: ' + (Test-IsAdmin))
    if ($Result) { Add-Line ('- Result: ' + $Result) }
    if ($LogFile) { Add-Line ('- Full log: ' + $LogFile) }
    Add-Line ''

    Add-Section 'Summary' {
        $nFail = @($pk | Where-Object { $_.Status -eq 'FAILED' }).Count
        $mFail = @($mods | Where-Object { $_.Status -eq 'FAILED' }).Count
        $nWarn = @($notes | Where-Object { $_.Level -eq 'warn' }).Count
        $nErr = @($notes | Where-Object { $_.Level -eq 'error' }).Count
        $viaWinget = @($pk | Where-Object { $_.Source -eq 'winget' -and $_.Status -eq 'installed' }).Count
        $viaChoco = @($pk | Where-Object { $_.Source -eq 'choco' -and $_.Status -eq 'installed' }).Count
        $already = @($pk | Where-Object { $_.Status -eq 'already installed' }).Count
        Add-Line ('- Modules: ' + $mods.Count + ' run, ' + $mFail + ' failed')
        Add-Line ('- Packages: ' + $pk.Count + ' handled, ' + $nFail + ' failed')
        Add-Line ('  - installed via winget: ' + $viaWinget)
        Add-Line ('  - installed via Chocolatey: ' + $viaChoco)
        Add-Line ('  - already installed: ' + $already)
        Add-Line ('- Warnings: ' + $nWarn + ', errors: ' + $nErr)
    }

    Add-Section 'Modules' {
        Add-Line '| Module | Status | Time |'
        Add-Line '|---|---|---|'
        foreach ($m in $mods) {
            $detail = ''
            if ($m.Error) { $detail = ' - ' + ([string]$m.Error -replace '[\r\n|]+', ' ') }
            Add-Line ('| ' + $m.Name + ' | ' + $m.Status + $detail + ' | ' + $m.Seconds + ' s |')
        }
    }

    Add-Section 'Packages' {
        Add-Line '| Package | Source | Status | Time |'
        Add-Line '|---|---|---|---|'
        foreach ($p in $pk) { Add-Line ('| ' + $p.Id + ' | ' + $p.Source + ' | ' + $p.Status + ' | ' + $p.Seconds + ' s |') }
    }

    Add-Section 'Needs attention' {
        $count = 0
        foreach ($p in @($pk | Where-Object { $_.Status -eq 'FAILED' })) {
            Add-Line ('- Package not installed by any source: ' + $p.Id + ' (by hand: winget install --id ' + $p.Id + ')')
            $count++
        }
        foreach ($m in @($mods | Where-Object { $_.Status -eq 'FAILED' })) { Add-Line ('- Module failed: ' + $m.Name); $count++ }
        $seen = @{}
        foreach ($n in $notes) {
            if ($n.Level -eq 'info') { continue }
            $text = '[' + $n.Level + '] ' + $n.Module + ': ' + ([string]$n.Message -replace '[\r\n]+', ' ')
            if ($seen.ContainsKey($text)) { continue }
            $seen[$text] = $true
            Add-Line ('- ' + $text)
            $count++
        }
        if ($count -eq 0) { Add-Line 'Nothing.' }
    }

    Add-Section 'Tools on PATH' {
        Update-SessionPath
        Add-Line '| Command | Found at | Installed by |'
        Add-Line '|---|---|---|'
        $missing = @()
        $tools = 'pwsh', 'git', 'gh', 'nvim', 'emacs', 'code-insiders', 'fzf', 'zoxide', 'eza', 'fd', 'bat', 'rg', 'fastfetch', 'starship', 'lazygit', 'jq', 'adb', 'tree-sitter', 'ast-grep', 'node', 'npm', 'python', 'go', 'rustup', 'cargo', '7z', 'clang', 'cmake', 'ninja', 'docker', 'putty', 'winscp', 'choco', 'winget'
        foreach ($t in $tools) {
            $c = Get-Command $t -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($c -and $c.Source) { Add-Line ('| ' + $t + ' | ' + $c.Source + ' | ' + (Get-ToolSource $c.Source) + ' |') }
            else { Add-Line ('| ' + $t + ' | not found | - |'); $missing += $t }
        }
        if ($missing.Count -gt 0) {
            Add-Line ''
            Add-Line ('Not found in this session: ' + ($missing -join ', ') + '. Open a new terminal first, PATH changes only reach new windows. clang and cmake come from the Build Tools and are not always on PATH.')
        }
    }

    Add-Section 'Next steps' {
        Add-Line '- Open a new terminal window (PATH and profile changes).'
        Add-Line '- Reboot if WSL, Docker Desktop or the Build Tools asked for it.'
        Add-Line '- Run `gh auth login` once.'
        Add-Line '- Re-run only what failed: `.\install.ps1 -Modules packages` (finished packages are skipped).'
    }

    Set-Content -LiteralPath $path -Value $sb.ToString() -Encoding UTF8
    return $path
}
