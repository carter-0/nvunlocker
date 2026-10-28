#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock/pmu-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea

reload_driver() {
    systemctl stop nvidia-persistenced.service
    timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
    timeout -k 3 15 modprobe -r nvidia
    if [ "$1" = sm ]; then
        modprobe nvidia NVreg_RegistryDwords=RMEnableSMECC=1
    else
        modprobe nvidia
    fi
    modprobe nvidia_uvm
    timeout -k 3 25 nvidia-smi -pm 1
}

restore() {
    trap - EXIT
    reload_driver default
    bash control.sh bootstrap
    python3 pmu_rf_ecc_control_next.py restore
    bash /root/tensor-unlock/next-step/finish_unlock.sh enable
    python3 ecc_status_next.py
}

bash control.sh bootstrap
python3 pmu_rf_ecc_control_next.py enable
trap restore EXIT
bash /root/tensor-unlock/next-step/finish_unlock.sh enable
reload_driver sm
timeout -k 3 25 python3 ecc_status_next.py --sm-init
timeout -k 3 25 /root/tensor-unlock/precision_cycles_probe 4 8191 1
