[CmdletBinding()]
param(
    [string[]]$Modules,
    [string[]]$Skip,
    [string[]]$Packages,
    [string]$Preset,
    [switch]$List,
    [switch]$ListPackages,
    [switch]$ListPresets,
    [switch]$DryRun,
    [switch]$NoElevate,
    [ValidateSet('choco', 'winget')][string]$PackageManager,
    [string]$OriginalProfile
)

$ErrorActionPreference = 'Stop'

if ($env:OS -eq 'Windows_NT' -and -not $List -and -not $ListPackages -and -not $ListPresets) {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if ($OriginalProfile -and $OriginalProfile -ne $env:USERPROFILE) {
        throw "elevated as a different account ($env:USERPROFILE instead of $OriginalProfile); run again with -NoElevate"
    }
    if (-not $isAdmin -and -not $NoElevate -and -not $DryRun) {
        $relaunch = @('-NoExit', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-OriginalProfile', "`"$env:USERPROFILE`"")
        if ($Modules) { $relaunch += @('-Modules', "`"$($Modules -join ',')`"") }
        if ($Packages) { $relaunch += @('-Packages', "`"$($Packages -join ',')`"") }
        if ($Preset) { $relaunch += @('-Preset', "`"$Preset`"") }
        if ($Skip) { $relaunch += @('-Skip', "`"$($Skip -join ',')`"") }
        if ($PackageManager) { $relaunch += @('-PackageManager', $PackageManager) }
        Write-Host 'requesting administrator rights once so installers do not prompt one by one...'
        try {
            Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList $relaunch -Verb RunAs
            return
        } catch {
            Write-Host 'elevation declined, continuing without administrator rights'
        }
    }
}

$DotsRoot = $PSScriptRoot
try { Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force } catch { }
try { Get-ChildItem -LiteralPath $DotsRoot -Recurse -File -Force -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch { }
$env:DOTS_ROOT = $DotsRoot
if ($DryRun) { $env:DOTS_DRY_RUN = '1' } else { $env:DOTS_DRY_RUN = '0' }
$env:DOTS_BACKUP_DIR = Join-Path (Join-Path $HOME '.dotfiles-backup') (Get-Date -Format 'yyyyMMdd-HHmmss')

. (Join-Path (Join-Path $DotsRoot 'helper') 'helper.ps1')

$critical = @('prerequisites')

function Get-ModuleName {
    param([System.IO.FileInfo]$File)
    return ($File.BaseName -replace '^\d{2}-', '')
}

$files = @(Get-ChildItem -Path (Join-Path $DotsRoot 'modules') -Filter '*.ps1' | Where-Object { $_.Name -match '^\d{2}-' } | Sort-Object Name)
if ($files.Count -eq 0) { throw "no modules found in $(Join-Path $DotsRoot 'modules')" }
$known = @($files | ForEach-Object { Get-ModuleName $_ })

if ($List -or $ListPackages) {
    $known | ForEach-Object { Write-Host "  $_" }
    return
}

# presets.conf: name|platform|description|steps|packages|desktops   (Windows rows only)
$presetFile = Join-Path $DotsRoot 'presets.conf'
$presetRows = @()
if (Test-Path -LiteralPath $presetFile) {
    $presetRows = @(Get-Content -LiteralPath $presetFile | Where-Object { $_ -and -not $_.StartsWith('#') } | ForEach-Object {
        $f = $_ -split '\|'
        if ($f.Count -ge 5 -and $f[1] -eq 'windows') { [pscustomobject]@{ Name = $f[0]; Description = $f[2]; Steps = $f[3]; Packages = $f[4] } }
    })
}
if ($ListPresets) {
    $presetRows | ForEach-Object { Write-Host ('  {0,-10} {1}' -f $_.Name, $_.Description) }
    return
}
if ($Preset) {
    $row = $presetRows | Where-Object { $_.Name -eq $Preset.ToLowerInvariant() } | Select-Object -First 1
    if (-not $row) { throw "unknown preset '$Preset' (see .\install.ps1 -ListPresets)" }
    if ($row.Steps -eq 'all') {
        $Modules = @()
    } else {
        $Modules = @($Modules) + @($row.Steps -split ',' | Where-Object { $_ -and $_ -ne '-' }) + @($row.Packages -split ',' | Where-Object { $_ -and $_ -ne '-' })
        $Modules = @($Modules | Select-Object -Unique)
    }
}
# On Windows a package is a module. The Linux package names are accepted too, so the same `dots --packages=...` line
# works on both: names that differ map to their module, Linux-only ones (fish, tmux, kitty, yazi, ...) are skipped.
$linuxNames = @{ 'nvim' = 'neovim'; 'maple-mono' = 'fonts'; 'cjk-fonts' = 'fonts'; 'pwsh' = 'shell'; 'powershell' = 'shell'; 'windows-terminal' = 'terminal'; 'code' = 'vscode' }
if ($Packages) {
    foreach ($p in @($Packages | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object { $_.Trim().ToLowerInvariant() })) {
        if ($linuxNames.ContainsKey($p)) { $p = $linuxNames[$p] }
        if ($known -contains $p) { $Modules = @($Modules) + @($p) } else { Write-Host "  [!] $p has no Windows module, skipping it" -ForegroundColor Yellow }
    }
}
if ($Packages -and $known -contains 'prerequisites') { $Modules = @('prerequisites') + @($Modules) }

$only = @($Modules | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object { $_.Trim().ToLowerInvariant() } | ForEach-Object { if ($linuxNames.ContainsKey($_)) { $linuxNames[$_] } else { $_ } } | Select-Object -Unique)
$skipList = @($Skip | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object { $_.Trim().ToLowerInvariant() })

foreach ($name in $only) {
    if ($known -notcontains $name) { throw "unknown module '$name' (see .\install.ps1 -List)" }
}

# winget is the default package manager; -PackageManager choco (or DOTS_PKG_MANAGER=choco) tries Chocolatey first. No prompt.
if ($PackageManager) { $env:DOTS_PKG_MANAGER = $PackageManager }
if (-not $env:DOTS_PKG_MANAGER) { $env:DOTS_PKG_MANAGER = 'winget' }

Write-Step 'Platform'
Write-Info "powershell: $($PSVersionTable.PSVersion)"
Write-Info "backups:    $env:DOTS_BACKUP_DIR"
if ($env:DOTS_PKG_MANAGER) { Write-Info "packages:   $env:DOTS_PKG_MANAGER" }
if ($DryRun) { Write-Warn 'dry-run: nothing will be changed' }

$transcriptStarted = $false
if (-not $DryRun) {
    $logDir = Join-Path (Join-Path (Join-Path $HOME '.local') 'state') 'dotfiles'
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $logFile = Join-Path $logDir ("install-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
    try {
        Start-Transcript -Path $logFile | Out-Null
        $transcriptStarted = $true
        Write-Info "log:        $logFile"
    } catch {
        Write-Warn "could not start transcript: $($_.Exception.Message)"
    }
}

# keep the machine and screen awake so sleep or a lock screen cannot interrupt the run
$keepAwake = $false
if (-not $DryRun) {
    try {
        Add-Type -Namespace Dots -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint flags);'
        [void][Dots.Power]::SetThreadExecutionState(0x80000003)
        $keepAwake = $true
    } catch { }
}

# Console QuickEdit freezes the whole script as soon as the window is clicked (selection mode) until Enter or Esc is
# pressed. Turn it off for the run and restore it afterwards.
$quickEditHandle = $null
$quickEditOldMode = 0
if (-not $DryRun) {
    try {
        Add-Type -Namespace Dots -Name Con -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int nStdHandle);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
'@
        $h = [Dots.Con]::GetStdHandle(-10)
        [uint32]$mode = 0
        if ([Dots.Con]::GetConsoleMode($h, [ref]$mode)) {
            $quickEditHandle = $h
            $quickEditOldMode = $mode
            [void][Dots.Con]::SetConsoleMode($h, (($mode -band (-bnot 0x40)) -bor 0x80))
        }
    } catch { }
}

$failed = @()
$reportPath = $null
try {
    foreach ($file in $files) {
        $name = Get-ModuleName $file
        if ($only.Count -gt 0 -and $only -notcontains $name) { continue }
        if ($skipList -contains $name) {
            Write-Info "skipping $name"
            continue
        }

        $global:DotsReport.CurrentModule = $name
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $status = 'ok'
        $err = ''
        try {
            & $file.FullName
        } catch {
            $status = 'FAILED'
            $err = $_.Exception.Message
            Write-Fail "module failed: $name - $err"
            $failed += $name
            if ($critical -contains $name) {
                $global:DotsReport.Modules.Add([pscustomobject]@{ Name = $name; Status = $status; Error = $err; Seconds = [math]::Round($clock.Elapsed.TotalSeconds) })
                throw "critical module '$name' failed, aborting"
            }
        }
        $global:DotsReport.Modules.Add([pscustomobject]@{ Name = $name; Status = $status; Error = $err; Seconds = [math]::Round($clock.Elapsed.TotalSeconds) })
    }
} finally {
    if ($keepAwake) { [void][Dots.Power]::SetThreadExecutionState(0x80000000) }
    if ($quickEditHandle) { try { [void][Dots.Con]::SetConsoleMode($quickEditHandle, [uint32]$quickEditOldMode) } catch { } }
    $global:DotsReport.CurrentModule = ''
    if (-not $DryRun) {
        try {
            $result = 'all modules completed'
            if ($failed.Count -gt 0) { $result = 'failed modules: ' + ($failed -join ', ') }
            $reportPath = Write-InstallReport -LogFile $logFile -Result $result
        } catch {
            Write-Warn "could not write the report: $($_.Exception.Message)"
        }
    }
    if ($transcriptStarted) { Stop-Transcript | Out-Null }
}

Write-Step 'Summary'
if ($failed.Count -gt 0) {
    Write-Warn ("failed modules: " + ($failed -join ', '))
    if ($reportPath) { Write-Info "report:     $reportPath" }
    exit 1
}
Write-Ok 'all modules completed'
if ($reportPath) { Write-Info "report:     $reportPath" }
Write-Info 'open a new terminal window to pick up PATH and profile changes'
