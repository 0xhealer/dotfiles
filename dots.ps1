# dots for Windows: same switches as the Linux `dots`, translated to install.ps1.
#   dots.cmd --list-packages
#   dots.cmd --packages=shell,neovim
#   dots.cmd --preset=general
#   dots.cmd -n --preset=minimal
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$splat = @{}
$rest = @($args)
for ($i = 0; $i -lt $rest.Count; $i++) {
    $a = [string]$rest[$i]
    $val = $null
    if ($a -match '^(--[a-z-]+)=(.*)$') { $a = $Matches[1]; $val = $Matches[2] }
    switch ($a) {
        { $_ -in '--packages', '-k' } { if ($null -eq $val) { $i++; $val = [string]$rest[$i] }; $splat['Packages'] = @($val -split ',') }
        { $_ -in '--preset', '-p' } { if ($null -eq $val) { $i++; $val = [string]$rest[$i] }; $splat['Preset'] = $val }
        { $_ -in '--skip', '-s' } { if ($null -eq $val) { $i++; $val = [string]$rest[$i] }; $splat['Skip'] = @($val -split ',') }
        { $_ -in '--list-packages', '-L' } { $splat['ListPackages'] = $true }
        { $_ -in '--list-presets', '-P' } { $splat['ListPresets'] = $true }
        { $_ -in '--list', '-l' } { $splat['List'] = $true }
        { $_ -in '--dry-run', '-n' } { $splat['DryRun'] = $true }
        { $_ -in '--help', '-h' } {
            Write-Host 'dots.cmd [--packages=a,b] [--preset=NAME] [--skip=a,b] [--list-packages] [--list-presets] [--list] [--dry-run] [module ...]'
            return
        }
        default { $splat['Modules'] = @($splat['Modules']) + @($a) }
    }
}
& (Join-Path $root 'install.ps1') @splat
