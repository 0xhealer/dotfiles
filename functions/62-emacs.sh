#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Doom Emacs: clone doomemacs/doomemacs to ~/.config/emacs, our config to ~/.config/doom (the only Emacs setup).
log_step "Emacs (Doom)"

if ! has emacs; then
  log_warn "emacs is not installed (it is in packages/<distro>.txt); config is still copied"
fi

# config first (Doom's installer then leaves it alone)
doom_cfg="$HOME/.config/doom"
c="$DOTS_ROOT/configs/doom"
for f in init.el config.el packages.el cp.el themes/ayu-mirage-theme.el themes/kanagawa-theme.el cp/template.cpp cp/template.py cp/template.rs; do
  link_config "$c/$f" "$doom_cfg/$f"
done

has git || { log_warn "git is missing, cannot fetch Doom Emacs"; exit 0; }
if has emacs; then
  ver="$(emacs --version 2>/dev/null | head -n1 | grep -oE '[0-9]+' | head -n1 || true)"
  if [[ -n "$ver" ]] && ((ver < 29)); then
    log_warn "Doom needs Emacs 29 or newer (found $ver); config copied, install skipped"
    exit 0
  fi
fi

doom_dir="$HOME/.config/emacs"
doom_bin="$doom_dir/bin/doom"
fresh=0
if [[ ! -x "$doom_bin" ]]; then
  # an older plain config lives here: keep it in the backup folder
  backup_path "$doom_dir"
  GIT_TERMINAL_PROMPT=0 run git clone --depth 1 --recurse-submodules --shallow-submodules https://github.com/doomemacs/doomemacs "$doom_dir" || { log_warn "could not clone Doom Emacs"; exit 0; }
  fresh=1
fi

# Doom keeps its modules in a git submodule (sources/doom+). A clone without it has no modules: the sync fails and
# Emacs starts with "void-variable doom-modules". Fetch it when it is missing and sync again.
resync=0
if [[ -f "$doom_dir/.gitmodules" && ! -d "$doom_dir/sources/doom+/modules" ]]; then
  GIT_TERMINAL_PROMPT=0 run git -C "$doom_dir" submodule update --init --recursive --depth 1 || log_warn "could not fetch Doom's modules (sources/doom+)"
  resync=1
fi

# sync only when the config changed since the last sync (a sync takes minutes)
stamp_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"
stamp="$stamp_dir/doom.sync"
want="$(cat "$c"/*.el "$c"/themes/*.el "$c"/cp/* 2>/dev/null | sha256sum | cut -d' ' -f1)"
if ((fresh || resync)) || [[ "$(cat "$stamp" 2>/dev/null || true)" != "$want" ]]; then
  export PATH="$doom_dir/bin:$PATH"
  log_info "installing Doom Emacs packages, this takes several minutes (first run builds vterm and downloads about 100 packages)"
  if ((fresh)); then
    # -! accepts Doom's yes/no prompts (env file, nerd-icons font); Emacs's own prompts get an empty line, i.e. their
    # default (the coding system prompt). Our config is already in place.
    if run timeout 3000 "$doom_bin" -! install --no-config < <(yes ''); then ok=1; else ok=0; fi
  else
    if run timeout 3000 "$doom_bin" -! sync < <(yes ''); then ok=1; else ok=0; fi
  fi
  if ((ok)); then
    is_dry || { mkdir -p "$stamp_dir"; printf '%s\n' "$want" >"$stamp"; }
    log_ok "Doom Emacs ready: run emacs (SPC is the leader key, SPC h t is the tutorial); doom doctor checks the setup"
  else
    log_warn "doom install/sync failed or timed out; run 'doom sync' and 'doom doctor' by hand"
  fi
else
  log_info "Doom Emacs config unchanged since the last sync"
fi
