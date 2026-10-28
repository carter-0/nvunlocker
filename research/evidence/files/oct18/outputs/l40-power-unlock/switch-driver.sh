#!/bin/bash
set -Eeuo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)/driver
systemctl mask --runtime --now nvidia-persistenced.service
if fuser /dev/nvidia0 /dev/nvidiactl; then echo GPU-clients-remain; exit 2; fi
for m in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
 if test -d /sys/module/$m; then timeout -k 3 15 modprobe -r "$m"; fi
done
python3 /opt/l40-unlock/scripts/select_l40.py stock-raw
echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset
sleep 1
if test "${1:-}" = preunlock; then python3 /opt/l40-unlock/scripts/select_l40.py enabled-raw; fi
modprobe video
modprobe drm
modprobe drm_kms_helper
insmod "$root/nvidia.ko" NVreg_EnableGpuFirmware=0
insmod "$root/nvidia-uvm.ko"
insmod "$root/nvidia-modeset.ko"
insmod "$root/nvidia-drm.ko"
timeout -k 3 30 nvidia-smi --query-gpu=name,uuid,power.limit,clocks.max.sm --format=csv
cat /proc/driver/nvidia/gpus/0000:01:00.0/information
