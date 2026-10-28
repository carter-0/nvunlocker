#!/bin/bash
set -u
exec >>/root/tensor-unlock/recovery.log 2>&1
date -Is
base=/sys/bus/pci/devices/0000:00:07.0
[ "$(cat "$base/vendor")" = 0x10de ] && [ "$(cat "$base/device")" = 0x2b85 ] || exit 2
systemctl stop nvidia-persistenced.service || true
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
  if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod" || true; fi
done
if ! grep -q '^nvidia ' /proc/modules; then
  timeout -k 3 20 sh -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset' || true
  modprobe nvidia
  modprobe nvidia_uvm
fi
systemctl unmask --runtime nvidia-persistenced.service || true
systemctl start nvidia-persistenced.service || true
timeout -k 3 20 nvidia-smi
