#!/bin/bash
set -Eeuo pipefail
cd /tmp/l40-unlock
mode=${1:?stock or both}
unload() {
 for m in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
  if test -d /sys/module/$m; then timeout -k 3 15 modprobe -r "$m"; fi
 done
}
load() {
 echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset
 sleep 1
 modprobe nvidia
 modprobe nvidia_uvm
 systemctl unmask --runtime nvidia-persistenced.service
 systemctl start nvidia-persistenced.service
 nvidia-smi -L
}
cleanup() {
 rc=$?
 trap - EXIT
 if test $rc -ne 0; then unload; python3 l40_selectors.py stock; fi
 load
 exit "$rc"
}
systemctl mask --runtime --now nvidia-persistenced.service
trap cleanup EXIT
if fuser /dev/nvidia0 /dev/nvidiactl; then exit 2; fi
unload
python3 l40_selectors.py "$mode"
