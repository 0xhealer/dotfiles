#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=../helper/helper.sh
source "$(dirname "${BASH_SOURCE[0]}")/../helper/helper.sh"
require_user
detect_platform

# VMware Workstation Pro from the .bundle copied into the repo root. Not for VMs, not for non-x86_64.
log_step "VMware Workstation Pro"
if [[ "${DOTS_VIRT:-$(systemd-detect-virt 2>/dev/null || true)}" == vmware ]]; then log_info "running inside VMware, skipping"; exit 0; fi
[[ "$(uname -m)" == x86_64 ]] || { log_info "VMware Workstation needs x86_64, skipping"; exit 0; }

bash "$DOTS_ROOT/tools/vmware-workstation.sh" install
