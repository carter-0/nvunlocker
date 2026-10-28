#!/usr/bin/env bash
set -Eeuo pipefail

root=/root/ad103-topology
bdf=0000:00:07.0
candidate="$root/source-580.95.05/kernel-open/nvidia.ko"
evidence="$root/gpc-write-probe-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

recover() { "$root/recover_stock.sh" > "$evidence/recovery.log" 2>&1 || true; }
trap recover EXIT

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2705
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x19da
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x5712
test "$(modinfo -F version "$candidate")" = 580.95.05
test "$(modinfo -F vermagic "$candidate")" = "$(uname -r) SMP preempt mod_unload modversions "
test "$(sha256sum "$candidate" | awk '{print $1}')" = da0b59290eaa143a8e4760a89799bd97d779e1afd7e30d076f651dc7df4391c5

nvidia-smi -L > "$evidence/stock-before.txt"
"$root/cuda_topology" > "$evidence/cuda-before.txt"
systemctl stop ad103-topology-recovery.timer ad103-topology-recovery.service 2>/dev/null || true
systemctl reset-failed ad103-topology-recovery.service 2>/dev/null || true
systemd-run --unit=ad103-topology-recovery --on-active=90s --timer-property=AccuracySec=1s "$root/recover_stock.sh" > "$evidence/recovery-timer.txt"

systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
for _ in {1..20}; do
    if ! fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset >/dev/null 2>&1; then break; fi
    sleep 0.25
done
if fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset 2>"$evidence/fuser.txt"; then
    cat "$evidence/fuser.txt" >&2
    exit 10
fi
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
python3 "$root/read_ad103_topology.py" > "$evidence/topology-before.json"
dmesg --clear >/dev/null 2>&1 || true

modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$candidate"
set +e
timeout --kill-after=3s 20s bash -c \
  'exec -a ad103-topology-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
dmesg > "$evidence/candidate-dmesg.txt"
pkill -KILL -f '^ad103-topology-trigger ' 2>/dev/null || true
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
python3 "$root/read_ad103_topology.py" > "$evidence/topology-after-candidate.json"

python3 - "$evidence/topology-before.json" "$evidence/topology-after-candidate.json" <<'PY'
import json, sys
a=json.load(open(sys.argv[1]))["registers"]
b=json.load(open(sys.argv[2]))["registers"]
for k in ("FUSE_OPT_GPC_DISABLE", "FUSE_STATUS_OPT_GPC", "RING_ENUM_GPC"):
    print(k, "before=" + a[k]["value"], "after=" + b[k]["value"])
PY
grep 'AD103: topology probe' "$evidence/candidate-dmesg.txt" || true

recover
trap - EXIT
systemctl stop ad103-topology-recovery.timer 2>/dev/null || true
systemctl reset-failed ad103-topology-recovery.service 2>/dev/null || true
nvidia-smi -L > "$evidence/stock-after.txt"
"$root/cuda_topology" > "$evidence/cuda-after.txt"
grep -q '^sm_count=66$' "$evidence/cuda-after.txt"
printf '%s\n' "$evidence"
