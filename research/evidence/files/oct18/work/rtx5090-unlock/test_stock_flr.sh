#!/bin/bash
set -Eeuo pipefail
exec > >(tee -a /root/tensor-unlock/stock-flr-test.log) 2>&1
date -Is
base=/sys/bus/pci/devices/0000:00:07.0
[ "$(cat "$base/device")" = 0x2b85 ]
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
systemd-run --unit=tensor-5090-reset-guard --on-active=90 /bin/bash /root/tensor-unlock/recover_stock.sh
trap '/bin/bash /root/tensor-unlock/recover_stock.sh' EXIT
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
  if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
timeout -k 3 20 sh -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
sleep 2
modprobe nvidia
modprobe nvidia_uvm
timeout -k 3 30 nvidia-smi
systemctl unmask --runtime nvidia-persistenced.service
systemctl start nvidia-persistenced.service
systemctl stop tensor-5090-reset-guard.timer
trap - EXIT
echo 'PASS: original driver restored following FLR'
