# PowerShell 7 profile. Machine-only settings go in local.ps1 next to this file (not in git).
$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'
$env:STARSHIP_CONFIG = Join-Path $HOME '.config\starship.toml'

Set-PSReadLineOption -EditMode Windows -PredictionSource History -HistoryNoDuplicates
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord 'Ctrl+Backspace' -Function BackwardKillWord

Remove-Item Alias:gc, Alias:gp, Alias:gl -Force -ErrorAction SilentlyContinue
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function v { nvim @args }
function g { git @args }
function gs { git status @args }
function ga { git add @args }
function gc { git commit @args }
function gp { git push @args }
function gl { git log --oneline --graph --decorate @args }
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza -al --group-directories-first --icons @args }
    function lt { eza --tree --level=2 --icons @args }
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) { Invoke-Expression (& { (zoxide init powershell | Out-String) }) }
if (Get-Command starship -ErrorAction SilentlyContinue) { Invoke-Expression (& starship init powershell) }

$localProfile = Join-Path (Split-Path $PROFILE -Parent) 'local.ps1'
if (Test-Path $localProfile) { . $localProfile }
