$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

# PowerShell 7 profile, starship prompt and git
Write-Step 'Shell (PowerShell, starship, git)'

$documents = [Environment]::GetFolderPath('MyDocuments')
if (-not $documents) { $documents = Join-Path $HOME 'Documents' }
Copy-Config -Source (Get-RepoPath 'configs/powershell/Microsoft.PowerShell_profile.ps1') -Destination (Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1')
Copy-Config -Source (Get-RepoPath 'configs/starship/starship.toml') -Destination (Join-Path $HOME '.config\starship.toml')
Copy-Config -Source (Get-RepoPath 'configs/git/gitconfig') -Destination (Join-Path $HOME '.gitconfig')
Write-Info 'open a new PowerShell 7 (pwsh) window to load the profile'
