$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'Emacs (optional, secondary editor)'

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
# Emacs on Windows reads %APPDATA%\.emacs.d\init.el
Copy-Config -Source (Get-RepoPath 'configs/emacs/init.el') -Destination (Join-Path (Join-Path $env:APPDATA '.emacs.d') 'init.el')
Copy-Config -Source (Get-RepoPath 'configs/emacs/ayu-mirage-theme.el') -Destination (Join-Path (Join-Path $env:APPDATA '.emacs.d') 'ayu-mirage-theme.el')
Copy-Config -Source (Get-RepoPath 'configs/emacs/cp.el') -Destination (Join-Path (Join-Path $env:APPDATA '.emacs.d') 'cp.el')
foreach ($t in 'cpp', 'py', 'rs') { Copy-Config -Source (Get-RepoPath "configs/emacs/cp/template.$t") -Destination (Join-Path (Join-Path (Join-Path $env:APPDATA '.emacs.d') 'cp') "template.$t") }

# Install the MELPA packages now (batch mode, with a time limit). Otherwise the first normal launch downloads them
# inside startup, and the window stays blank or closed for minutes, which looks like Emacs "not opening".
if (-not (Test-DryRun) -and (Test-Command 'emacs')) {
    Write-Info 'installing Emacs packages (batch, up to 15 minutes)'
    try {
        $emacs = (Get-Command emacs -ErrorAction Stop).Source
        $init = Join-Path (Join-Path $env:APPDATA '.emacs.d') 'init.el'
        $code = Start-TimedProcess -FilePath $emacs -Arguments @('--batch', '-l', ('"' + $init + '"'), '--eval', '(kill-emacs)') -Minutes 15
        if ($null -eq $code) { Write-Warn 'emacs package install timed out; start Emacs once and let it finish' }
        elseif ($code -ne 0) { Write-Warn "emacs package install exited with $code; start Emacs and check *Messages* (or run: emacs --debug-init)" }
        else { Write-Ok 'Emacs packages installed' }
    } catch {
        Write-Warn "could not run emacs: $($_.Exception.Message)"
    }
}
