#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Desktop: niri with the Noctalia shell and the fuzzel launcher. CachyOS and Fedora only; Kali keeps its own desktop.
case "$DOTS_FAMILY" in
  arch | fedora) ;;
  *) log_info "the niri desktop is only set up on CachyOS and Fedora, skipping"; exit 0 ;;
esac
log_step "Desktop (niri, Noctalia, fuzzel)"

if [[ "$DOTS_FAMILY" == fedora ]] && ! dnf repolist 2>/dev/null | grep -qi terra; then
  log_info "adding the Terra repository (noctalia, quickshell)"
  # shellcheck disable=SC2016 # $releasever is expanded by dnf, not the shell
  sudo_run dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release ||
    log_warn "could not add the Terra repository"
fi
install_packages_from_file "$DOTS_ROOT/packages/$DOTS_DISTRO-desktop.txt"

c="$DOTS_ROOT/configs"
link_config "$c/niri/config.kdl" "$HOME/.config/niri/config.kdl"
# config.kdl includes the colours Noctalia writes; niri refuses a missing include, so start with an empty one
[[ -f "$HOME/.config/niri/noctalia.kdl" ]] || { is_dry || : >"$HOME/.config/niri/noctalia.kdl"; }
link_config "$c/noctalia/dotfiles.toml" "$HOME/.config/noctalia/dotfiles.toml"
link_config "$c/noctalia/palettes/Kanagawa.json" "$HOME/.config/noctalia/palettes/Kanagawa.json"
link_config "$c/fuzzel/fuzzel.ini" "$HOME/.config/fuzzel/fuzzel.ini"

if ! is_dry && has niri; then
  niri validate -c "$HOME/.config/niri/config.kdl" >/dev/null 2>&1 || log_warn "niri rejected config.kdl: run niri validate"
fi
if ! is_dry && has noctalia; then
  noctalia config validate >/dev/null 2>&1 || log_warn "noctalia rejected dotfiles.toml: run noctalia config validate"
fi
log_ok "pick the niri session at the login screen; Mod+Return opens ghostty, Mod+Space fuzzel, Mod+D the Noctalia launcher"
