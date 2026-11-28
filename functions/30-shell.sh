#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Shell (zsh, fish, tmux)"

link_config "$DOTS_ROOT/configs/zsh/zshrc" "$HOME/.zshrc"
link_config "$DOTS_ROOT/configs/fish/config.fish" "$HOME/.config/fish/config.fish"
for fn in "$DOTS_ROOT"/configs/fish/functions/*.fish; do
  link_config "$fn" "$HOME/.config/fish/functions/$(basename "$fn")"
done
for fn in "$DOTS_ROOT"/configs/fish/conf.d/*.fish; do
  link_config "$fn" "$HOME/.config/fish/conf.d/$(basename "$fn")"
done
rm -f "$HOME/.config/zsh/functions.zsh"
while IFS= read -r -d '' fn; do
  rel="${fn#"$DOTS_ROOT"/configs/zsh/}"
  link_config "$fn" "$HOME/.config/zsh/$rel"
done < <(find "$DOTS_ROOT/configs/zsh" -name '*.zsh' -print0)
link_config "$DOTS_ROOT/configs/shell/gh.sh" "$HOME/.config/shell/gh.sh"
link_config "$DOTS_ROOT/configs/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
ensure_executable "$DOTS_ROOT"/configs/tmux/sh/*.sh
link_config "$DOTS_ROOT/configs/tmux/sh" "$HOME/.config/tmux/sh"
link_config "$DOTS_ROOT/configs/tmux/which-key" "$HOME/.config/tmux/which-key"
# the which-key menu (prefix, then Space): one plain clone, no plugin manager and no tmux server needed
if has git; then
  wk="$HOME/.tmux/plugins/tmux-which-key"
  if [[ -d "$wk/.git" ]]; then
    run git -C "$wk" pull --ff-only --quiet || log_warn "could not update tmux-which-key"
  else
    run mkdir -p "$HOME/.tmux/plugins"
    run git clone --depth 1 --quiet "https://github.com/alexwforsythe/tmux-which-key.git" "$wk" || log_warn "could not clone tmux-which-key"
  fi
fi
ensure_executable "$DOTS_ROOT/configs/scripts/tmux-sessionizer"
run mkdir -p "$HOME/.local/bin"
link_config "$DOTS_ROOT/configs/scripts/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
# the old IDE launchers (nvim-ide, fvim) are gone: the IDE config is now plain nvim
for old in nvim-ide fvim; do [[ -L "$HOME/.local/bin/$old" ]] && run rm -f "$HOME/.local/bin/$old"; done
# every helper in configs/scripts goes on PATH (theme, font, extract, compress, ...), so a new script never needs its own link line
for f in "$DOTS_ROOT"/configs/scripts/*; do
  [[ -f "$f" ]] || continue
  ensure_executable "$f"
  link_config "$f" "$HOME/.local/bin/$(basename "$f")"
done

if ! has zoxide; then
  log_info "installing zoxide from upstream"
  tmp="$(mktemp)"
  fetch "https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh" "$tmp"
  run bash "$tmp"
  rm -f "$tmp"
fi

login_shell="${DOTS_LOGIN_SHELL:-zsh}"
if has "$login_shell"; then
  shell_path="$(command -v "$login_shell")"
  current="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$current" == "$shell_path" ]]; then
    log_info "login shell already $shell_path"
  else
    if ! grep -qx "$shell_path" /etc/shells 2>/dev/null; then
      sudo_run sh -c "echo '$shell_path' >> /etc/shells"
    fi
    sudo_run usermod -s "$shell_path" "$USER"
    log_ok "login shell set to $shell_path"
  fi
else
  log_warn "$login_shell not installed, login shell unchanged"
fi

# bash (kept usable on every distro): Starship prompt and the session banner, via one guarded line in ~/.bashrc
if ! grep -qF "configs/shell/bash.sh" "$HOME/.bashrc" 2>/dev/null; then
  is_dry || printf '\n# dotfiles: prompt and banner\n[ -f "%s/configs/shell/bash.sh" ] && . "%s/configs/shell/bash.sh"\n' "$DOTS_ROOT" "$DOTS_ROOT" >>"$HOME/.bashrc"
fi
