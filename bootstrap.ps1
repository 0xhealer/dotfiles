# One-line install for Windows (run in PowerShell, not as administrator; it asks for rights itself):
#   irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
# With options (a preset, modules, a dry run), set DOTS_ARGS first:
#   $env:DOTS_ARGS = '--preset=general'; irm https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.ps1 | iex
# It fetches the repo to ~\.dotfiles, then runs dots.cmd with your options (none = the full Windows install).
# Env: DOTS_REPO (0xhealer/dotfiles), DOTS_BRANCH (main), DOTS_HOME (~\.dotfiles), DOTS_NO_RUN=1 (fetch only).
# No 'exit' on purpose: this runs inside iex, and exit would close your terminal.

function Invoke-DotsBootstrap {
    $ErrorActionPreference = 'Stop'
    $repo = if ($env:DOTS_REPO) { $env:DOTS_REPO } else { '0xhealer/dotfiles' }
    $branch = if ($env:DOTS_BRANCH) { $env:DOTS_BRANCH } else { 'main' }
    $dest = if ($env:DOTS_HOME) { $env:DOTS_HOME } else { Join-Path $HOME '.dotfiles' }

    Write-Host ''
    Write-Host '==> dotfiles bootstrap' -ForegroundColor Cyan
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git -and (Test-Path -LiteralPath (Join-Path $dest '.git'))) {
        Write-Host "  updating $dest"
        & git -C $dest pull --ff-only --quiet
    } else {
        if (Test-Path -LiteralPath $dest) {
            $old = "$dest.bak-" + (Get-Date -Format 'yyyyMMdd-HHmmss')
            Move-Item -LiteralPath $dest -Destination $old
            Write-Host "  moved the old folder to $old"
        }
        if ($git) {
            Write-Host "  cloning https://github.com/$repo ($branch)"
            & git clone --depth 1 --branch $branch --quiet "https://github.com/$repo.git" $dest
        } else {
            # no git yet: download the zip, no installer needed
            Write-Host "  git not found, downloading the zip of $repo"
            $zip = Join-Path ([IO.Path]::GetTempPath()) 'dotfiles.zip'
            $tmp = Join-Path ([IO.Path]::GetTempPath()) ('dotfiles-' + [guid]::NewGuid().ToString('N'))
            Invoke-WebRequest -Uri "https://github.com/$repo/archive/refs/heads/$branch.zip" -OutFile $zip -UseBasicParsing
            Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
            $inner = Get-ChildItem -LiteralPath $tmp -Directory | Select-Object -First 1
            Move-Item -LiteralPath $inner.FullName -Destination $dest
            Remove-Item -LiteralPath $zip, $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    if ($env:DOTS_NO_RUN -eq '1') {
        Write-Host "  fetched to $dest. Next: $dest\dots.cmd --list-packages  |  --preset=general"
        return
    }
    $dotsArgs = @()
    if ($env:DOTS_ARGS) { $dotsArgs = @($env:DOTS_ARGS -split '\s+' | Where-Object { $_ }) }
    & (Join-Path $dest 'dots.cmd') @dotsArgs
}

try { Invoke-DotsBootstrap } catch { Write-Host "  bootstrap failed: $($_.Exception.Message)" -ForegroundColor Red }
