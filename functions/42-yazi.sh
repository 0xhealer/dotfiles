#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Yazi (file manager)"

case "$DOTS_FAMILY" in
  arch) pkg_install yazi poppler resvg ;;
  debian) pkg_install poppler-utils ;;
  fedora) pkg_install yazi poppler-utils ;;
esac

if ! has yazi; then
  log_info "yazi is not packaged here, installing the upstream release"
  case "$(uname -m)" in
    x86_64) triple="x86_64-unknown-linux-gnu" ;;
    aarch64 | arm64) triple="aarch64-unknown-linux-gnu" ;;
    *) triple="" ;;
  esac
  if [[ -z "$triple" ]]; then
    log_warn "no upstream yazi build for $(uname -m), skipped"
  elif ! is_dry; then
    url="$(github_asset_url sxyazi/yazi "yazi-${triple}\\.zip$")"
    if [[ -z "$url" ]]; then
      log_warn "could not find the yazi release, skipped"
    else
      work="$(mktemp -d)"
      fetch "$url" "$work/yazi.zip"
      (cd "$work" && unzip -q yazi.zip)
      run mkdir -p "$HOME/.local/bin"
      run install -m 755 "$work"/yazi-*/yazi "$work"/yazi-*/ya "$HOME/.local/bin/"
      rm -rf "$work"
    fi
  fi
fi

# a real copy; the flavor is rendered from the template by theme-extras so it follows `theme`.
# the rendered flavor lives inside the folder, so compare what the repo ships instead of letting link_config re-backup every run
# shellcheck source=../helper/items.sh
source "$DOTS_ROOT/helper/items.sh"
if [[ "$(item_state yazi)" == ok ]]; then
  log_info "up to date: $HOME/.config/yazi"
else
  link_config "$DOTS_ROOT/configs/yazi" "$HOME/.config/yazi"
fi
is_dry || "$DOTS_ROOT/configs/scripts/theme-extras" || log_warn "could not apply the current theme to yazi"
log_ok "yazi ready (run it with: yazi; press ? for keys)"
