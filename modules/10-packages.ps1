$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

# winget packages from packages/windows.txt
Write-Step 'Packages (winget)'

$failed = @()
foreach ($id in (Get-PackageList -Path (Get-RepoPath 'packages/windows.txt'))) {
    if (-not (Install-WingetPackage -Id $id)) { $failed += $id }
}
Update-SessionPath
if ($failed.Count) { Write-Warn "not installed: $($failed -join ', ')" } else { Write-Ok 'packages installed' }
