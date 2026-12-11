#!/usr/bin/env bash
# One-line install (CachyOS/Arch, Fedora, Kali):
#   curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash
#   curl -fsSL .../bootstrap.sh | bash -s -- --preset cli      (options are passed to dots)
# Clones the repo to ~/.dotfiles (or updates it) and runs ~/.dotfiles/dots.
set -Eeuo pipefail
dest="${DOTS_HOME:-$HOME/.dotfiles}"
has() { command -v "$1" >/dev/null 2>&1; }

if ! has git; then
  if has pacman; then sudo pacman -Sy --needed --noconfirm git
  elif has dnf; then sudo dnf install -y git
  elif has apt-get; then sudo apt-get update && sudo apt-get install -y git
  else echo "install git and run again" >&2; exit 1
  fi
fi
if [[ -d "$dest/.git" ]]; then
  git -C "$dest" pull --ff-only --quiet || echo "could not fast-forward $dest, using what is there"
else
  git clone --depth 1 --quiet https://github.com/0xhealer/dotfiles.git "$dest"
fi
exec "$dest/dots" "$@" </dev/tty
