$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Git'

Update-SessionPath
$name = $env:GIT_NAME
$email = $env:GIT_EMAIL
if (-not (Test-DryRun) -and (Test-Command 'git')) {
    if (-not $name) { $name = (& git config --global user.name 2>$null) }
    if (-not $email) { $email = (& git config --global user.email 2>$null) }
}

$localConfig = Join-Path $HOME '.gitconfig.local'
$haveIdentity = (Test-Path $localConfig) -and (Select-String -LiteralPath $localConfig -Pattern '^\s*email\s*=' -Quiet)
if ($name -and $email -and -not $haveIdentity -and -not (Test-DryRun) -and (Test-Command 'git')) {
    $null = Invoke-Native { & git config --file $localConfig user.name $name }
    $null = Invoke-Native { & git config --file $localConfig user.email $email }
    Write-Ok "identity saved to $localConfig"
} elseif (-not $haveIdentity) {
    Write-Info "no GIT_NAME/GIT_EMAIL given, using the identity in configs/git/gitconfig"
}

Copy-Config -Source (Get-RepoPath 'configs/git/gitconfig') -Destination (Join-Path $HOME '.gitconfig')

# Windows line endings for checkouts on this machine. It goes in ~/.gitconfig.local (included last): writing it into
# ~/.gitconfig made every run see a changed file, back it up and copy it again.
if (-not (Test-DryRun) -and (Test-Command 'git')) {
    $null = Invoke-Native { & git config --file $localConfig core.autocrlf true }
}

if (-not (Test-DryRun) -and (Test-Command 'gh')) {
    $ghCode = Invoke-Native { & gh auth status }
    if ($ghCode -ne 0) { Write-Info "run 'gh auth login' once; ghclone and ghcreate use it" }
}
