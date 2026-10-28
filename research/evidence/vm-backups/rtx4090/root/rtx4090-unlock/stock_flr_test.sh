#!/bin/bash
set -Eeuo pipefail

root=/root/rtx4090-unlock
gpu=/sys/bus/pci/devices/0000:00:07.0
log="$root/evidence/stock-flr-recovery.log"
exec > >(tee -a "$log") 2>&1

verify_identity() {
  test "$(cat "$gpu/vendor")" = 0x10de
  test "$(cat "$gpu/device")" = 0x2684
  test "$(cat "$gpu/subsystem_vendor")" = 0x196e
  test "$(cat "$gpu/subsystem_device")" = 0x13b3
  test "$(cat "$gpu/reset_method")" = flr
  test "$(modinfo -F version nvidia)" = 575.51.03
}

recover() {
  timeout --kill-after=5s 20s modprobe nvidia || true
  timeout --kill-after=5s 20s modprobe nvidia_uvm || true
  timeout --kill-after=5s 30s nvidia-smi || true
  systemctl start nvidia-persistenced.service 2>/dev/null || true
}

verify_identity
echo "START $(date --utc --iso-8601=seconds)"
nvidia-smi --query-compute-apps=pid --format=csv,noheader,nounits | grep -q '[0-9]' && {
  echo "Refusing FLR with active CUDA clients" >&2
  exit 3
}

systemd-run --quiet --unit=rtx4090-stock-flr-guard --on-active=90s \
  /bin/bash -c 'modprobe nvidia; modprobe nvidia_uvm; nvidia-smi >/root/rtx4090-unlock/evidence/flr-guard-smi.txt 2>&1 || true'
trap recover EXIT

systemctl stop nvidia-persistenced.service 2>/dev/null || true
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
  timeout --kill-after=5s 20s modprobe -r "$module" 2>/dev/null || true
done
if lsmod | awk '{print $1}' | grep -qx nvidia; then
  echo "Stock NVIDIA module remained loaded" >&2
  exit 4
fi

timeout --kill-after=5s 20s /bin/bash -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
sleep 2
recover
verify_identity
timeout --kill-after=5s 30s nvidia-smi --query-gpu=name,uuid,driver_version --format=csv,noheader
systemctl stop rtx4090-stock-flr-guard.timer 2>/dev/null || true
systemctl reset-failed rtx4090-stock-flr-guard.service 2>/dev/null || true
trap - EXIT
echo "PASS $(date --utc --iso-8601=seconds)"
