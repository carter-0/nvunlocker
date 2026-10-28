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
python3 trace_fsp_boot_access.py > fsp-boot-access-trace.jsonl
cat fsp-boot-access-trace.jsonl
