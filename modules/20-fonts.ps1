$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

# Maple Mono NF and Symbols Nerd Font for the current user (no administrator needed)
Write-Step 'Fonts'

$fonts = @(Get-ChildItem -Path (Get-RepoPath 'assets/fonts') -File -Recurse | Where-Object { $_.Extension -in '.ttf', '.otf' })
if ($fonts.Count -eq 0) { throw 'no fonts found in assets/fonts' }
$new = 0
foreach ($font in $fonts) { if (Install-UserFont -Path $font.FullName) { $new++ } }
Write-Ok "$new new font files, $($fonts.Count - $new) already installed"
