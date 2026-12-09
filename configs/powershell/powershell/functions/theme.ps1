# theme ayu-mirage | kanagawa | status
# Switches Windows Terminal, Starship, PSReadLine, Neovim and VS Code together. Default: ayu-mirage. (Wallpaper colours are Linux only.)
function theme {
    param([Parameter(Position = 0)][ValidateSet('ayu-mirage', 'kanagawa', 'wallpaper', 'status')][string]$Mode = 'status')

    $cfg = Join-Path $HOME '.config\theme'
    if ($Mode -eq 'status') { "theme: $(Get-ThemeMode)"; return }
    if ($Mode -eq 'wallpaper') { Write-Warning 'wallpaper colours are Linux only (matugen/Noctalia); use ayu-mirage or kanagawa'; return }

    $scheme = @{ 'ayu-mirage' = 'Ayu Mirage'; 'kanagawa' = 'Kanagawa Wave' }[$Mode]
    $palette = @{ 'ayu-mirage' = 'ayu_mirage'; 'kanagawa' = 'kanagawa' }[$Mode]
    $nvim = @{ 'ayu-mirage' = 'ayu-mirage'; 'kanagawa' = 'kanagawa' }[$Mode]

    New-Item -ItemType Directory -Force -Path $cfg | Out-Null
    Set-Content -Path (Join-Path $cfg 'mode') -Value $Mode -NoNewline
    Set-Content -Path (Join-Path $cfg 'nvim-colorscheme') -Value $nvim -NoNewline

    # Windows Terminal (store, preview and unpackaged installs); text edit keeps the comments in settings.json
    $paths = @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Filter 'Microsoft.WindowsTerminal*' -Directory -ErrorAction SilentlyContinue |
            ForEach-Object { Join-Path $_.FullName 'LocalState\settings.json' }) +
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json')
    foreach ($p in $paths | Where-Object { Test-Path $_ }) {
        $t = Get-Content $p -Raw
        $n = [regex]::Replace($t, '("colorScheme"\s*:\s*)"[^"]*"', "`$1`"$scheme`"", 1)
        if ($n -ne $t) { Set-Content -Path $p -Value $n -NoNewline }
    }

    # Starship
    $sp = Join-Path $HOME '.config\starship.toml'
    if (Test-Path $sp) {
        # explicit UTF-8: Windows PowerShell 5.1 would otherwise read and write ANSI and garble the prompt glyphs
        $t = [System.IO.File]::ReadAllText($sp, [System.Text.UTF8Encoding]::new($false))
        [System.IO.File]::WriteAllText($sp, [regex]::Replace($t, '(?m)^palette\s*=\s*"[^"]*"', "palette = `"$palette`"", 1), [System.Text.UTF8Encoding]::new($false))
    }

    # VS Code Insiders: the local Ayu Mirage or Kanagawa Wave theme
    $vs = Join-Path $env:APPDATA 'Code - Insiders\User\settings.json'
    if (Test-Path $vs) {
        $vsTheme = $scheme
        $t = [System.IO.File]::ReadAllText($vs, [System.Text.UTF8Encoding]::new($false))
        $n = [regex]::Replace($t, '("workbench\.colorTheme"\s*:\s*)"[^"]*"', "`$1`"$vsTheme`"", 1)
        if ($n -ne $t) { [System.IO.File]::WriteAllText($vs, $n, [System.Text.UTF8Encoding]::new($false)) }
    }

    Set-PSReadLineTheme $Mode
    "theme: $Mode (open Neovim windows pick it up on focus)"
}
