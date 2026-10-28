#!/bin/bash
set -Eeuo pipefail
cd /tmp/l40-unlock
exec > >(tee bootstrap.log) 2>&1
bdf=/sys/bus/pci/devices/0000:01:00.0
unload() {
 for m in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
  if test -d /sys/module/$m; then timeout -k 3 15 modprobe -r "$m"; fi
 done
}
recover() {
 trap - EXIT
 unload
 echo 1 > "$bdf/reset"
 sleep 1
 modprobe nvidia
 modprobe nvidia_uvm
 systemctl unmask --runtime nvidia-persistenced.service
 systemctl start nvidia-persistenced.service
 nvidia-smi -L
}
test "$(cat "$bdf/device")" = 0x26b5
test "$(cat "$bdf/subsystem_device")" = 0x169d
test "$(cat /sys/module/nvidia/version)" = 580.126.09
python3 /tmp/read_bar.py
systemctl mask --runtime --now nvidia-persistenced.service
trap recover EXIT
if fuser /dev/nvidia0 /dev/nvidiactl; then echo GPU-clients-remain; exit 2; fi
unload
echo 1 > "$bdf/reset"
sleep 1
modprobe ecdh_generic
modprobe ecdsa_generic
insmod open-gpu-kernel-modules-580.126.09/kernel-open/nvidia.ko
set +e
timeout -k 3 30 python3 -c 'import os; os.open("/dev/nvidia0",os.O_RDWR)'
rc=$?
set -e
echo bootstrap-trigger-exit=$rc
unload
python3 /tmp/read_bar.py
recover
python3 /tmp/read_bar.py
