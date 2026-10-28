#!/bin/bash
set -Eeuo pipefail
cd /tmp/l40-unlock
systemctl mask --runtime --now nvidia-persistenced.service
for m in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
 if test -d /sys/module/$m; then modprobe -r "$m"; fi
done
echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset
sleep 1
modprobe nvidia 'NVreg_RegistryDwords=RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=8;'
modprobe nvidia_uvm
systemctl unmask --runtime nvidia-persistenced.service
systemctl start nvidia-persistenced.service
/tmp/precision_cycles_probe 8 8191 2 > precision-registry.jsonl
./extra_jit > extra-registry.jsonl
./rt_probe > rt-registry.jsonl
/tmp/precision_cycles_probe 8 8191 1 > precision-after-rt-registry.jsonl
./extra_jit > extra-after-rt-registry.jsonl
cat extra-registry.jsonl extra-after-rt-registry.jsonl
