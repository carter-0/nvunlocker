#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
restore() {
    printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset || true
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset
python3 wait_fsp_ready.py
timeout 6 python3 fsp_read_probe.py --channel 2 --query one-cap --cap-type 0x13
