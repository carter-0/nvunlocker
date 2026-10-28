#!/usr/bin/env bash
set -euo pipefail

root=/root/ad102-topology
bdf=0000:00:07.0
candidate="$root/nvidia-bootstrap-580.159.03-asus.ko"
evidence="$root/bootstrap-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2684
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x1043
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x8932
test "$(modinfo -F vermagic "$candidate")" = "$(uname -r) SMP preempt mod_unload modversions "
test "$(modinfo -F version "$candidate")" = 580.159.03
test -f /lib/firmware/nvidia/580.159.03/gsp_ga10x.bin

systemctl stop ad102-topology-recovery.timer ad102-topology-recovery.service 2>/dev/null || true
systemctl reset-failed ad102-topology-recovery.service 2>/dev/null || true
systemd-run --unit=ad102-topology-recovery --on-active=90s --timer-property=AccuracySec=1s "$root/recover_stock.sh"

systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
python3 /root/read_ad102_topology.py > "$evidence/before.json"
dmesg --clear > /dev/null 2>&1 || true

modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$candidate"
set +e
timeout --kill-after=3s 20s bash -c \
  'exec -a ad102-topology-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
dmesg > "$evidence/candidate-dmesg.txt"
pkill -KILL -f '^ad102-topology-trigger ' 2>/dev/null || true
rmmod nvidia
python3 /root/read_ad102_topology.py > "$evidence/after-candidate.json"

"$root/recover_stock.sh" | tee "$evidence/recovery.txt"
systemctl stop ad102-topology-recovery.timer 2>/dev/null || true
systemctl reset-failed ad102-topology-recovery.service 2>/dev/null || true

grep 'AD102:' "$evidence/candidate-dmesg.txt" || true
python3 - "$evidence/after-candidate.json" <<'PY'
import json, sys
j=json.load(open(sys.argv[1]))
for k in ("FEAT_OVR_PLM", "FUSE_OPT_GPC_DISABLE", "FUSE_STATUS_OPT_GPC"):
    print(k, j["registers"][k]["value"])
PY
