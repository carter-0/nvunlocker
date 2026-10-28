#!/bin/bash
set -eu
restore() {
    printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset || true
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
cd /home/Ubuntu/h100-hbm
python3 pmu_fsp_ch4_prc_crossroute.py "$@"
