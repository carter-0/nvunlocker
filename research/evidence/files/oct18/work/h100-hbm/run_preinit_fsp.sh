#!/bin/bash
set -eu
cd /home/Ubuntu/h100-hbm
restore() {
  modprobe nvidia
  systemctl start nvidia-persistenced
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
printf 1 > /sys/bus/pci/devices/0000:01:00.0/reset
python3 wait_fsp_ready.py
python3 fsp_read_probe.py --channel 0 --query knobs || true
python3 fsp_read_probe.py --channel 0 --query caps || true
python3 preinit_probe.py
printf 1 > /sys/bus/pci/devices/0000:01:00.0/reset
