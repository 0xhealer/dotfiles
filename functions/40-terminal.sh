#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Terminal: ghostty (Kanagawa Wave theme, Maple Mono)
log_step "Terminal (ghostty)"

has ghostty || log_warn "ghostty is not installed (on Kali it is only in newer repositories)"
link_config "$DOTS_ROOT/configs/ghostty/config" "$HOME/.config/ghostty/config"
