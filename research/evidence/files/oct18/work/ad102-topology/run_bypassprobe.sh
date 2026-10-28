#!/usr/bin/env bash
set -e
root=/root/ad102-topology
bdf=0000:00:07.0
systemctl stop ad102-bypassprobe-recovery.timer ad102-bypassprobe-recovery.service 2>/dev/null || true
systemd-run --unit=ad102-bypassprobe-recovery --on-active=90s "$root/recover_stock.sh" >/dev/null
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
python3 "$root/read_ad102_topology.py" > "$root/bypassprobe-before.json"
dmesg -C
modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$root/source-580.159.03-bypass/kernel-open/nvidia.ko"
set +e
timeout --kill-after=3s 20s bash -c \
  'exec -a ad102-bypassprobe python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
pkill -KILL -f '^ad102-bypassprobe ' 2>/dev/null || true
dmesg | grep -E 'AD102BYPASS|NVRM' | tail -n 80 || true
rmmod nvidia
python3 "$root/read_ad102_topology.py" > "$root/bypassprobe-after.json"
python3 - <<'PY'
import json
for p in ("/root/ad102-topology/bypassprobe-before.json",
          "/root/ad102-topology/bypassprobe-after.json"):
    j=json.load(open(p)); print(p)
    for k in ("FUSE_OPT_GPC_DISABLE", "FUSE_STATUS_OPT_GPC",
              "FUSE_FUSEBYPASS_HYP", "FUSE_BYPASS_FUSES_STATUS"):
        print(k, j["registers"][k]["value"])
PY
