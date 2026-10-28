#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
restore() {
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset
python3 wait_fsp_ready.py
python3 preinit_probe.py
