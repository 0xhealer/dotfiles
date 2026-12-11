# dots for Windows: runs the modules in modules/ in order. Use dots.cmd (it bypasses the script policy).
#   dots.cmd                      every module
#   dots.cmd shell neovim         only these modules
#   dots.cmd -Preset editor       a preset from presets.conf (-Presets lists them)
#   dots.cmd -DryRun -Skip fonts  print what would run, skip a module; -List lists the modules
param(
    [Parameter(ValueFromRemainingArguments)][string[]]$Modules = @(),
    [string]$Preset,
    [string[]]$Skip = @(),
    [switch]$DryRun,
    [switch]$List,
    [switch]$Presets
)
$ErrorActionPreference = 'Stop'
$env:DOTS_ROOT = $PSScriptRoot
$env:DOTS_DRY_RUN = if ($DryRun) { '1' } else { '0' }
$env:DOTS_BACKUP_DIR = Join-Path (Join-Path $HOME '.dotfiles-backup') (Get-Date -Format 'yyyyMMdd-HHmmss')
. (Join-Path $PSScriptRoot 'helper\helper.ps1')

$files = @(Get-ChildItem -Path (Join-Path $PSScriptRoot 'modules') -Filter '*.ps1' | Where-Object { $_.Name -match '^\d{2}-' } | Sort-Object Name)
$names = @($files | ForEach-Object { $_.BaseName -replace '^\d{2}-', '' })
$rows = @(Get-Content (Join-Path $PSScriptRoot 'presets.conf') | Where-Object { $_ -and -not $_.StartsWith('#') } |
    ForEach-Object { $f = $_ -split '\|'; if ($f[1] -eq 'windows') { [pscustomobject]@{ Name = $f[0]; Description = $f[2]; Steps = $f[3] } } })

if ($List) { $names | ForEach-Object { Write-Host "  $_" }; return }
if ($Presets) { $rows | ForEach-Object { Write-Host ('  {0,-9} {1}' -f $_.Name, $_.Description) }; return }

$only = @($Modules | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
if ($Preset) {
    $row = $rows | Where-Object { $_.Name -eq $Preset } | Select-Object -First 1
    if (-not $row) { throw "unknown preset '$Preset' (dots.cmd -Presets)" }
    if ($row.Steps -ne 'all') { $only += @($row.Steps -split ',') }
}
$Skip = @($Skip | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
foreach ($n in $only + $Skip) { if ($names -notcontains $n) { throw "unknown module '$n' (dots.cmd -List)" } }

Write-Step 'dots: Windows'
if ($DryRun) { Write-Warn 'dry run: nothing will change' }
$failed = @()
foreach ($file in $files) {
    $name = $file.BaseName -replace '^\d{2}-', ''
    if ($only.Count -and $only -notcontains $name) { continue }
    if ($Skip -contains $name) { Write-Info "skipping $name"; continue }
    try { & $file.FullName } catch { Write-Warn "module failed: $name ($($_.Exception.Message))"; $failed += $name }
}
Write-Step 'Done'
if ($failed.Count) { Write-Warn "failed: $($failed -join ', ')" } else { Write-Ok 'all modules completed; open a new terminal' }
