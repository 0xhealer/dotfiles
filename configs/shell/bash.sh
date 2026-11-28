# shellcheck shell=bash
# bash: Starship prompt and the session banner (sourced from ~/.bashrc by the installer)
[[ $- == *i* ]] || return 0
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
if [[ -z ${_DOTS_HEADER_SHOWN:-} && -t 1 && $TERM != dumb ]]; then
  _DOTS_HEADER_SHOWN=1
  export _DOTS_HEADER_SHOWN
  hdr="$HOME/.local/bin/shell-header"
  [[ -x $hdr ]] || hdr="$(command -v shell-header 2>/dev/null)"
  [[ -n $hdr ]] && SHELL_VER="$BASH_VERSION" "$hdr" bash
  unset hdr
fi
