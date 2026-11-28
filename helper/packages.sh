#!/usr/bin/env bash
# Package registry for `dots`: every config package that can be installed on its own.
#   dots --list-packages            show them all
#   dots --packages=zsh,nvim        install only those
# A package = its config (copied into $HOME, old file backed up) and, if missing, its program.
# kind "copy"  : generic copy of the paths in item_paths (helper/items.sh)
# kind "tool:X": runs tools/X.sh
# kind "step:X": needs the install step X (functions/NN-X.sh), which also sets up related things

[[ -n "${DOTS_PACKAGES_LOADED:-}" ]] && return 0
DOTS_PACKAGES_LOADED=1
# shellcheck source=items.sh
source "${DOTS_ROOT:?}/helper/items.sh"

# name|group|kind|program (command that proves it is installed, "-" if none)|system package|description
PACKAGES=(
  "fonts|fonts|step:fonts|-|-|every bundled font (Maple Mono NF, Ubuntu Nerd, Symbols)"
  "cjk-fonts|fonts|step:cjk-fonts|-|-|Japanese and Korean fonts (Noto CJK) with per-language glyph rules"
  "maple-mono|fonts|step:fonts|-|-|Maple Mono NF only (same step as fonts)"
  "zsh|shell|step:shell|zsh|zsh|zshrc, functions, login shell"
  "fish|shell|step:shell|fish|fish|fish config and functions (same step as zsh)"
  "tmux|shell|step:shell|tmux|tmux|tmux, which-key menu, sessionizer"
  "starship|shell|step:starship|starship|starship|prompt (Ayu palette)"
  "fastfetch|shell|step:fastfetch|fastfetch|fastfetch|system info with custom logos"
  "scripts|shell|step:shell|-|-|helper commands in ~/.local/bin (theme, font, extract, keybindings)"
  "git|dev|step:git|git|git|gitconfig and global ignore"
  "lazygit|dev|copy|lazygit|lazygit|lazygit config"
  "nvim|editor|step:neovim|nvim|neovim|Neovim IDE config"
  "emacs|editor|step:emacs|emacs|emacs|Emacs config (Ayu Mirage, competitive programming)"
  "vscode|editor|step:vscode|code|-|VS Code settings, keybindings, extensions"
  "kitty|terminal|step:terminal|kitty|kitty|kitty terminal"
  "ghostty|terminal|step:terminal|ghostty|ghostty|ghostty config and shader"
  "foot|terminal|copy|foot|foot|foot terminal"
  "terminator|terminal|step:terminal|terminator|terminator|Terminator theme"
  "yazi|tools|step:yazi|yazi|yazi|file manager with the Ayu flavor"
  "mpv|tools|copy|mpv|mpv|mpv config"
  "herdr|tools|copy|herdr|-|herdr agent multiplexer (config)"
  "herdr-app|tools|copy|herdr|-|herdr themes, layouts and mods"
  "fuzzel|launcher|copy|fuzzel|fuzzel|Wayland launcher (Ayu, Maple Mono)"
  "rofi|launcher|step:wm|rofi|rofi|rofi themes (X11, with i3)"
  "i3|wm|step:wm|i3|i3|i3 with polybar, picom, dunst, rofi"
  "niri|wm|step:wm|niri|niri|niri compositor (with Noctalia)"
  "umbriel|wm|step:wm|umbriel|umbriel-git|Umbriel compositor (Noctalia project), works with Noctalia"
  "noctalia|wm|step:wm|noctalia|noctalia-shell|Noctalia shell, palettes and templates"
  "xdg-portal|wm|copy|-|-|portal config for niri (screen share, file picker)"
  "fcitx5-themes|input|copy|fcitx5|fcitx5|fcitx5 Ori themes"
  "keyd|input|sudo|keyd|keyd|keyd remap (capslock layer), needs sudo"
  "brave|apps|step:apps|brave-browser|-|Brave browser (same step as Teams and Obsidian); brave-debloat is its own step"
  "spotify|apps|step:spotify|spotify|-|Spotify with Spicetify"
  "obsidian|apps|step:apps|obsidian|-|Obsidian (same step as Brave and Teams)"
  "gdrive-obsidian|apps|tool:gdrive-obsidian|rclone|rclone|Google Drive mount (rclone) and the Obsidian vault in it; signs in once in the browser"
  "japanese|input|step:japanese|-|-|Japanese input (fcitx5-mozc)"
  "pentest|security|step:pentest-tools|-|-|pentest toolset"
)

pkg_field() { # name field-index(1..6)
  local e
  for e in "${PACKAGES[@]}"; do
    [[ "${e%%|*}" == "$1" ]] && { printf '%s' "$e" | cut -d'|' -f"$2"; return 0; }
  done
  return 1
}
pkg_exists() { pkg_field "$1" 1 >/dev/null; }
pkg_names() { local e; for e in "${PACKAGES[@]}"; do printf '%s\n' "${e%%|*}"; done; }

list_packages() {
  local e name group kind prog desc last="" state mark sc
  printf '%s%-16s %-9s %-9s %s%s\n' "$C_BOLD" PACKAGE GROUP STATE DESCRIPTION "$C_RESET"
  for e in "${PACKAGES[@]}"; do
    IFS='|' read -r name group kind prog _ desc <<<"$e"
    if item_known "$name"; then
      state="$(item_state "$name")" || true
    else
      state="-"
    fi
    case "$state" in ok) sc="$C_GREEN" ;; differs) sc="$C_YELLOW" ;; missing) sc="$C_RED" ;; *) sc="$C_DIM" ;; esac
    [[ "$group" != "$last" ]] && { printf '\n'; last="$group"; }
    mark=""
    [[ "$kind" == step:* ]] && mark=" ${C_DIM}(step ${kind#step:})${C_RESET}"
    # pad first, colour second, so the columns line up
    printf '%s%-16s%s %s%-9s%s %s%-9s%s %s%s\n' "$C_MAGENTA$C_BOLD" "$name" "$C_RESET" "$C_YELLOW" "$group" "$C_RESET" "$sc" "$state" "$C_RESET" "$desc" "$mark"
  done
  printf '\nInstall some: %sdots --packages=zsh,nvim%s   Presets: %sdots --list-presets%s\n' "$C_CYAN" "$C_RESET" "$C_CYAN" "$C_RESET"
}

# system package for a program, installed only when the program is missing
pkg_ensure_program() {
  local prog="$1" sys="$2"
  [[ "$prog" == "-" || "$sys" == "-" ]] && return 0
  has "$prog" && return 0
  if pkg_available "$sys"; then
    pkg_install "$sys" || log_warn "could not install $sys"
  else
    log_warn "$prog is not installed and '$sys' is not in this distro's repositories"
  fi
}

# copy-kind deploy: every src|dst pair from item_paths
pkg_copy() {
  local line src dst
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    src="$DOTS_ROOT/${line%%|*}"
    dst="${line#*|}"
    link_config "$src" "$dst"
  done < <(item_paths "$1")
}

pkg_keyd() {
  log_step "keyd"
  local src="$DOTS_ROOT/configs/keyd"
  sudo_run mkdir -p /etc/keyd
  sudo_run install -m 644 "$src/default.conf" /etc/keyd/default.conf
  sudo_run install -m 755 "$src/touchpad_toggle.sh" /usr/local/bin/touchpad-toggle
  # the script runs as root and needs to know which user to notify
  sudo_run sh -c "printf '%s\n' '$USER' > /etc/keyd/dotfiles-user"
  if has systemctl; then
    sudo_run systemctl enable --now keyd || log_warn "could not enable keyd"
    sudo_run keyd reload || true
  fi
}

# install one package; step-backed packages run their step once per run
pkg_install_one() {
  local name="$1" kind prog sys
  pkg_exists "$name" || die "unknown package '$name' (see dots --list-packages)"
  kind="$(pkg_field "$name" 3)"
  prog="$(pkg_field "$name" 4)"
  sys="$(pkg_field "$name" 5)"
  log_step "Package: ${C_MAGENTA}${name}${C_BOLD}${C_BLUE}"
  case "$kind" in
    copy)
      pkg_ensure_program "$prog" "$sys"
      pkg_copy "$name"
      ;;
    tool:*)
      pkg_ensure_program "$prog" "$sys"
      bash "$DOTS_ROOT/tools/${kind#tool:}.sh"
      ;;
    sudo)
      pkg_ensure_program "$prog" "$sys"
      pkg_keyd
      ;;
    step:*)
      local step="${kind#step:}"
      pkg_ensure_program "$prog" "$sys"
      if [[ -n "${DOTS_STEPS_FILE:-}" ]] && grep -qx "$step" "$DOTS_STEPS_FILE" 2>/dev/null; then
        log_info "step $step already ran in this run"
      else
        [[ -n "${DOTS_STEPS_FILE:-}" ]] && printf '%s\n' "$step" >>"$DOTS_STEPS_FILE"
        local f
        f="$(compgen -G "$DOTS_ROOT/functions/[0-9][0-9]-$step.sh" | head -n1)"
        [[ -n "$f" ]] || die "missing step $step"
        # single-WM selection reaches the wm step through DOTS_WMS
        case "$name" in
          i3 | rofi) DOTS_WMS=i3 bash "$f" ;;
          niri) DOTS_WMS=niri bash "$f" ;;
          noctalia) DOTS_WMS=noctalia bash "$f" ;;
          umbriel) DOTS_WMS=umbriel bash "$f" ;;
          *) bash "$f" ;;
        esac
      fi
      ;;
  esac
}
