# Mirrors configs/powershell/powershell/functions/emacs.ps1: the GUI opens detached, console flags run in place
emacs() {
  if (( ! $+commands[emacs] )); then
    echo "emacs not found; install it with your package manager" >&2
    return 1
  fi
  local a
  for a in "$@"; do
    case $a in
      -nw|--no-window-system|-batch|--batch|-version|--version|-help|--help|--script|--daemon|--fg-daemon|--debug-init|--eval)
        command emacs "$@"; return ;;
    esac
  done
  if [[ -n $DISPLAY || -n $WAYLAND_DISPLAY ]]; then
    (command emacs "$@" >/dev/null 2>&1 &)
  else
    command emacs -nw "$@"
  fi
}

e() { emacs "$@"; }
