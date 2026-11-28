#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# Obsidian (and other Electron apps, Claude Desktop included) keep secrets in the Secret Service keyring.
# Needs: gnome-keyring + libsecret + seahorse (packages), the daemon (i3 exec), the keyring
# unlocked at login (PAM) and Electron told to use libsecret (it does not detect i3 as a keyring desktop).
log_step "Keyring (gnome-keyring, libsecret, Electron)"

# 1) unlock the login keyring with the login password through the display manager's PAM stack
add_keyring_pam() {
  local pam="$1" tmp
  [[ -f "$pam" ]] || return 0
  if grep -q pam_gnome_keyring "$pam"; then
    log_ok "$pam already unlocks the keyring"
    return 0
  fi
  if is_dry; then
    printf '    [dry-run] add pam_gnome_keyring.so to %s\n' "$pam"
    return 0
  fi
  tmp="$(mktemp)"
  python3 - "$pam" "$tmp" <<'PY'
import re, sys
src, out = sys.argv[1:3]
lines = open(src).read().rstrip("\n").split("\n")
last_auth = max((i for i, l in enumerate(lines) if re.match(r"-?auth\s", l)), default=None)
last_session = max((i for i, l in enumerate(lines) if re.match(r"-?session\s", l)), default=None)
ins = [(last_auth, "-auth       optional    pam_gnome_keyring.so"),
       (last_session, "-session    optional    pam_gnome_keyring.so auto_start")]
for idx, text in sorted(ins, key=lambda t: -1 if t[0] is None else t[0], reverse=True):
    if idx is None:
        lines.append(text)
    else:
        lines.insert(idx + 1, text)
open(out, "w").write("\n".join(lines) + "\n")
PY
  sudo cp -n "$pam" "$pam.dots.bak" 2>/dev/null || true
  sudo_run install -m644 "$tmp" "$pam"
  rm -f "$tmp"
  log_ok "$pam now unlocks the keyring at login (password logins only, not autologin or fingerprint)"
}
add_keyring_pam /etc/pam.d/sddm

# 2) Electron apps: use libsecret, not the plaintext fallback. Read by the system electron wrappers and by
#    the obsidian launcher; harmless where a file is not used.
flag='--password-store=gnome-libsecret'
for f in "$HOME/.config/electron-flags.conf" "$HOME/.config/obsidian/user-flags.conf"; do
  run mkdir -p "$(dirname "$f")"
  if ! is_dry && ! grep -qs -- "$flag" "$f" 2>/dev/null; then
    printf '%s\n' "$flag" >>"$f"
  fi
done

# 3) the default "login" keyring has to exist once; it is created at the first password login after the PAM change
if ! is_dry && has secret-tool; then
  if ! secret-tool lookup dotfiles probe >/dev/null 2>&1 && ! busctl --user status org.freedesktop.secrets >/dev/null 2>&1; then
    log_info "secret service not running yet: log out and in once (password login), then open seahorse to check the 'Login' keyring"
  fi
fi
log_ok "keyring ready; verify with: secret-tool store --label=test dotfiles probe && secret-tool lookup dotfiles probe"
