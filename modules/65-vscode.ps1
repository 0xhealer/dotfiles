$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Visual Studio Code Insiders'

$userDir = Join-Path (Join-Path $env:APPDATA 'Code - Insiders') 'User'
Copy-Config -Source (Get-RepoPath 'configs/vscode/settings.json') -Destination (Join-Path $userDir 'settings.json')
Copy-Config -Source (Get-RepoPath 'configs/vscode/keybindings.json') -Destination (Join-Path $userDir 'keybindings.json')

# Ayu Mirage colour theme (a local extension, rendered from configs/matugen/templates/vscode-theme.json)
$themeDir = Join-Path $env:USERPROFILE '.vscode-insiders\extensions\dotfiles.ayu-mirage-theme-1.0.0'
Invoke-Dots -Description "install the Ayu Mirage theme -> $themeDir" -Action {
    New-Item -ItemType Directory -Force -Path (Join-Path $themeDir 'themes') | Out-Null
    Copy-Item -LiteralPath (Get-RepoPath 'configs/vscode-theme/package.json') -Destination $themeDir -Force
    Copy-Item -LiteralPath (Get-RepoPath 'configs/vscode-theme/themes/ayu-mirage-color-theme.json') -Destination (Join-Path $themeDir 'themes') -Force
    Copy-Item -LiteralPath (Get-RepoPath 'configs/vscode-theme/themes/kanagawa-color-theme.json') -Destination (Join-Path $themeDir 'themes') -Force
}

Update-SessionPath
$extensions = @(Get-PackageList -Path (Get-RepoPath 'packages/vscode-extensions.txt'))
if (Test-DryRun) {
    foreach ($ext in $extensions) { Write-Host "    [dry-run] code-insiders --install-extension $ext" }
} elseif (Test-Command 'code-insiders') {
    $env:NODE_NO_WARNINGS = '1'
    foreach ($ext in $extensions) {
        $code = Invoke-Native { & code-insiders --install-extension $ext --force }
        if ($code -ne 0) { Write-Warn "extension failed: $ext" }
    }
} else {
    Write-Warn 'code-insiders not on PATH yet; restart the terminal and run: .\install.ps1 -Modules vscode'
}
