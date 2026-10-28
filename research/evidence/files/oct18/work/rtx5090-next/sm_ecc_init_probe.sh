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
    timeout -k 3 25 python3 sm_ecc_init_probe_next.py
    bash /root/tensor-unlock/next-step/all.sh status
}
timeout -k 3 25 python3 sm_ecc_init_probe_next.py
trap restore EXIT
reload_driver sm
timeout -k 3 25 python3 sm_ecc_init_probe_next.py --sm-init
