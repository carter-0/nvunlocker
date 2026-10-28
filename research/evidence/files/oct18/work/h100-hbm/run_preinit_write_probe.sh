#!/bin/bash
set -eu
restore() {
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset
python3 /home/Ubuntu/h100-hbm/preinit_write_probe.py
printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset
