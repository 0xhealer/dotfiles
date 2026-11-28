#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Emacs (optional, secondary editor)"

if ! has emacs; then
  log_warn "emacs is not installed (it is in packages/<distro>.txt); config is still copied"
fi
link_config "$DOTS_ROOT/configs/emacs/init.el" "$HOME/.config/emacs/init.el"
link_config "$DOTS_ROOT/configs/emacs/ayu-mirage-theme.el" "$HOME/.config/emacs/ayu-mirage-theme.el"
link_config "$DOTS_ROOT/configs/emacs/cp.el" "$HOME/.config/emacs/cp.el"
for t in cpp py rs; do link_config "$DOTS_ROOT/configs/emacs/cp/template.$t" "$HOME/.config/emacs/cp/template.$t"; done
log_info "first launch installs the packages from MELPA; try it safely with: emacs --init-directory ~/.config/emacs"
