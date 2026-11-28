# This file used to hand-roll its own `prompt` function (a PowerShell port
# of bash/prompt.bash) with no connection to Starship at all. That's why
# starship.toml was never actually rendering: this function was defining
# `prompt` first, then zoxide.ps1 (loaded alphabetically after this file)
# wrapped THIS function as $__zoxide_prompt_old - starship.exe was never
# invoked anywhere in the chain.
#
# Fix: let Starship's own init define `prompt` instead. This one line does
# everything the old hand-rolled function did (time/user/host/dir/git/exit
# status/champagne character) via starship.toml, plus every language
# module in that file, which the old function had no way to replicate.
# Because this still loads alphabetically before zoxide.ps1, zoxide will
# wrap the REAL starship prompt function this time instead of a dead one.
Import-CachedInit -Tool starship -InitArgs @('init', 'powershell', '--print-full-init')

# The session banner lives in header.ps1 (distro icon, OS, build, shell), loaded right after this file.
