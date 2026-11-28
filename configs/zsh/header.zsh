# Session banner (distro icon, OS, kernel, WM, shell): configs/scripts/shell-header, shared by bash, zsh and fish
if [[ -o interactive && -t 1 && -z ${_DOTS_HEADER_SHOWN:-} && $TERM != dumb ]]; then
  _DOTS_HEADER_SHOWN=1
  export _DOTS_HEADER_SHOWN
  hdr="$HOME/.local/bin/shell-header"
  [[ -x $hdr ]] || hdr="${commands[shell-header]:-}"
  [[ -n $hdr ]] && SHELL_VER="$ZSH_VERSION" "$hdr" zsh
  unset hdr
fi
