#!/usr/bin/env bash
# NixOS install. Run as your normal user from the clone: nix/install.sh
# Asks for the username and hostname (and a password if that user does not exist yet), then the sudo password,
# and runs on its own from there:
# 1. user and host into nix/host.nix (every other file reads them from there),
#    hardware config and stateVersion from /etc/nixos
# 2. nixos-rebuild switch
# 3. configs/ copied into the user's home; anything replaced goes to ~/.dotfiles-backup/<time>
# USER_NAME=... HOST_NAME=... skip the prompts.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export NIX_CONFIG="experimental-features = nix-command flakes"
export GIT_TERMINAL_PROMPT=0

# a fresh NixOS has no git, and flakes need it: re-run inside a shell that has it
if ! command -v git >/dev/null 2>&1; then
  exec nix-shell -p git --run "bash '$ROOT/nix/install.sh'"
fi

((EUID != 0)) || { echo "run as your normal user, not root" >&2; exit 1; }

ask() { # prompt default regex -> answer on stdout
  local answer
  while true; do
    read -rp "$1 [$2]: " answer </dev/tty
    answer="${answer:-$2}"
    [[ "$answer" =~ $3 ]] && { printf '%s' "$answer"; return 0; }
    echo "  not valid, try again" >/dev/tty
  done
}
user_re='^[a-z_][a-z0-9_-]{0,31}$'
host_re='^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$'
user="${USER_NAME:-$(ask "Username" "$(id -un)" "$user_re")}"
host="${HOST_NAME:-$(ask "Hostname" "$(hostname)" "$host_re")}"
[[ "$user" =~ $user_re ]] || { echo "invalid username: $user" >&2; exit 1; }
[[ "$host" =~ $host_re ]] || { echo "invalid hostname: $host" >&2; exit 1; }

# a new user needs a password to log in; asked now so the rest runs unattended (never written to disk)
password=""
if ! id "$user" >/dev/null 2>&1; then
  while true; do
    read -rsp "Password for new user $user: " password </dev/tty; echo >/dev/tty
    read -rsp "Again: " again </dev/tty; echo >/dev/tty
    [[ -n "$password" && "$password" == "$again" ]] && break
    echo "  empty or not the same, try again" >/dev/tty
  done
  unset again
fi

sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done &
trap 'kill $! 2>/dev/null || true' EXIT

cd "$ROOT"
printf '# Your login name and hostname (written by nix/install.sh).\n{\n  user = "%s";\n  host = "%s";\n}\n' "$user" "$host" >nix/host.nix

hw=nix/hardware-configuration.nix
if [[ ! -f "$hw" ]]; then
  if [[ -f /etc/nixos/hardware-configuration.nix ]]; then
    cp /etc/nixos/hardware-configuration.nix "$hw"
  else
    sudo nixos-generate-config --show-hardware-config | tee "$hw" >/dev/null
  fi
fi
sv="$(sed -n 's/.*system\.stateVersion *= *"\([0-9.]*\)".*/\1/p' /etc/nixos/configuration.nix 2>/dev/null | head -n1)"
[[ -n "$sv" ]] && sed -i "s/system\.stateVersion = \"[0-9.]*\";/system.stateVersion = \"$sv\";/" nix/configuration.nix
git add nix/host.nix "$hw" nix/configuration.nix # flakes only see tracked files

sudo --preserve-env=NIX_CONFIG nixos-rebuild switch --flake ".#$host"

if [[ -n "$password" ]]; then
  printf '%s:%s\n' "$user" "$password" | sudo chpasswd
  unset password
fi

# configs into the user's home (as root, then handed to the user, when that is not you)
home="$(getent passwd "$user" | cut -d: -f6)"
as=()
[[ "$user" == "$(id -un)" ]] || as=(sudo)
backup="$home/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
own() { ((${#as[@]} == 0)) || sudo chown -R "$user:users" "$@"; }
place() { # repo path -> destination under the user's home; replaced files are moved to the backup first
  local src="$ROOT/configs/$1" dst="$home/$2"
  if "${as[@]}" test -e "$dst" || "${as[@]}" test -L "$dst"; then
    "${as[@]}" diff -rq "$src" "$dst" >/dev/null 2>&1 && return 0
    "${as[@]}" mkdir -p "$backup/$(dirname "$2")"
    "${as[@]}" mv "$dst" "$backup/$2"
    own "$home/.dotfiles-backup"
  fi
  "${as[@]}" mkdir -p "$(dirname "$dst")"
  "${as[@]}" cp -R "$src" "$dst"
  own "$dst" "$(dirname "$dst")"
}
place fish/config.fish .config/fish/config.fish
place starship/starship.toml .config/starship.toml
place tmux/tmux.conf .config/tmux/tmux.conf
place git/gitconfig .gitconfig
place ghostty/config .config/ghostty/config
place nvim .config/nvim
place niri/config.kdl .config/niri/config.kdl
place noctalia/dotfiles.toml .config/noctalia/dotfiles.toml
place noctalia/palettes/Kanagawa.json .config/noctalia/palettes/Kanagawa.json
place fuzzel/fuzzel.ini .config/fuzzel/fuzzel.ini
"${as[@]}" test -d "$backup" && echo "replaced files are in $backup"
echo "done: reboot and log in as $user. Later changes: sudo nixos-rebuild switch --flake $ROOT#$host"
