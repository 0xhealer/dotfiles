#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Neovim 0.13+ with the config in configs/nvim, its language servers and its plugins
log_step "Neovim"

export PATH="$HOME/.local/bin:$PATH"
run mkdir -p "$HOME/.local/bin" "$HOME/.local/opt" "$HOME/.config"
case "$(uname -m)" in
  x86_64) arch=x86_64 lua_arch=linux-x64 ;;
  aarch64 | arm64) arch=arm64 lua_arch=linux-arm64 ;;
  *) arch="" lua_arch="" ;;
esac

# the config needs 0.13 (built-in file browser); older distro builds are replaced by the official release
nvim_version="$( { nvim --version 2>/dev/null || true; } | head -n1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' || true)"
if [[ -z "$nvim_version" ]] || ! version_ge "$nvim_version" 0.13.0; then
  [[ -n "$arch" ]] || die "no Neovim release build for $(uname -m); install Neovim 0.13+ yourself"
  log_info "Neovim ${nvim_version:-missing}, installing the latest release into ~/.local/opt"
  tmp="$(mktemp -d)"
  fetch "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz" "$tmp/nvim.tar.gz"
  run rm -rf "$HOME/.local/opt/nvim-linux-$arch"
  run tar -xzf "$tmp/nvim.tar.gz" -C "$HOME/.local/opt"
  run ln -sf "$HOME/.local/opt/nvim-linux-$arch/bin/nvim" "$HOME/.local/bin/nvim"
  rm -rf "$tmp"
fi

# TypeScript and Python language servers from npm, into ~/.local
if has npm && { ! has typescript-language-server || ! has basedpyright-langserver; }; then
  run npm install -g --prefix "$HOME/.local" typescript typescript-language-server basedpyright ||
    log_warn "could not install the TypeScript and Python language servers"
fi

# lua-language-server from its GitHub release when the repositories lack it
if ! has lua-language-server && [[ -n "$lua_arch" ]]; then
  url="$(github_asset_url LuaLS/lua-language-server "$lua_arch\\.tar\\.gz\$")"
  if [[ -n "$url" ]]; then
    tmp="$(mktemp -d)"
    fetch "$url" "$tmp/luals.tar.gz"
    run rm -rf "$HOME/.local/opt/lua-language-server"
    run mkdir -p "$HOME/.local/opt/lua-language-server"
    run tar -xzf "$tmp/luals.tar.gz" -C "$HOME/.local/opt/lua-language-server"
    if ! is_dry; then
      printf '#!/bin/sh\nexec "%s/.local/opt/lua-language-server/bin/lua-language-server" "$@"\n' "$HOME" >"$HOME/.local/bin/lua-language-server"
      chmod +x "$HOME/.local/bin/lua-language-server"
    fi
    rm -rf "$tmp"
  else
    log_warn "could not find a lua-language-server release"
  fi
fi

link_config "$DOTS_ROOT/configs/nvim" "$HOME/.config/nvim"

# install the plugins now (vim.pack, pinned by nvim-pack-lock.json) instead of on the first start
if is_dry; then
  printf '    [dry-run] nvim --headless +qa (installs the plugins)\n'
else
  nvim --headless +qa >/dev/null 2>&1 || log_warn "plugin install reported an error; open nvim to see it"
fi
log_ok "Neovim $(nvim --version 2>/dev/null | head -n1 | grep -oE '[0-9.]+' || echo '?') ready"
