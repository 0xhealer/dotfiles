#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Desktop ($DOTS_WMS)"

# kitty and ghostty include these last (terminal-opacity writes them), so they must exist
init_terminal_opacity() {
  run mkdir -p "$HOME/.config/theme" "$HOME/.cache/dotfiles"
  local f
  for f in terminal-opacity.conf terminal-opacity.ghostty; do
    [[ -e "$HOME/.config/theme/$f" ]] || { is_dry || : >"$HOME/.config/theme/$f"; }
  done
  # older installs appended an opacity block to the terminal configs; terminal-opacity replaces it
  is_dry && return 0
  local conf
  for conf in "$HOME/.config/kitty/kitty.conf" "$HOME/.config/ghostty/config"; do
    [[ -f "$conf" ]] && sed -i '/^# dotfiles-niri-opacity/,$d' "$conf"
  done
  return 0
}

setup_default_apps() {
  local prefix=""
  if [[ -f /etc/xdg/menus/arch-applications.menu ]]; then
    prefix=arch-
  elif [[ -f /etc/xdg/menus/plasma-applications.menu ]]; then
    prefix=plasma-
  fi
  run mkdir -p "$HOME/.config/environment.d"
  if ! is_dry; then
    {
      printf 'TERMINAL=kitty\n'
      [[ -n "$prefix" ]] && printf 'XDG_MENU_PREFIX=%s\n' "$prefix"
    } >"$HOME/.config/environment.d/91-dotfiles-defaults.conf"
    printf 'kitty.desktop\n' >"$HOME/.config/xdg-terminals.list"
  fi
  # KDE apps need a menu file to know the installed apps (Open With, default apps)
  if [[ -n "$prefix" ]] && has kbuildsycoca6; then
    run env XDG_MENU_PREFIX="$prefix" kbuildsycoca6 --noincremental
  fi
  if has xdg-mime; then
    if has luciole && { wm_has niri || wm_has umbriel; }; then
      run xdg-mime default dev.noctalia.luciole.desktop inode/directory
    else
      run xdg-mime default thunar.desktop inode/directory
    fi
    run xdg-mime default kitty.desktop x-scheme-handler/terminal
    # Brave is the default browser (desktop file differs per package: brave-browser / brave-browser-beta / com.brave.Browser)
    if has xdg-settings; then
      for d in brave-browser.desktop brave-browser-stable.desktop com.brave.Browser.desktop brave-bin.desktop; do
        if [[ -f "/usr/share/applications/$d" || -f "$HOME/.local/share/applications/$d" || -f "/var/lib/flatpak/exports/share/applications/$d" ]]; then
          run xdg-settings set default-web-browser "$d" || true
          break
        fi
      done
    fi
    # archives open in File Roller (double-click in Thunar extracts or browses)
    run xdg-mime default org.gnome.FileRoller.desktop application/zip application/x-7z-compressed \
      application/vnd.rar application/x-rar application/x-tar application/gzip application/x-bzip2 \
      application/x-xz application/zstd application/x-zstd-compressed-tar application/x-compressed-tar \
      application/x-bzip-compressed-tar application/x-xz-compressed-tar application/x-lz4
  fi
  if has kwriteconfig6; then
    run kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
    run kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
  fi
  log_info "defaults: Thunar for folders, File Roller for archives, kitty for terminals, Brave for the web"
}

render_niri_config() {
  local src="$DOTS_ROOT/configs/niri/config.kdl"
  local out="$1" inc
  # Noctalia renders niri's colours into noctalia.kdl; niri 25.11+ can include it.
  # transparency.kdl holds the window opacity and blur and is rewritten by niri-transparency
  inc='include "noctalia.kdl"'
  sed -e '/^\/\/ @BLUR@/{s|.*|include "transparency.kdl"|}' -e "s|^// @NOCTALIA@|$inc|" "$src" >"$out"
}

niri_valid() {
  has niri || return 0
  local d out rc=0
  d="$(mktemp -d)"
  cp "$1" "$d/config.kdl"
  : >"$d/noctalia.kdl"
  if [[ -f "$HOME/.config/niri/transparency.kdl" ]]; then
    cp "$HOME/.config/niri/transparency.kdl" "$d/transparency.kdl"
  elif [[ -f "$DOTS_ROOT/configs/niri/transparency-off.kdl" ]]; then
    cp "$DOTS_ROOT/configs/niri/transparency-off.kdl" "$d/transparency.kdl"
  else
    : >"$d/transparency.kdl"
  fi
  out="$(niri validate -c "$d/config.kdl" 2>&1)" || rc=$?
  ((rc)) && NIRI_VALIDATE_ERR="$(printf '%s' "$out" | sed 's/\x1b\[[0-9;]*m//g' | head -n 6)"
  rm -rf "$d"
  return "$rc"
}

# Noctalia (bar, launcher, notifications, lock) is shared by niri and Umbriel; deploy it once
NOCTALIA_DONE=0
setup_noctalia() {
  ((NOCTALIA_DONE)) && return 0
  NOCTALIA_DONE=1
  local c="$DOTS_ROOT/configs" s mode
  run mkdir -p "$HOME/.config/noctalia/templates"
  link_config "$c/noctalia/templates/spicetify-text.ini" "$HOME/.config/noctalia/templates/spicetify-text.ini"
  link_config "$c/noctalia/dotfiles.toml" "$HOME/.config/noctalia/dotfiles.toml"
  # plugins that are not in the official or community sources yet are placed by hand
  run mkdir -p "$HOME/.local/share/noctalia/plugins"
  link_config "$c/noctalia/plugins/wallpaper-carousel" "$HOME/.local/share/noctalia/plugins/wallpaper-carousel"
  # Ayu Mirage, Kanagawa Wave and Just Black palettes, selectable with noctalia-palette (default: the wallpaper)
  run mkdir -p "$HOME/.config/noctalia/palettes"
  link_config "$c/noctalia/palettes/AyuMirage.json" "$HOME/.config/noctalia/palettes/AyuMirage.json"
  link_config "$c/noctalia/palettes/JustBlack.json" "$HOME/.config/noctalia/palettes/JustBlack.json"
  link_config "$c/noctalia/palettes/Kanagawa.json" "$HOME/.config/noctalia/palettes/Kanagawa.json"
  ensure_executable "$c/scripts/noctalia-palette"
  link_config "$c/scripts/noctalia-palette" "$HOME/.local/bin/noctalia-palette"
  for s in theme theme-extras; do
    ensure_executable "$c/scripts/$s"
    link_config "$c/scripts/$s" "$HOME/.local/bin/$s"
  done
  ensure_executable "$c/scripts/teams-mic"
  link_config "$c/scripts/teams-mic" "$HOME/.local/bin/teams-mic"
  # the copy above reset the theme to the wallpaper; re-apply the palette you chose last time
  if ! is_dry; then
    mode=wallpaper
    [[ -f "$HOME/.config/noctalia/.palette-mode" ]] && mode="$(cat "$HOME/.config/noctalia/.palette-mode")"
    if [[ "$mode" == ayu-mirage || "$mode" == kanagawa || "$mode" == just-black ]]; then
      "$HOME/.local/bin/noctalia-palette" "$mode" >/dev/null 2>&1 || log_warn "could not apply the $mode palette"
      log_info "palette: $mode (switch: noctalia-palette ayu-mirage | kanagawa | just-black | wallpaper)"
    fi
  fi
  if has noctalia && ! noctalia config validate >/dev/null 2>&1; then
    log_warn "noctalia rejected configs/noctalia/dotfiles.toml, removing the copy"
    run rm -f "$HOME/.config/noctalia/dotfiles.toml"
  fi
  # Umbriel gets its colours from a Noctalia template
  if wm_has umbriel && ! is_dry && [[ -f "$HOME/.config/noctalia/dotfiles.toml" ]] && ! grep -q '"umbriel"' "$HOME/.config/noctalia/dotfiles.toml"; then
    sed -i 's/builtin_ids = \[ /builtin_ids = [ "umbriel", /' "$HOME/.config/noctalia/dotfiles.toml"
  fi
}

setup_niri() {
  local c="$DOTS_ROOT/configs" ver tmp blur=0

  has niri || log_warn "niri is not installed"
  ver="$(program_version niri || true)"
  if [[ "${DOTS_VIRT:-$(systemd-detect-virt 2>/dev/null || true)}" == vmware ]]; then
    log_info "VMware: niri needs VM > Settings > Display > Accelerate 3D graphics, without it niri has no outputs and the screen stays frozen"
  fi
  if [[ -n "$ver" ]] && version_ge "$ver" 26.04; then
    blur=1
  else
    log_warn "niri ${ver:-unknown} has no background blur (needs 26.04+), installing config without it"
  fi

  tmp="$(mktemp)"
  if ((blur)); then
    render_niri_config "$tmp"
    # check niri accepts the blur rule before enabling it
    local probe
    probe="$(mktemp)"
    cat "$c/niri/blur.kdl" >"$probe"
    niri_valid "$probe" || { log_warn "niri rejected the blur rule, installing without blur"; blur=0; }
    rm -f "$probe"
  fi
  render_niri_config "$tmp"
  if ! niri_valid "$tmp"; then
    log_warn "niri validate failed for the rendered config; installing it anyway"
    printf '%s\n' "${NIRI_VALIDATE_ERR:-}" | sed 's/^/    /'

  fi
  copy_config "$tmp" "$HOME/.config/niri/config.kdl"
  rm -f "$tmp"
  # niri refuses a config whose include is missing, so create the file before Noctalia first writes it
  [[ -f "$HOME/.config/niri/noctalia.kdl" ]] || { is_dry || : >"$HOME/.config/niri/noctalia.kdl"; }
  run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/.local/bin"
  if ! is_dry; then
    if ((blur)); then : >"$HOME/.config/niri/.blur-supported"; else rm -f "$HOME/.config/niri/.blur-supported"; fi
  fi
  run mkdir -p "$HOME/.config/niri/transparency.d"
  run cp -f "$c/niri/transparency-on.kdl" "$c/niri/transparency-off.kdl" "$c/niri/blur.kdl" "$HOME/.config/niri/transparency.d/"
  ensure_executable "$c/scripts/niri-transparency"
  link_config "$c/scripts/niri-transparency" "$HOME/.local/bin/niri-transparency"
  init_terminal_opacity
  ensure_executable "$c/scripts/terminal-opacity"
  link_config "$c/scripts/terminal-opacity" "$HOME/.local/bin/terminal-opacity"
  run bash "$c/scripts/niri-transparency" apply
  ensure_executable "$c/scripts/qylock-theme" "$c/scripts/qylock-picker"
  link_config "$c/scripts/qylock-theme" "$HOME/.local/bin/qylock-theme"
  link_config "$c/scripts/qylock-picker" "$HOME/.local/bin/qylock-picker"

  setup_noctalia
}

# Umbriel (Noctalia project compositor); Noctalia is its shell, started by autostart in user/general.toml.
setup_umbriel() {
  local c="$DOTS_ROOT/configs" id="" machine
  has umbriel || log_warn "umbriel is not installed (Arch: AUR umbriel-git, Fedora: Terra umbriel-nightly)"
  ensure_executable "$c"/scripts/*
  [[ -f "$HOME/.config/dotfiles/machine" ]] && id="$(cat "$HOME/.config/dotfiles/machine")"
  machine="$c/umbriel/machines/${id:-default}.toml"
  [[ -f "$machine" ]] || { log_warn "no machines/${id}.toml, using default"; machine="$c/umbriel/machines/default.toml"; }
  link_config "$c/umbriel" "$HOME/.config/umbriel"
  copy_config "$machine" "$HOME/.config/umbriel/machines/active.toml"
  [[ -f "$HOME/.config/umbriel/noctalia.toml" ]] || { is_dry || cp "$c/umbriel/noctalia.default.toml" "$HOME/.config/umbriel/noctalia.toml"; }
  setup_noctalia
  # In a VM the virtual GPU often cannot allocate buffers with modifiers (gbm_bo_create failed, black screen)
  if systemd-detect-virt -q 2>/dev/null; then
    log_info "virtual machine: adding the wlroots workarounds to ~/.config/umbriel/vm.toml"
    is_dry || printf '[environment]\nWLR_DRM_NO_MODIFIERS = "1"\nWLR_RENDERER_ALLOW_SOFTWARE = "1"\n' >"$HOME/.config/umbriel/vm.toml"
  else
    is_dry || rm -f "$HOME/.config/umbriel/vm.toml"
  fi
  if has umbriel; then
    umbriel config validate >/dev/null 2>&1 || log_warn "umbriel rejected the config: run 'umbriel config validate'"
  fi
  [[ -f /usr/share/wayland-sessions/umbriel.desktop ]] || log_info "no Umbriel session entry found; from a TTY run: start-umbriel"
  log_info "pick the Umbriel session on the login screen; Super+Return kitty, Super alone the launcher (noctalia), Super+Shift+C the cheatsheet"
}

# i3 on X11: polybar, rofi, dmenu, picom, dunst, themed by matugen / theme-render (Ayu Mirage by default),
# font from `font` (Maple Mono NF by default).
setup_i3() {
  local c="$DOTS_ROOT/configs" script
  has i3 || log_warn "i3 is not installed"
  ensure_executable "$c/polybar/launch.sh" "$c/dmenu/dmenu-themed" "$c"/scripts/*

  link_config "$c/i3" "$HOME/.config/i3"
  link_config "$c/polybar" "$HOME/.config/polybar"
  link_config "$c/rofi" "$HOME/.config/rofi"
  link_config "$c/picom" "$HOME/.config/picom"
  run mkdir -p "$HOME/.config/dunst/dunstrc.d"
  link_config "$c/dunst/dunstrc" "$HOME/.config/dunst/dunstrc"
  run mkdir -p "$HOME/.local/bin"
  link_config "$c/dmenu/dmenu-themed" "$HOME/.local/bin/dmenu-themed"
  for script in "$c"/scripts/*; do
    [[ -f "$script" ]] || continue
    link_config "$script" "$HOME/.local/bin/$(basename "$script")"
  done
  init_terminal_opacity
  run mkdir -p "$HOME/Pictures/Screenshots"
  [[ -f /usr/share/xsessions/i3.desktop ]] || log_warn "no i3 session file found, is i3 installed?"
  log_info "pick the i3 session on the login screen (gear icon); theme: Ayu Mirage, font: Maple Mono NF"
}

for wm in $DOTS_WMS; do
  case "$wm" in
    i3) setup_i3 ;;
    niri) setup_niri ;;
    umbriel) setup_umbriel ;;
    noctalia) setup_noctalia ;;
    *) die "unknown desktop: $wm" ;;
  esac
done
is_dry || "$DOTS_ROOT/configs/scripts/font" apply || log_warn "could not apply the saved font"
exit 0
