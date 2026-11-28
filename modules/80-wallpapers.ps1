$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Wallpapers'

# the wallpapers live in their own repo so this one stays small; override with DOTS_WALLPAPERS_REPO
$repo = if ($env:DOTS_WALLPAPERS_REPO) { $env:DOTS_WALLPAPERS_REPO } else { 'https://github.com/0xhealer/wallpapers.git' }
$dest = Join-Path (Join-Path $HOME 'Pictures') 'Wallpapers'

if (-not (Test-Command 'git')) { throw 'git is needed to fetch the wallpapers' }
if (Test-Path -LiteralPath (Join-Path $dest '.git')) {
    Invoke-Dots -Description "git pull $dest" -Action { & git -C $dest pull --ff-only --quiet }
} elseif ((Test-Path -LiteralPath $dest) -and @(Get-ChildItem -LiteralPath $dest -Force).Count -gt 0) {
    Write-Info "$dest already has files, leaving them alone"
} else {
    Invoke-Dots -Description "git clone $repo -> $dest" -Action {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
        & git clone --depth 1 --quiet $repo $dest
    }
}
$count = @(Get-ChildItem -LiteralPath $dest -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in '.jpg', '.jpeg', '.png', '.webp' }).Count
Write-Ok "$count wallpapers available in $dest"
