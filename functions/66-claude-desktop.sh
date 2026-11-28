#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# There is no official Linux build: these are community repackagings of the official Windows/macOS app.
log_step "Claude Desktop (unofficial Linux build)"

if has claude-desktop || has claude-desktop-unofficial; then
  log_ok "Claude Desktop already installed"
  exit 0
fi

case "$DOTS_FAMILY" in
  arch)
    aur_install claude-desktop-bin
    ;;
  fedora)
    if is_dry; then
      printf '    [dry-run] add the claude-desktop-unofficial dnf repo and install claude-desktop-unofficial\n'
    else
      sudo curl -fsSL https://pkg.claude-desktop-debian.dev/rpm/claude-desktop-unofficial.repo -o /etc/yum.repos.d/claude-desktop-unofficial.repo &&
        sudo_run dnf install -y claude-desktop-unofficial || log_warn "could not install Claude Desktop (releases: github.com/aaddrick/claude-desktop-debian)"
    fi
    ;;
  debian)
    if is_dry; then
      printf '    [dry-run] add the claude-desktop-unofficial apt repo and install claude-desktop-unofficial\n'
    else
      tmp="$(mktemp)"
      if curl -fsSL https://pkg.claude-desktop-debian.dev/KEY.gpg -o "$tmp"; then
        sudo gpg --dearmor --yes -o /usr/share/keyrings/claude-desktop-unofficial.gpg "$tmp"
        write_root_file /etc/apt/sources.list.d/claude-desktop-unofficial.list \
          "deb [signed-by=/usr/share/keyrings/claude-desktop-unofficial.gpg arch=amd64,arm64] https://pkg.claude-desktop-debian.dev stable main"
        pkg_refresh
        pkg_install claude-desktop-unofficial || log_warn "could not install Claude Desktop"
      else
        log_warn "could not fetch the Claude Desktop apt key"
      fi
      rm -f "$tmp"
    fi
    ;;
esac
log_info "Claude Desktop stores its login in the keyring: run the keyring step (gnome-keyring + libsecret) once"
