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

function Write-Step { param([string]$Message) Write-Host ''; Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Info { param([string]$Message) Write-Host "  $Message" }
function Write-Ok { param([string]$Message) Write-Host "  [ok] $Message" -ForegroundColor Green }
function Write-Warn { param([string]$Message) Write-Host "  [!] $Message" -ForegroundColor Yellow }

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

function Install-WingetPackage {
    param([Parameter(Mandatory)][string]$Id, [switch]$SkipCheck)
    if ($script:DryRun) { Write-Host "    [dry-run] winget install --id $Id"; return $true }
    try { $null = Get-WingetExe } catch { Write-Warn 'winget does not start in this shell (update "App Installer" in the Microsoft Store)'; return $false }
    if (-not $SkipCheck -and (Test-WingetPackage -Id $Id)) { Write-Info "already installed: $Id"; return $true }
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
    if ($null -ne $code -and $benign -contains [int]$code) { Write-Ok "installed $Id"; return $true }
    # Unknown or missing exit code: trust the system, not the code.
    if (Test-WingetPackage -Id $Id) { Write-Ok "installed $Id"; return $true }
    $shown = if ($null -eq $code) { 'unknown' } else { '0x{0:X8}' -f [int]$code }
    Write-Warn "winget failed for $Id (exit $shown)"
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
