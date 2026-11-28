#!/usr/bin/env bash
set -u

session_id=$(tmux display-message -p '#{session_id}' 2>/dev/null) || {
  printf 'tmux-kill-confirm: could not determine the current session\n' >&2
  exit 2
}
pane_id=$(tmux display-message -p '#{pane_id}' 2>/dev/null) || pane_id=''
session_name=$(tmux display-message -p '#{session_name}' 2>/dev/null) || session_name=unknown
server_socket=$(tmux display-message -p '#{socket_path}' 2>/dev/null) || server_socket=''

printf 'Kill session %s? (y/n) ' "$session_name"
IFS= read -r -n 1 answer || true
printf '\n'

case $answer in
  y|Y)
    exec ~/.config/tmux/sh/tmux-delete-session.sh "$session_id" "$pane_id" "$server_socket"
    ;;
  *)
    exit 0
    ;;
esac
