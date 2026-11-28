# Emacs from PowerShell. `emacs [file|dir ...]` opens the GUI window and gives the prompt back at once (plain emacs.exe
# keeps the shell busy until the window closes). Flags that need the console (-nw, --batch, --version, ...) run emacs.exe
# directly. Works even if the Emacs bin directory is not on PATH yet.
function Get-EmacsBin {
    $found = Get-Command emacs.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return (Split-Path $found.Source -Parent) }
    foreach ($root in @("$env:ProgramFiles\Emacs", "${env:ProgramFiles(x86)}\Emacs", "$env:LOCALAPPDATA\Programs\Emacs", "$HOME\scoop\apps\emacs\current", 'C:\tools\emacs')) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $exe = Get-ChildItem -LiteralPath $root -Recurse -Depth 4 -Filter 'emacs.exe' -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($exe) { return $exe.DirectoryName }
    }
    return $null
}

function emacs {
    $bin = Get-EmacsBin
    if (-not $bin) { Write-Warning 'Emacs not found; install it with: winget install --id GNU.Emacs --source winget'; return }
    $consoleFlags = '^(-nw|--no-window-system|-batch|--batch|-version|--version|-help|--help|--script|--daemon|--fg-daemon|--debug-init|--eval)$'
    if ($args | Where-Object { $_ -match $consoleFlags }) { & (Join-Path $bin 'emacs.exe') @args; return }
    $run = Join-Path $bin 'runemacs.exe'
    if (-not (Test-Path -LiteralPath $run)) { $run = Join-Path $bin 'emacs.exe' }
    $quoted = @($args | ForEach-Object { '"' + $_ + '"' })
    if ($quoted.Count -gt 0) { Start-Process -FilePath $run -ArgumentList $quoted -WorkingDirectory $PWD.ProviderPath }
    else { Start-Process -FilePath $run -WorkingDirectory $PWD.ProviderPath }
}

function e { emacs @args }
