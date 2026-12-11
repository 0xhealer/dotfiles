$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

# Windows Terminal: Kanagawa Wave, Maple Mono, translucent with acrylic blur
Write-Step 'Windows Terminal'

$source = Get-RepoPath 'configs/windows-terminal/settings.json'
$packages = Join-Path $env:LOCALAPPDATA 'Packages'
# package folder -> settings folder (store, preview and the unpackaged build)
$targets = [ordered]@{
    (Join-Path $packages 'Microsoft.WindowsTerminal_8wekyb3d8bbwe')        = 'LocalState'
    (Join-Path $packages 'Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe') = 'LocalState'
    (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal')             = '.'
}
$applied = 0
foreach ($root in $targets.Keys) {
    if (Test-Path $root -PathType Container) {
        Copy-Config -Source $source -Destination (Join-Path (Join-Path $root $targets[$root]) 'settings.json')
        $applied++
    }
}
if ($applied -eq 0) { Write-Warn 'Windows Terminal has not been started yet: open it once, then run: dots.cmd terminal' }
