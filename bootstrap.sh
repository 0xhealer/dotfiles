#!/usr/bin/env bash
# One-line install for Arch/CachyOS, Fedora, Debian/Ubuntu/Kali:
#   curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash
# With options (a preset, packages, a dry run):
#   curl -fsSL https://raw.githubusercontent.com/0xhealer/dotfiles/main/bootstrap.sh | bash -s -- --preset=general
#   curl -fsSL .../bootstrap.sh | bash -s -- --dry-run --packages=zsh,nvim
# It fetches the repo to ~/.dotfiles, sets up the `dots` command, then runs `dots` with your options
# (no options = the full install for this distro). Read the script first if you like: it is short.
# Env: DOTS_REPO (0xhealer/dotfiles), DOTS_BRANCH (main), DOTS_HOME (~/.dotfiles), DOTS_NO_RUN=1 (fetch only),
#      DOTS_SRC=DIR (copy from a local folder instead of GitHub; for testing).
set -Eeuo pipefail

repo="${DOTS_REPO:-0xhealer/dotfiles}"
branch="${DOTS_BRANCH:-main}"
dest="${DOTS_HOME:-$HOME/.dotfiles}"

say() { printf '  %s\n' "$*"; }
die() { printf '  x %s\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }

[[ "$(uname -s)" == Linux ]] || die "this script is for Linux (Windows: see bootstrap.ps1)"
((EUID != 0)) || [[ "${DOTS_ALLOW_ROOT:-}" == 1 ]] || die "run as your normal user, not root (sudo is used where needed)"

printf '\n==> dotfiles bootstrap\n'

# git, curl and tar are the only things needed to start
need=()
for t in git curl tar; do has "$t" || need+=("$t"); done
if ((${#need[@]})); then
  say "installing ${need[*]}"
  has sudo || die "sudo is needed to install ${need[*]}"
  if has pacman; then sudo pacman -Sy --needed --noconfirm "${need[@]}"
  elif has dnf; then sudo dnf install -y "${need[@]}"
  elif has apt-get; then sudo apt-get update && sudo apt-get install -y "${need[@]}"
  else die "unknown package manager; install ${need[*]} and run again"
  fi
fi

# fetch the repo
if [[ -n "${DOTS_SRC:-}" ]]; then
  say "copying $DOTS_SRC to $dest"
  rm -rf "$dest"
  mkdir -p "$dest"
  (cd "$DOTS_SRC" && tar --exclude=./.git -cf - .) | (cd "$dest" && tar -xf -)
elif [[ -d "$dest/.git" ]]; then
  say "updating $dest"
  git -C "$dest" pull --ff-only --quiet || say "could not fast-forward, using what is there"
else
  if [[ -e "$dest" ]]; then
    mv "$dest" "$dest.bak-$(date +%Y%m%d-%H%M%S)"
    say "moved the old $dest aside"
  fi
  say "cloning https://github.com/$repo ($branch)"
  git clone --depth 1 --branch "$branch" --quiet "https://github.com/$repo.git" "$dest"
fi

[[ -x "$dest/dots" ]] || chmod +x "$dest/dots" "$dest/install.sh" 2>/dev/null || true
"$dest/dots" init

if [[ "${DOTS_NO_RUN:-}" == 1 ]]; then
  say "fetched. Next: dots --list-packages | dots --preset=general | dots"
  exit 0
fi

# the installer asks sudo for a password, so it needs a terminal even when this script came through a pipe
if [[ -t 0 ]]; then
  exec "$dest/dots" "$@"
elif [[ -r /dev/tty ]] && : </dev/tty 2>/dev/null; then
  exec "$dest/dots" "$@" </dev/tty
else
  say "no terminal here. Run it yourself: $dest/dots $*"
  exit 0
fi
