#!/usr/bin/env bash
# Per-tool contract for the Linux installer: every tool has a status check and an uninstall.
#   dots status              every tool: ok / differs / missing
#   dots uninstall tmux ...  remove only what that tool put in $HOME (a backup is kept first)
# Install stays the existing step: the "step" column says which `dots <step>` installs the tool.
# Deployment is by copy, so "ok" means the copy is identical to the repo, "differs" means you edited it
# (or the repo moved on: re-run the step), "missing" means it is not installed.

[[ -n "${DOTS_ITEMS_LOADED:-}" ]] && return 0
DOTS_ITEMS_LOADED=1

# name:step
ITEMS=(
  fonts:fonts
  maple-mono:fonts
  starship:starship
  zsh:shell
  fish:shell
  tmux:shell
  yazi:yazi
  ghostty:terminal
  nvim:neovim
  emacs:emacs
  kitty:terminal
  terminator:terminal
  git:git
  lazygit:-
  foot:-
  mpv:-
  herdr:-
  herdr-app:-
  fuzzel:-
  xdg-portal:-
  fcitx5-themes:-
  umbriel:wm
)

# paths each tool owns, as "repo-source|destination" pairs
item_paths() {
  case "$1" in
    starship) echo "configs/starship/starship.toml|$HOME/.config/starship.toml" ;;
    zsh) echo "configs/zsh/zshrc|$HOME/.zshrc" ;;
    fish) echo "configs/fish/config.fish|$HOME/.config/fish/config.fish" ;;
    tmux) printf '%s\n' "configs/tmux/tmux.conf|$HOME/.config/tmux/tmux.conf" "configs/tmux/sh|$HOME/.config/tmux/sh" "configs/tmux/which-key|$HOME/.config/tmux/which-key" ;;
    yazi) echo "configs/yazi|$HOME/.config/yazi" ;;
    ghostty) echo "configs/ghostty|$HOME/.config/ghostty" ;;
    nvim) echo "configs/nvim|$HOME/.config/nvim" ;;
    emacs) printf '%s
' "configs/doom/init.el|$HOME/.config/doom/init.el" "configs/doom/config.el|$HOME/.config/doom/config.el" "configs/doom/packages.el|$HOME/.config/doom/packages.el" "configs/doom/cp.el|$HOME/.config/doom/cp.el" "configs/doom/themes/ayu-mirage-theme.el|$HOME/.config/doom/themes/ayu-mirage-theme.el" "configs/doom/themes/kanagawa-theme.el|$HOME/.config/doom/themes/kanagawa-theme.el" "configs/doom/cp/template.cpp|$HOME/.config/doom/cp/template.cpp" "configs/doom/cp/template.py|$HOME/.config/doom/cp/template.py" "configs/doom/cp/template.rs|$HOME/.config/doom/cp/template.rs" ;;
    kitty) echo "configs/kitty|$HOME/.config/kitty" ;;
    terminator) echo "configs/terminator|$HOME/.config/terminator" ;;
    git) echo "configs/git/gitconfig|$HOME/.gitconfig" ;;
    lazygit) echo "configs/lazygit|$HOME/.config/lazygit" ;;
    foot) echo "configs/foot|$HOME/.config/foot" ;;
    mpv) echo "configs/mpv|$HOME/.config/mpv" ;;
    herdr) echo "configs/herdr|$HOME/.config/herdr" ;;
    herdr-app) echo "configs/herdr-app|$HOME/.config/herdr-app" ;;
    fuzzel) echo "configs/fuzzel|$HOME/.config/fuzzel" ;;
    xdg-portal) echo "configs/xdg-desktop-portal/niri-portals.conf|$HOME/.config/xdg-desktop-portal/niri-portals.conf" ;;
    fcitx5-themes) local t="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/themes"; printf '%s\n' "configs/fcitx5-themes/OriDark|$t/OriDark" "configs/fcitx5-themes/OriLight|$t/OriLight" ;;
    umbriel) echo "configs/umbriel|$HOME/.config/umbriel" ;;
  esac
}

# extra paths removed on uninstall that are generated, not copied (never compared)
item_generated() {
  case "$1" in
    # the Doom clone is only removed when it really is Doom (an own config in ~/.config/emacs stays)
    emacs) if [[ -x "$HOME/.config/emacs/bin/doom" ]]; then echo "$HOME/.config/emacs"; fi ;;
    yazi) echo "$HOME/.config/yazi/flavors/dotfiles.yazi" ;;
    tmux) echo "$HOME/.tmux/plugins/tmux-which-key" ;;
  esac
}

# fonts live in one folder; maple-mono is just the Maple files in it
item_fonts_dest() { printf '%s' "${XDG_DATA_HOME:-$HOME/.local/share}/fonts/dotfiles"; }

item_state() {
  local item="$1" line src dst missing=0 differs=0 n=0 dest f
  case "$item" in
    fonts | maple-mono)
      dest="$(item_fonts_dest)"
      while IFS= read -r f; do
        [[ "$item" == maple-mono && "$f" != *"/Maple Mono NF/"* ]] && continue
        n=$((n + 1))
        if [[ ! -f "$dest/$(basename "$f")" ]]; then missing=$((missing + 1)); fi
      done < <(find "$DOTS_ROOT/assets/fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' \) | sort)
      ((n)) || { echo missing; return 1; }
      if ((missing == n)); then echo missing; return 1; fi
      if ((missing > 0)); then echo differs; return 1; fi
      echo ok
      return 0
      ;;
  esac
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    src="$DOTS_ROOT/${line%%|*}"
    dst="${line#*|}"
    if [[ ! -e "$dst" && ! -L "$dst" ]]; then
      missing=$((missing + 1))
    elif [[ -d "$src" ]]; then
      # a folder is "ok" when every file the repo ships is present and identical (generated extras are ignored)
      while IFS= read -r f; do
        cmp -s "$f" "$dst/${f#"$src"/}" || { differs=$((differs + 1)); break; }
      done < <(find "$src" -type f)
    elif ! cmp -s "$src" "$dst"; then
      differs=$((differs + 1))
    fi
  done < <(item_paths "$item")
  if ((missing > 0)); then echo missing; return 1; fi
  if ((differs > 0)); then echo differs; return 1; fi
  echo ok
}

item_known() {
  local e
  for e in "${ITEMS[@]}"; do [[ "${e%%:*}" == "$1" ]] && return 0; done
  return 1
}

item_step() {
  local e
  for e in "${ITEMS[@]}"; do [[ "${e%%:*}" == "$1" ]] && { printf '%s' "${e#*:}"; return 0; }; done
  return 1
}

items_status() {
  local e name st bad=0
  log_step "Status"
  for e in "${ITEMS[@]}"; do
    name="${e%%:*}"
    st="$(item_state "$name")" || true
    case "$st" in
      ok) log_ok "${C_MAGENTA}$(printf '%-12s' "$name")${C_RESET} ${C_GREEN}ok${C_RESET}" ;;
      differs) log_warn "${C_MAGENTA}$(printf '%-12s' "$name")${C_RESET} ${C_YELLOW}differs${C_RESET} from the repo   (re-run: ${C_CYAN}dots --packages=$name${C_RESET})"; bad=1 ;;
      *) log_info "${C_MAGENTA}$(printf '%-12s' "$name")${C_RESET} ${C_RED}missing${C_RESET}              (install: ${C_CYAN}dots --packages=$name${C_RESET})"; bad=1 ;;
    esac
  done
  return $bad
}

item_uninstall() {
  local item="$1" line dst f dest
  item_known "$item" || die "unknown tool '$item' (see dots status)"
  log_step "Uninstall $item"
  case "$item" in
    fonts | maple-mono)
      dest="$(item_fonts_dest)"
      while IFS= read -r f; do
        [[ "$item" == maple-mono && "$f" != *"/Maple Mono NF/"* ]] && continue
        [[ -f "$dest/$(basename "$f")" ]] && backup_path "$dest/$(basename "$f")"
      done < <(find "$DOTS_ROOT/assets/fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' \) | sort)
      has fc-cache && run fc-cache -f "$dest" || true
      ;;
    *)
      while IFS= read -r line; do
        [[ -n "$line" ]] || continue
        dst="${line#*|}"
        backup_path "$dst"
      done < <(item_paths "$item")
      while IFS= read -r dst; do
        [[ -n "$dst" && -e "$dst" ]] && run rm -rf "$dst"
      done < <(item_generated "$item")
      ;;
  esac
  log_ok "$item removed (backup: $DOTS_BACKUP_DIR)"
}
