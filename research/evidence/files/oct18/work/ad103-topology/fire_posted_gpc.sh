#!/usr/bin/env bash
set -Eeuo pipefail
root=/root/ad103-topology
bdf=0000:00:07.0
candidate="$root/source-580.95.05/kernel-open/nvidia.ko"
evidence="$root/posted-gpc-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1
recover() {
  set +e
  pkill -KILL -f '^ad103-posted-trigger ' 2>/dev/null
  timeout --kill-after=2s 12s modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
  echo 1 > /sys/bus/pci/devices/$bdf/reset
  modprobe nvidia
  nvidia-smi -L
}
trap recover EXIT

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2705
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x19da
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x5712
test "$(sha256sum "$candidate" | awk '{print $1}')" = 8dbf3d5c4690e334accd47b7c8a64d8274766f8808d5d3cc65635192bf1204f5
"$root/validate_posted_rop.py" --target 0x820350 --value 0
nvidia-smi -L
"$root/cuda_topology" > "$evidence/cuda-before.txt"

systemctl stop ad103-topology-recovery.timer ad103-topology-recovery.service 2>/dev/null || true
systemctl reset-failed ad103-topology-recovery.service 2>/dev/null || true
systemd-run --unit=ad103-topology-recovery --on-active=60s --timer-property=AccuracySec=1s "$root/recover_stock.sh" > "$evidence/recovery-timer.txt"
systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
for _ in {1..20}; do
  ! fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset >/dev/null 2>&1 && break
  sleep .25
done
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > /sys/bus/pci/devices/$bdf/reset
python3 "$root/read_ad103_topology.py" > "$evidence/topology-before.json"
dmesg --clear >/dev/null 2>&1 || true
modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$candidate"
set +e
timeout --kill-after=2s 12s bash -c \
 'exec -a ad103-posted-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
dmesg > "$evidence/candidate-dmesg.txt"
pkill -KILL -f '^ad103-posted-trigger ' 2>/dev/null || true
timeout --kill-after=2s 12s modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
python3 "$root/read_ad103_topology.py" > "$evidence/topology-after.json"
python3 - "$evidence/topology-before.json" "$evidence/topology-after.json" <<'PY'
import json,sys
for f in sys.argv[1:]:
 j=json.load(open(f))["registers"]
 print(f, 'GPC_OPT='+j['FUSE_OPT_GPC_DISABLE']['value'], 'GPC_STATUS='+j['FUSE_STATUS_OPT_GPC']['value'], 'RING='+j['RING_ENUM_GPC']['value'])
PY
grep 'AD103:' "$evidence/candidate-dmesg.txt" || true

echo 1 > /sys/bus/pci/devices/$bdf/reset
modprobe nvidia
nvidia-smi -L
"$root/cuda_topology" > "$evidence/cuda-after.txt"
cat "$evidence/cuda-after.txt"
trap - EXIT
systemctl stop ad103-topology-recovery.timer 2>/dev/null || true
printf '%s\n' "$evidence"
