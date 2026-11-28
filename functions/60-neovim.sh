#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Neovim"

NVIM_MIN=0.12

nvim_ok() {
  has nvim || return 1
  local v
  v="$(program_version nvim)"
  [[ -n "$v" ]] && version_ge "$v" "$NVIM_MIN"
}

install_nvim_tarball() {
  local asset tmp dest="$HOME/.local/opt/nvim"
  case "$(uname -m)" in
    x86_64) asset=nvim-linux-x86_64.tar.gz ;;
    aarch64 | arm64) asset=nvim-linux-arm64.tar.gz ;;
    *) die "unsupported architecture for Neovim: $(uname -m)" ;;
  esac
  tmp="$(mktemp --suffix=.tar.gz)"
  fetch "https://github.com/neovim/neovim/releases/latest/download/$asset" "$tmp"
  run rm -rf "$dest"
  run mkdir -p "$dest" "$HOME/.local/bin"
  run tar -xzf "$tmp" -C "$dest" --strip-components=1
  rm -f "$tmp"
  run ln -sf "$dest/bin/nvim" "$HOME/.local/bin/nvim"
  log_ok "Neovim installed to $dest"
}

if nvim_ok; then
  log_info "Neovim $(program_version nvim) satisfies >= $NVIM_MIN"
else
  log_info "Neovim >= $NVIM_MIN required (vim.pack), installing upstream release"
  install_nvim_tarball
fi

# tree-sitter CLI (compiles the parsers). The npm package downloads its binary in a postinstall step and silently ends up
# without it when that fails (spawn .../tree-sitter ENOENT), so check that it actually runs; prefer the distro package,
# then cargo, then npm.
ts_ok() { has tree-sitter && tree-sitter --version >/dev/null 2>&1; }
if ! ts_ok; then
  if [[ -d "$HOME/.local/lib/node_modules/tree-sitter-cli" ]]; then
    log_warn "removing the broken npm tree-sitter-cli (no working binary)"
    run rm -rf "$HOME/.local/lib/node_modules/tree-sitter-cli" "$HOME/.local/bin/tree-sitter"
    hash -r
  fi
  pkg_available tree-sitter-cli && pkg_install tree-sitter-cli
  hash -r
  if ! ts_ok && has cargo; then run cargo install --locked tree-sitter-cli; hash -r; fi
  if ! ts_ok && has npm; then run npm install -g --prefix "$HOME/.local" tree-sitter-cli; hash -r; fi
  if is_dry || ts_ok; then log_ok "tree-sitter CLI ready"; else log_warn "tree-sitter CLI not working; parsers will not build (install tree-sitter-cli with your package manager or cargo)"; fi
fi

# vim is replaced by nvim (the vim/vi aliases point at it); vim-tiny / vim-minimal stay, the system needs a vi
for p in vim vim-enhanced vim-gtk3 gvim; do
  pkg_installed "$p" || continue
  case "$DOTS_FAMILY" in
    arch)
      # something else needs it (cachyos-zsh-config pulls vim): keep the package, the vim alias already points at nvim
      req="$(pacman -Qi "$p" 2>/dev/null | sed -n 's/^Required By *: *//p')"
      if [[ -n "$req" && "$req" != None ]]; then
        log_info "keeping $p, required by: $req (the vim alias runs nvim)"
      else
        sudo_run pacman -Rns --noconfirm "$p" || log_warn "could not remove $p"
      fi
      ;;
    fedora) sudo_run dnf remove -y "$p" || log_warn "could not remove $p" ;;
    debian) sudo_run apt-get remove -y "$p" || log_warn "could not remove $p" ;;
  esac
done

link_config "$DOTS_ROOT/configs/nvim" "$HOME/.config/nvim"
link_config "$DOTS_ROOT/configs/clang/.clang-format" "$HOME/.clang-format"

# install plugins, treesitter parsers and language servers now, so nvim is ready on the first launch
for app in nvim; do
  if is_dry; then
    printf '    [dry-run] NVIM_APPNAME=%s nvim --headless "+runtime lua/bootstrap.lua"\n' "$app"
  elif has nvim || [[ -x "$HOME/.local/bin/nvim" ]]; then
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
    mkdir -p "$HOME/.cache"
    log_info "preparing Neovim profile $app (plugins, treesitter parsers, language servers), this takes a few minutes"
    if NVIM_APPNAME="$app" timeout 1200 nvim --headless "+runtime lua/bootstrap.lua" </dev/null >"$HOME/.cache/dotfiles-$app-bootstrap.log" 2>&1; then
      log_ok "Neovim profile $app is ready"
    else
      log_warn "Neovim setup for $app did not finish (log: ~/.cache/dotfiles-$app-bootstrap.log); the rest installs on first launch, or run :TSRepair and :MasonToolsInstall"
    fi
  else
    log_warn "nvim not found, skipping the Neovim bootstrap"
    break
  fi
done
