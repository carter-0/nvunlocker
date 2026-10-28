#!/bin/bash
# Reversible mode switch for the one tested RTX 3090, once PLM is open.
set -Eeuo pipefail
cd /root/tensor-unlock
mode=${1:?stock or unlocked required}
[[ $mode == stock || $mode == unlocked ]]
exec 9>/run/tensor-unlock.lock
flock -n 9
[[ $(cat /sys/module/nvidia/version) == 580.95.05 ]]
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
cleanup() {
    local status=$?
    trap - EXIT
    if (( status != 0 )); then /bin/bash /root/tensor-unlock/restore_stock.sh; fi
    systemctl unmask --runtime nvidia-persistenced.service
    systemctl start nvidia-persistenced.service
    exit "$status"
}
trap cleanup EXIT
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    if [[ -d /sys/module/$module ]]; then timeout -k 5 20 modprobe -r "$module"; fi
done
python3 gpu_selectors.py "$mode"
timeout -k 5 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
modprobe nvidia
modprobe nvidia_uvm
timeout -k 5 30 nvidia-smi
python3 read_gpu_state.py
