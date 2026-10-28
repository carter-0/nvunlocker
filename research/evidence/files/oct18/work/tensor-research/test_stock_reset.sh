#!/bin/bash
set -Eeuo pipefail
exec > >(tee -a /root/tensor-unlock/stock-reset-test.log) 2>&1
gpu=/sys/bus/pci/devices/0000:00:07.0
[[ $(cat "$gpu/device") == 0x2204 ]] || exit 2
[[ $(cat /sys/module/nvidia/version) == 580.95.05 ]] || exit 3
systemd-run --unit=tensor-stock-reset-guard --on-active=90 /bin/bash /root/tensor-unlock/restore_stock.sh
trap '/bin/bash /root/tensor-unlock/restore_stock.sh' EXIT
systemctl stop nvidia-persistenced.service
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    if lsmod | awk -v name="$module" '$1==name {found=1} END{exit !found}'; then
        timeout 15 modprobe -r "$module"
    fi
done
printf 'Available reset methods: '; cat "$gpu/reset_method"
timeout 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
echo 'FLR returned successfully'
modprobe nvidia
modprobe nvidia_uvm
timeout 30 nvidia-smi
python3 /root/tensor-unlock/read_gpu_state.py > /root/tensor-unlock/baseline/registers-after-stock-flr.json
systemctl stop tensor-stock-reset-guard.timer
trap - EXIT
systemctl start nvidia-persistenced.service
echo 'Stock FLR recovery verified'
