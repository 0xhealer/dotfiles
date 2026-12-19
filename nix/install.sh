#!/usr/bin/env bash
# NixOS install, unattended after the one sudo password. Run as your normal user from the clone: nix/install.sh
# 1. user and host into nix/host.nix (USER_NAME / HOST_NAME override), hardware config and stateVersion from /etc/nixos
# 2. nixos-rebuild switch
# 3. configs/ copied into $HOME; anything replaced goes to ~/.dotfiles-backup/<time>
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export NIX_CONFIG="experimental-features = nix-command flakes"
export GIT_TERMINAL_PROMPT=0

# a fresh NixOS has no git, and flakes need it: re-run inside a shell that has it
if ! command -v git >/dev/null 2>&1; then
  exec nix-shell -p git --run "bash '$ROOT/nix/install.sh'"
fi

((EUID != 0)) || { echo "run as your normal user, not root" >&2; exit 1; }
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done &
trap 'kill $! 2>/dev/null || true' EXIT

cd "$ROOT"
user="${USER_NAME:-$(id -un)}"
host="${HOST_NAME:-$(hostname)}"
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

backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
place() { # repo path -> destination; replaced files are moved to the backup first
  local src="$ROOT/configs/$1" dst="$2"
  if [[ -e "$dst" || -L "$dst" ]]; then
    diff -rq "$src" "$dst" >/dev/null 2>&1 && return 0
    mkdir -p "$backup/$(dirname "${dst#"$HOME"/}")"
    mv "$dst" "$backup/${dst#"$HOME"/}"
  fi
  mkdir -p "$(dirname "$dst")"
  cp -R "$src" "$dst"
}
place fish/config.fish "$HOME/.config/fish/config.fish"
place starship/starship.toml "$HOME/.config/starship.toml"
place tmux/tmux.conf "$HOME/.config/tmux/tmux.conf"
place git/gitconfig "$HOME/.gitconfig"
place ghostty/config "$HOME/.config/ghostty/config"
place nvim "$HOME/.config/nvim"
place niri/config.kdl "$HOME/.config/niri/config.kdl"
place noctalia/dotfiles.toml "$HOME/.config/noctalia/dotfiles.toml"
place noctalia/palettes/Kanagawa.json "$HOME/.config/noctalia/palettes/Kanagawa.json"
place fuzzel/fuzzel.ini "$HOME/.config/fuzzel/fuzzel.ini"
[[ -d "$backup" ]] && echo "replaced files are in $backup"
echo "done: reboot to log in to niri"
