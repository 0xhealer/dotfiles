#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Wallpapers"

# the wallpapers live in their own repo so this one stays small; override with DOTS_WALLPAPERS_REPO
wp_repo="${DOTS_WALLPAPERS_REPO:-https://github.com/0xhealer/wallpapers.git}"
dest="$HOME/Pictures/Wallpapers"

has git || die "git is needed to fetch the wallpapers"
if [[ -d "$dest/.git" ]]; then
  run git -C "$dest" pull --ff-only --quiet || log_warn "could not update the wallpapers"
elif [[ -d "$dest" ]] && [[ -n "$(ls -A "$dest" 2>/dev/null)" ]]; then
  log_info "$dest already has files, leaving them alone (to use the repo, move them away and re-run)"
else
  run mkdir -p "$(dirname "$dest")"
  run git clone --depth 1 --quiet "$wp_repo" "$dest" || log_warn "could not clone $wp_repo"
fi
count="$(find "$dest" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | wc -l || true)"
log_ok "$count wallpapers available in $dest"
