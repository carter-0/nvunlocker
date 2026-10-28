#!/usr/bin/env bash
set -u
systemctl stop nvidia-persistenced.service 2>/dev/null || true
pkill -KILL -f '^ad103-topology-trigger ' 2>/dev/null || true
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia 2>/dev/null || true
if [[ -e /sys/bus/pci/devices/0000:00:07.0/reset ]]; then
    echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset || true
fi
modprobe nvidia
modprobe nvidia_uvm
systemctl unmask --runtime nvidia-persistenced.service 2>/dev/null || true
systemctl start nvidia-persistenced.service 2>/dev/null || true
nvidia-smi -L
