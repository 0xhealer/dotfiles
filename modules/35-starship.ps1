$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Starship'

if (-not (Test-DryRun) -and -not (Test-Command 'starship')) {
    Write-Warn 'starship is not on PATH yet; it is installed by the packages module (restart the terminal)'
}
Copy-Config -Source (Get-RepoPath 'configs/starship/starship.toml') -Destination (Join-Path (Join-Path $HOME '.config') 'starship.toml')

# Default theme is Ayu Mirage. The mode file is only created on the first run, so a later
# `theme ...` choice survives re-runs; the copied starship.toml gets the palette that matches the current mode.
$themeDir = Join-Path (Join-Path $HOME '.config') 'theme'
$modeFile = Join-Path $themeDir 'mode'
if (-not (Test-DryRun)) {
    if (-not (Test-Path -LiteralPath $modeFile)) {
        New-Item -ItemType Directory -Force -Path $themeDir | Out-Null
        Set-Content -LiteralPath $modeFile -Value 'ayu-mirage' -NoNewline
        Set-Content -LiteralPath (Join-Path $themeDir 'nvim-colorscheme') -Value 'ayu-mirage' -NoNewline
        New-Item -ItemType File -Force -Path (Join-Path $themeDir '.ayu-mirage-default') | Out-Null
        Write-Ok 'default theme: Ayu Mirage (wallpaper colours are Linux only)'
    } elseif (-not (Test-Path -LiteralPath (Join-Path $themeDir '.ayu-mirage-default'))) {
        # one-time move to the new default; later `theme ...` choices are kept
        Set-Content -LiteralPath $modeFile -Value 'ayu-mirage' -NoNewline
        Set-Content -LiteralPath (Join-Path $themeDir 'nvim-colorscheme') -Value 'ayu-mirage' -NoNewline
        New-Item -ItemType File -Force -Path (Join-Path $themeDir '.ayu-mirage-default') | Out-Null
        Write-Ok 'default theme moved to Ayu Mirage'
    }
    $mode = (Get-Content -LiteralPath $modeFile -Raw).Trim()
    if ($mode -in @('butter', 'rose-pine', 'solarized-osaka', 'nosferatu')) { $mode = 'ayu-mirage'; Set-Content -LiteralPath $modeFile -Value $mode -NoNewline }  # removed themes
    $palette = @{ 'ayu-mirage' = 'ayu_mirage' }[$mode]
    $sp = Join-Path (Join-Path $HOME '.config') 'starship.toml'
    if ($palette -and (Test-Path -LiteralPath $sp)) {
        $utf8 = [System.Text.UTF8Encoding]::new($false)
        $t = [System.IO.File]::ReadAllText($sp, $utf8)
        [System.IO.File]::WriteAllText($sp, [regex]::Replace($t, '(?m)^palette\s*=\s*"[^"]*"', "palette = `"$palette`"", 1), $utf8)
    }
}
