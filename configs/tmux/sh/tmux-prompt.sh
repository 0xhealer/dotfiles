#!/usr/bin/env bash
set -euo pipefail

kind=${1:-}
case $kind in
  new-session|rename-session|rename-window) ;;
  *)
    printf 'tmux-prompt: unknown prompt type\n' >&2
    exit 2
    ;;
esac

session_id=$(tmux display-message -p '#{session_id}')
window_id=$(tmux display-message -p '#{window_id}')
client_tty=$(tmux display-message -p '#{client_tty}')
pane_cwd=$(tmux display-message -p '#{pane_current_path}')

case $kind in
  new-session)
    title=' New session '
    initial=''
    ;;
  rename-session)
    title=' Rename session '
    initial=$(tmux display-message -p '#S')
    ;;
  rename-window)
    title=' Rename window '
    initial=$(tmux display-message -p '#W')
    ;;
esac

value=''
if ! read -e -r -p '  ' -i "$initial" value; then
  exit 0
fi
[[ -n $value ]] || exit 0

case $kind in
  new-session)
    if ! tmux has-session -t "=$value" 2>/dev/null; then
      tmux new-session -d -s "$value" -c "$pane_cwd"
    fi
    tmux switch-client -c "$client_tty" -t "=$value"
    ;;
  rename-session)
    tmux rename-session -t "$session_id" "$value"
    ;;
  rename-window)
    tmux rename-window -t "$window_id" "$value"
    ;;
esac
