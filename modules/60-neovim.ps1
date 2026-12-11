$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

# Neovim 0.13+ with configs/nvim, the TypeScript and Python language servers, and its plugins
Write-Step 'Neovim'
Update-SessionPath

if (-not (Test-DryRun)) {
    if (-not (Test-Command 'nvim')) {
        Write-Warn 'nvim is not on PATH yet: restart the terminal after the packages module'
    } else {
        $ver = (& nvim --version | Select-Object -First 1) -replace '^NVIM v', ''
        if ([version]($ver -replace '[^0-9.].*$', '') -lt [version]'0.13') { Write-Warn "Neovim $ver is too old for this config (needs 0.13): winget upgrade Neovim.Neovim" }
    }
    if (Test-Command 'npm') {
        if (-not (Test-Command 'typescript-language-server') -or -not (Test-Command 'basedpyright-langserver')) {
            $code = Invoke-Native { & npm install -g typescript typescript-language-server basedpyright }
            if ($code -ne 0) { Write-Warn 'npm could not install the TypeScript and Python language servers' }
        }
    } else {
        Write-Warn 'npm not on PATH yet: restart the terminal and run dots.cmd neovim for the TypeScript and Python servers'
    }
}

Set-ConfigDir -Source (Get-RepoPath 'configs/nvim') -Destination (Join-Path $env:LOCALAPPDATA 'nvim')

# install the plugins now (vim.pack, pinned by nvim-pack-lock.json) instead of on the first start
if (-not (Test-DryRun) -and (Test-Command 'nvim')) {
    $code = Invoke-Native { & nvim --headless '+qa' }
    if ($code -ne 0) { Write-Warn 'plugin install reported an error; open nvim to see it' }
}
Write-Ok 'Neovim ready (debugger: lldb-dap from LLVM)'
