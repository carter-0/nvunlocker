#!/bin/bash
# Restore the original volatile selectors, then the installed driver.
set -u
cd /root/tensor-unlock || exit 1
exec >>recovery.log 2>&1
date -Is
[[ $(cat /sys/bus/pci/devices/0000:00:07.0/device) == 0x2204 ]] || exit 2
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    if [[ -d /sys/module/$module ]]; then timeout -k 5 20 modprobe -r "$module" || true; fi
done
if [[ ! -d /sys/module/nvidia ]]; then
    # This safely refuses when the gate is already sealed or state is unfamiliar.
    python3 gpu_selectors.py stock || true
    timeout -k 5 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset' || true
    modprobe nvidia || true
    modprobe nvidia_uvm || true
fi
systemctl unmask --runtime nvidia-persistenced.service
timeout -k 5 30 nvidia-smi || true
systemctl start nvidia-persistenced.service || true
date -Is
