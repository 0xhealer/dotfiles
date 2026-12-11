#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# System packages for this distro (packages/<distro>.txt) and the repositories they need.
log_step "Packages ($DOTS_DISTRO)"

if [[ "$DOTS_FAMILY" == fedora ]]; then
  # ghostty is not in the Fedora repositories; scottames/ghostty is the COPR the ghostty docs point to
  rpm -q ghostty >/dev/null 2>&1 || sudo_run dnf copr enable -y scottames/ghostty || log_warn "could not add the ghostty COPR"
fi

pkg_refresh
install_packages_from_file "$DOTS_PKG_FILE"

# Debian names fd and bat differently
if [[ "$DOTS_FAMILY" == debian ]]; then
  run mkdir -p "$HOME/.local/bin"
  if has fdfind && ! has fd; then run ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"; fi
fi
run mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.local/opt"
log_ok "packages installed"
