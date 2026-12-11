#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Shell: fish (login shell), starship prompt, tmux and git
log_step "Shell (fish, starship, tmux, git)"

c="$DOTS_ROOT/configs"
link_config "$c/fish/config.fish" "$HOME/.config/fish/config.fish"
link_config "$c/starship/starship.toml" "$HOME/.config/starship.toml"
link_config "$c/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
link_config "$c/git/gitconfig" "$HOME/.gitconfig"

# starship is missing from some repositories: use the official installer into ~/.local/bin
if ! has starship; then
  if is_dry; then
    printf '    [dry-run] install starship into ~/.local/bin\n'
  else
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin" >/dev/null || log_warn "could not install starship"
  fi
fi

# fish as the login shell
fish_bin="$(command -v fish || true)"
if [[ -z "$fish_bin" ]]; then
  log_warn "fish is not installed, login shell unchanged"
elif [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$fish_bin" ]]; then
  grep -qxF "$fish_bin" /etc/shells || { is_dry || printf '%s\n' "$fish_bin" | sudo tee -a /etc/shells >/dev/null; }
  sudo_run chsh -s "$fish_bin" "$USER" || log_warn "could not change the login shell"
  log_ok "fish is the login shell (log out and back in)"
fi
