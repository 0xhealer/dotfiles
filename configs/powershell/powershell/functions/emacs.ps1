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

# `doom emacs` runs Doom's own launcher, which writes "C:/Program Files/.../emacs.exe --init-directory ..." unquoted into
# a temporary script, so it fails on any Emacs path with a space (doomemacs bin/doom-emacs). Doom lives in
# %APPDATA%\.emacs.d, the folder Emacs loads by default, so the launcher adds nothing here: send `doom emacs` to the
# emacs function above and every other verb (sync, doctor, upgrade, ...) to Doom unchanged.
function doom {
    if ($args.Count -gt 0 -and $args[0] -eq 'emacs') {
        $rest = @($args | Select-Object -Skip 1)
        emacs @rest
        return
    }
    $bin = Get-Command doom -CommandType ExternalScript, Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $bin) { Write-Warning 'doom not found; run the emacs step: dots.cmd --packages=emacs'; return }
    & $bin.Source @args
}
