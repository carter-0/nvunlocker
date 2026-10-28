#!/bin/bash
set -Eeuo pipefail
cd "$(dirname -- "$0")"
test "$(id -u)" = 0
# Integer Tensor throughput is latched: restore it with a full driver/GPU reset.
load() {
 modprobe nvidia
 modprobe nvidia_uvm
 systemctl unmask --runtime nvidia-persistenced.service
 systemctl start nvidia-persistenced.service
}
systemctl mask --runtime --now nvidia-persistenced.service
trap load EXIT
if fuser /dev/nvidia0 /dev/nvidiactl; then echo 'Stop GPU clients before restoring' >&2; exit 2; fi
for mod in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
 if test -d /sys/module/$mod; then timeout -k 3 15 modprobe -r "$mod"; fi
done
python3 scripts/select_l40.py stock-raw
echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset
sleep 1
