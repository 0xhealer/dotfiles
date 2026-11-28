#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

log_step "Docker and virtualization"

case "$DOTS_FAMILY" in
  arch)
    # no system docker engine here: Docker Desktop (step docker-desktop) provides the docker CLI, compose and the engine
    pkg_install qemu-full virt-manager virt-install virt-viewer libvirt dnsmasq nftables edk2-ovmf swtpm dmidecode virtiofsd guestfs-tools libosinfo
    ;;
  debian)
    pkg_install docker.io docker-compose-v2 docker-compose qemu-system-x86 qemu-system-gui qemu-utils libvirt-daemon-system libvirt-clients virt-manager virtinst virt-viewer ovmf swtpm dnsmasq-base bridge-utils iptables virtiofsd libguestfs-tools libosinfo-bin osinfo-db
    ;;
  fedora)
    pkg_install moby-engine docker-compose qemu-kvm libvirt virt-manager virt-install virt-viewer edk2-ovmf swtpm libvirt-daemon-config-network virtiofsd guestfs-tools libosinfo
    ;;
esac

has dockerd && { sudo_run systemctl enable --now docker.service || log_warn "could not start docker"; }
sudo_run systemctl enable --now libvirtd.service || log_warn "could not start libvirtd"

# manage VMs without sudo: libvirt group for the system connection, kvm for /dev/kvm
for g in libvirt kvm; do
  if getent group "$g" >/dev/null 2>&1 || is_dry; then sudo_run usermod -aG "$g" "$(id -un)"; fi
done
# virsh, virt-install and virt-manager use the system connection by default (all shells and sessions)
run mkdir -p "$HOME/.config/libvirt"
if ! is_dry; then printf 'uri_default = "qemu:///system"\n' >"$HOME/.config/libvirt/libvirt.conf"; fi
# btrfs copy-on-write fragments VM disks; images made after this are no-CoW
if ! is_dry && [[ "$(stat -f -c %T /var/lib/libvirt/images 2>/dev/null)" == btrfs ]]; then
  sudo chattr +C /var/lib/libvirt/images 2>/dev/null || true
fi
if ! is_dry; then
  # libvirtd needs a moment before virsh can talk to it
  for _ in 1 2 3 4 5; do sudo virsh -c qemu:///system net-list --all >/dev/null 2>&1 && break; sleep 1; done
  if ! sudo virsh -c qemu:///system net-info default >/dev/null 2>&1; then
    log_warn "libvirt 'default' network missing, defining it"
    sudo virsh -c qemu:///system net-define /usr/share/libvirt/networks/default.xml || log_warn "could not define default network"
  fi
  sudo virsh -c qemu:///system net-autostart default >/dev/null 2>&1 || log_warn "could not autostart default network"
  if ! sudo virsh -c qemu:///system net-info default 2>/dev/null | grep -q 'Active:.*yes'; then
    if ! net_err="$(sudo virsh -c qemu:///system net-start default 2>&1)"; then
      log_warn "default network not running: ${net_err//$'\n'/ }"
    fi
  fi
fi
# Docker sets the FORWARD policy to DROP, which silences VMs on libvirt's NAT bridge; let virbr0 through
if has dockerd || is_dry; then
write_root_file /etc/systemd/system/virbr0-docker.service "[Unit]
Description=Let libvirt NAT traffic pass Docker's firewall
After=docker.service libvirtd.service
Wants=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'for d in -i -o; do iptables -C DOCKER-USER \$d virbr0 -j ACCEPT 2>/dev/null || iptables -I DOCKER-USER \$d virbr0 -j ACCEPT; done; true'

[Install]
WantedBy=multi-user.target"
sudo_run systemctl daemon-reload
sudo_run systemctl enable --now virbr0-docker.service || log_warn "could not enable virbr0-docker.service"
fi

run mkdir -p "$HOME/.local/bin"
for s in mkvm cachyos-vm; do
  ensure_executable "$DOTS_ROOT/configs/scripts/$s"
  link_config "$DOTS_ROOT/configs/scripts/$s" "$HOME/.local/bin/$s"
done

if getent group docker >/dev/null; then
  sudo_run usermod -aG docker,libvirt "$(id -un)"
else
  sudo_run usermod -aG libvirt "$(id -un)"
fi

log_ok "installed; log out and in once (docker and libvirt groups), then VMs: virt-manager, or run cachyos-vm to create a CachyOS VM (downloads the ISO)"
