#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Japanese and Korean fonts (Noto CJK)"

# one family covers Japanese, Korean and Chinese; the package name differs per distro
if ! fc-list 2>/dev/null | grep -qi "Noto Sans CJK"; then
  case "$DOTS_FAMILY" in
    arch) cjk_pkgs=(noto-fonts-cjk) ;;
    fedora) cjk_pkgs=(google-noto-sans-cjk-fonts google-noto-serif-cjk-fonts) ;;
    *) cjk_pkgs=(fonts-noto-cjk) ;;
  esac
  pkg_install "${cjk_pkgs[@]}" || log_warn "could not install ${cjk_pkgs[*]}"
fi

conf_dir="$HOME/.config/fontconfig/conf.d"
run mkdir -p "$conf_dir"
# replaces the older Japanese-only rule, which forced Japanese shapes for every language
rm -f "$conf_dir/64-dotfiles-ja.conf"
if is_dry; then
  printf '    [dry-run] write %s/64-dotfiles-cjk.conf\n' "$conf_dir"
else
  cat >"$conf_dir/64-dotfiles-cjk.conf" <<'FC'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <!-- Han characters take the shapes of the text's language: Japanese, Korean or Chinese -->
  <match>
    <test name="lang" compare="contains"><string>ja</string></test>
    <test name="family"><string>sans-serif</string></test>
    <edit name="family" mode="prepend" binding="strong"><string>Noto Sans CJK JP</string></edit>
  </match>
  <match>
    <test name="lang" compare="contains"><string>ko</string></test>
    <test name="family"><string>sans-serif</string></test>
    <edit name="family" mode="prepend" binding="strong"><string>Noto Sans CJK KR</string></edit>
  </match>
  <match>
    <test name="lang" compare="contains"><string>zh-cn</string></test>
    <test name="family"><string>sans-serif</string></test>
    <edit name="family" mode="prepend" binding="strong"><string>Noto Sans CJK SC</string></edit>
  </match>
  <!-- no language known: Japanese shapes first, Korean and Chinese as fallbacks -->
  <alias>
    <family>sans-serif</family>
    <accept><family>Noto Sans CJK JP</family><family>Noto Sans CJK KR</family><family>Noto Sans CJK SC</family></accept>
  </alias>
  <alias>
    <family>serif</family>
    <accept><family>Noto Serif CJK JP</family><family>Noto Serif CJK KR</family><family>Noto Serif CJK SC</family></accept>
  </alias>
  <alias>
    <family>monospace</family>
    <accept><family>Noto Sans Mono CJK JP</family><family>Noto Sans Mono CJK KR</family><family>Noto Sans Mono CJK SC</family></accept>
  </alias>
</fontconfig>
FC
fi
has fc-cache && run fc-cache -f

log_ok "Japanese and Korean fonts ready (check: fc-match -s 'sans:lang=ko' | head -2)"
