$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Emacs (Doom)'

Update-SessionPath
# winget's Emacs does not always put its bin directory on PATH, so `emacs` was "not found" in PowerShell
if (-not (Test-DryRun)) {
    $emacsBin = $null
    foreach ($root in @("$env:ProgramFiles\Emacs", "${env:ProgramFiles(x86)}\Emacs", "$env:LOCALAPPDATA\Programs\Emacs")) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $found = Get-ChildItem -LiteralPath $root -Recurse -Depth 4 -Filter 'emacs.exe' -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
        if ($found) { $emacsBin = $found.DirectoryName; break }
    }
    if ($emacsBin) {
        $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
        $user = [Environment]::GetEnvironmentVariable('Path', 'User')
        $onPath = (@($machine -split ';') + @($user -split ';')) | Where-Object { $_ -and ($_.TrimEnd('\') -ieq $emacsBin.TrimEnd('\')) }
        if (-not $onPath) {
            [Environment]::SetEnvironmentVariable('Path', ((@($user -split ';' | Where-Object { $_ }) + $emacsBin) -join ';'), 'User')
            Write-Info "added $emacsBin to the user PATH"
        }
        if (($env:Path -split ';') -notcontains $emacsBin) { $env:Path += ";$emacsBin" }
    }
}
if (-not (Test-DryRun) -and -not (Test-Command 'emacs')) { Write-Warn 'emacs not on PATH yet; restart the terminal after installation (the `emacs` PowerShell function also finds it)' }
# Doom Emacs. Emacs on Windows treats %APPDATA% as "~", so Doom lives in %APPDATA%\.emacs.d and its config in
# %USERPROFILE%\.config\doom (DOOMDIR points there, same layout as Linux).
$doomDir = Join-Path $env:APPDATA '.emacs.d'
# Doom ships bin\doom.ps1 (older versions also had doom.cmd). Testing only for doom.cmd made every run treat a working
# Doom as missing, move %APPDATA%\.emacs.d to the backup folder and clone it again.
$doomBin = Join-Path (Join-Path $doomDir 'bin') 'doom.ps1'
$doomInstalled = (Test-Path -LiteralPath (Join-Path $doomDir 'lisp\doom.el')) -and
    ((Test-Path -LiteralPath $doomBin) -or (Test-Path -LiteralPath (Join-Path (Join-Path $doomDir 'bin') 'doom.cmd')))
$cfg = Join-Path (Join-Path $HOME '.config') 'doom'
$src = Get-RepoPath 'configs/doom'

if ([Environment]::GetEnvironmentVariable('DOOMDIR', 'User') -ne $cfg) {
    Invoke-Dots -Description "set DOOMDIR=$cfg" -Action { [Environment]::SetEnvironmentVariable('DOOMDIR', $cfg, 'User') }
}
$env:DOOMDIR = $cfg

# config first; vterm and tmux need a POSIX terminal, so they are left out of init.el on Windows
$initTmp = Join-Path ([IO.Path]::GetTempPath()) 'dots-doom-init.el'
Get-Content -LiteralPath (Join-Path $src 'init.el') | Where-Object { $_ -notmatch '^\s*(vterm|tmux)\b' } | Set-Content -LiteralPath $initTmp -Encoding ASCII
Copy-Config -Source $initTmp -Destination (Join-Path $cfg 'init.el')
Remove-Item -LiteralPath $initTmp -Force -ErrorAction SilentlyContinue
foreach ($f in 'config.el', 'packages.el', 'cp.el', 'themes\ayu-mirage-theme.el', 'themes\kanagawa-theme.el', 'cp\template.cpp', 'cp\template.py', 'cp\template.rs') {
    Copy-Config -Source (Join-Path $src $f) -Destination (Join-Path $cfg $f)
}

if (-not (Test-Command 'git')) { Write-Warn 'git is missing, cannot fetch Doom Emacs'; return }

$fresh = $false
if (-not $doomInstalled) {
    # no Doom here (an older plain config, or nothing): it goes to the backup folder
    Backup-Item -Path $doomDir
    Invoke-Dots -Description "git clone doomemacs -> $doomDir" -Action {
        & git clone --depth 1 --recurse-submodules --shallow-submodules --quiet https://github.com/doomemacs/doomemacs $doomDir
        if ($LASTEXITCODE -ne 0) { throw 'git clone of Doom Emacs failed' }
    }
    $fresh = $true
}

# Doom keeps its modules in a git submodule (sources\doom+). A clone without it has no modules: the sync fails and
# Emacs starts with "void-variable doom-modules". Fetch it when it is missing and sync again.
$resync = $false
if ((Test-Path -LiteralPath (Join-Path $doomDir '.gitmodules')) -and -not (Test-Path -LiteralPath (Join-Path $doomDir 'sources\doom+\modules'))) {
    Invoke-Dots -Description "fetch Doom's modules (git submodule sources\doom+)" -Action {
        $env:GIT_TERMINAL_PROMPT = '0'
        & git -C $doomDir submodule update --init --recursive --depth 1
        if ($LASTEXITCODE -ne 0) { Write-Warn "could not fetch Doom's modules (sources\doom+)" }
    }
    $resync = $true
}

# bin\ on the user PATH, so `doom` works
$doomBinDir = Join-Path $doomDir 'bin'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (@($userPath -split ';') | Where-Object { $_ -and ($_.TrimEnd('\') -ieq $doomBinDir) })) {
    Invoke-Dots -Description "add $doomBinDir to the user PATH" -Action {
        [Environment]::SetEnvironmentVariable('Path', ((@($userPath -split ';' | Where-Object { $_ }) + $doomBinDir) -join ';'), 'User')
    }
}
if (($env:Path -split ';') -notcontains $doomBinDir) { $env:Path += ";$doomBinDir" }

# install or sync only when the config changed since the last run (a first install takes many minutes)
$stampDir = Join-Path $env:LOCALAPPDATA 'dotfiles'
$stamp = Join-Path $stampDir 'doom.sync'
$want = ($src, (Join-Path $src 'themes'), (Join-Path $src 'cp') | ForEach-Object { Get-ChildItem -LiteralPath $_ -File | Sort-Object Name | Get-FileHash | ForEach-Object { $_.Hash } }) -join ''
$have = if (Test-Path -LiteralPath $stamp) { (Get-Content -LiteralPath $stamp -Raw).Trim() } else { '' }
if (-not (Test-DryRun) -and -not (Test-Command 'emacs')) { Write-Warn 'emacs is not on PATH yet; run `doom install` in a new terminal'; return }
if ($fresh -or $resync -or $have -ne $want) {
    $verb = if ($fresh) { 'install' } else { 'sync' }
    Write-Info "doom $verb (first run downloads about 100 packages, up to 40 minutes)"
    if (Test-DryRun) {
        Write-Info "[dry-run] doom $verb"
    } else {
        # -! accepts Doom's own yes/no prompts. Emacs's own prompts (such as "Select coding system (default utf-8)") get
        # an empty line, which takes their default; answering them with "y" made the sync fail halfway and left Doom
        # unable to start ("void-variable doom-modules").
        $answers = Join-Path ([IO.Path]::GetTempPath()) 'dots-doom-answers.txt'
        Set-Content -LiteralPath $answers -Value (1..200 | ForEach-Object { '' }) -Encoding ASCII
        try {
            $doomArgs = if ($fresh) { @('-!', 'install', '--no-config') } else { @('-!', 'sync') }
            # doom.ps1 is a script, so it runs through PowerShell (7 when installed, else Windows PowerShell)
            $psExe = (Get-Command pwsh -ErrorAction SilentlyContinue | Select-Object -First 1).Source
            if (-not $psExe) { $psExe = (Get-Command powershell -ErrorAction Stop | Select-Object -First 1).Source }
            $psArgs = @('-NoLogo', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $doomBin + '"')) + $doomArgs
            $proc = Start-Process -FilePath $psExe -ArgumentList $psArgs -RedirectStandardInput $answers -NoNewWindow -PassThru -ErrorAction Stop
            $null = $proc.Handle
            if (-not $proc.WaitForExit(40 * 60 * 1000)) {
                try { & taskkill.exe /PID $proc.Id /T /F 2>&1 | Out-Null } catch { }
                Write-Warn "doom $verb timed out; run 'doom sync' by hand"
            } else {
                $proc.WaitForExit()
                $proc.Refresh()
                if ($proc.ExitCode -eq 0) {
                    New-Item -ItemType Directory -Force -Path $stampDir | Out-Null
                    Set-Content -LiteralPath $stamp -Value $want -Encoding ASCII
                    Write-Ok 'Doom Emacs ready: run emacs (SPC is the leader key, SPC h t is the tutorial); doom doctor checks the setup'
                } else {
                    Write-Warn "doom $verb exited with $($proc.ExitCode); run 'doom sync' and 'doom doctor' in a new terminal"
                }
            }
        } catch {
            Write-Warn "could not run doom: $($_.Exception.Message)"
        } finally {
            Remove-Item -LiteralPath $answers -Force -ErrorAction SilentlyContinue
        }
    }
} else {
    Write-Info 'Doom Emacs config unchanged since the last sync'
}
