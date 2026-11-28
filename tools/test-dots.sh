#!/usr/bin/env bash
# Smoke test for dots: registry, presets, item paths and keybindings. Safe: dry-run, throwaway HOME.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export HOME USER; USER="$(id -un)"
HOME="$(mktemp -d)"
fail=0
ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'FAIL %s\n' "$1"; fail=1; }
check() { local name="$1"; shift; if "$@" >"$HOME/.out" 2>&1 </dev/null; then ok "$name"; else bad "$name"; tail -3 "$HOME/.out"; fi; }

check "list-packages" "$ROOT/dots" --list-packages
check "list-presets" "$ROOT/dots" --list-presets
check "unknown package fails" bash -c "! '$ROOT/dots' -n --packages=nope"
check "unknown preset fails" bash -c "! '$ROOT/dots' -n --preset=nope"
"$ROOT/dots" status >/dev/null 2>&1; [[ $? -le 1 ]] && ok "dots status" || bad "dots status"

# shellcheck source=../helper/packages.sh
DOTS_ROOT="$ROOT" source "$ROOT/helper/packages.sh"
dups="$(pkg_names | sort | uniq -d)"
[[ -z "$dups" ]] && ok "no duplicate package names" || bad "duplicate packages: $dups"

for e in "${ITEMS[@]}"; do
  n="${e%%:*}"
  [[ "$n" == fonts || "$n" == maple-mono ]] && continue
  while IFS= read -r line; do
    [[ -e "$ROOT/${line%%|*}" ]] || bad "item $n: missing ${line%%|*}"
  done < <(item_paths "$n")
done
ok "item sources exist"

steps="$(find "$ROOT/functions" -name '[0-9][0-9]-*.sh' -exec basename {} .sh \; | sed 's/^[0-9]*-//')"
while IFS='|' read -r name plat _ psteps ppk _; do
  [[ "$name" == \#* || "$plat" != linux ]] && continue
  IFS=',' read -r -a sa <<<"$psteps"
  for s in "${sa[@]}"; do
    [[ "$s" == - || "$s" == all ]] && continue
    grep -qx "$s" <<<"$steps" || bad "preset $name: unknown step $s"
  done
  IFS=',' read -r -a pa <<<"$ppk"
  for p in "${pa[@]}"; do
    [[ "$p" == - ]] && continue
    pkg_exists "$p" || bad "preset $name: unknown package $p"
  done
  check "dry-run preset $name" "$ROOT/dots" -n --preset="$name"
done <"$ROOT/presets.conf"
for e in "${PACKAGES[@]}"; do
  k="$(cut -d'|' -f3 <<<"$e")"
  [[ "$k" == step:* ]] && { grep -qx "${k#step:}" <<<"$steps" || bad "package ${e%%|*}: unknown step ${k#step:}"; }
done

for app in niri tmux nvim i3 yazi; do
  out="$("$ROOT/configs/scripts/keybindings" -r "$ROOT/configs" "$app")"
  [[ -n "$out" ]] && ok "keybindings $app" || bad "keybindings $app is empty"
done
"$ROOT/configs/scripts/keybindings" -m -r "$ROOT/configs" | cmp -s - "$ROOT/KEYBINDINGS.md" && ok "KEYBINDINGS.md is current" || bad "KEYBINDINGS.md is stale (regenerate it)"

rm -rf "$HOME"
exit $fail
