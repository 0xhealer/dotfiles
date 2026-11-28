#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Docker Desktop (GUI to check and monitor containers)"

if has docker-desktop || [[ -x /opt/docker-desktop/bin/com.docker.backend ]]; then
  log_ok "Docker Desktop already installed"
  exit 0
fi
if [[ "$DOTS_ARCH" != x86_64 && "$(uname -m)" != x86_64 ]]; then
  log_warn "Docker Desktop needs x86_64, skipping"
  exit 0
fi
if [[ ! -e /dev/kvm ]] && ! is_dry; then
  log_warn "no /dev/kvm (virtualization off or inside a VM), Docker Desktop will not start here"
fi

base=https://desktop.docker.com/linux/main/amd64
case "$DOTS_FAMILY" in
  arch)
    # the AUR package conflicts with these; it bundles its own compose and buildx plugins, which
    # the system docker CLI uses too
    for pkg in docker-compose docker-buildx; do
      if pacman -Q "$pkg" >/dev/null 2>&1; then
        sudo_run pacman -Rdd --noconfirm "$pkg" || log_warn "could not remove $pkg"
      fi
    done
    aur_install docker-desktop || log_warn "could not install docker-desktop from the AUR"
    # Desktop is the only engine on this machine: drop the system docker unless the package needs it
    if pacman -Q docker-desktop >/dev/null 2>&1; then
      if pacman -Q docker >/dev/null 2>&1; then
        if pacman -Qi docker-desktop | grep '^Depends On' | tr ' ' '\n' | grep -qx 'docker\(>=.*\)\?'; then
          log_warn "docker-desktop depends on the docker package, keeping it (its service stays disabled)"
          sudo_run systemctl disable --now docker.service docker.socket || true
        else
          sudo_run systemctl disable --now docker.service docker.socket || true
          sudo_run pacman -Rns --noconfirm docker || log_warn "could not remove the system docker"
        fi
      fi
      has docker || pkg_install docker-cli
    fi
    ;;
  fedora)
    sudo_run dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo 2>/dev/null ||
      sudo_run dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo || true
    if is_dry; then
      printf '    [dry-run] dnf install %s/docker-desktop-x86_64.rpm\n' "$base"
    else
      tmp="$(mktemp -d)"
      curl -fsSL -o "$tmp/dd.rpm" "$base/docker-desktop-x86_64.rpm" &&
        sudo_run dnf install -y "$tmp/dd.rpm" || log_warn "could not install Docker Desktop"
      rm -rf "$tmp"
    fi
    ;;
  debian)
    if is_dry; then
      printf '    [dry-run] apt install %s/docker-desktop-amd64.deb\n' "$base"
    else
      tmp="$(mktemp -d)"
      curl -fsSL -o "$tmp/dd.deb" "$base/docker-desktop-amd64.deb" &&
        sudo_run apt-get install -y "$tmp/dd.deb" ||
        log_warn "could not install Docker Desktop (it needs Docker's apt repo for docker-ce-cli: docs.docker.com/desktop/setup/install/linux)"
      rm -rf "$tmp"
    fi
    ;;
esac

if ! is_dry && has docker-desktop; then
  systemctl --user enable docker-desktop 2>/dev/null || log_warn "could not enable the docker-desktop user service"
  log_ok "Docker Desktop installed; launch it from the app menu. System docker stays the default (docker), Docker Desktop is: ddk ... (docker --context desktop-linux)"
fi
