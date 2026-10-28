#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock/pmu-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea
trial_conf=/run/modprobe.d/rtx5090-gpcmmu-trial.conf
test ! -e "$trial_conf"
mkdir -p /run/modprobe.d
printf '%s\n' 'options nvidia NVreg_RegistryDwords=RMEnableSMECC=1' > "$trial_conf"
trap 'rm -f "$trial_conf"' EXIT
reload_sm_helper() {
    systemctl stop nvidia-persistenced.service
    timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
    timeout -k 3 15 modprobe -r nvidia
    ./vfe_boot_probe > next-early-sm-bootstrap.log 2>&1 &
    monitor_pid=$!
    timeout -k 3 35 modprobe nvidia NVreg_RegistryDwords=RMEnableSMECC=1
    timeout -k 3 35 modprobe nvidia_uvm
    timeout -k 3 35 nvidia-smi -pm 1
    wait "$monitor_pid"
    cat next-early-sm-bootstrap.log
}
reload_sm_plain() {
    systemctl stop nvidia-persistenced.service
    timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
    timeout -k 3 15 modprobe -r nvidia
    timeout -k 3 35 modprobe nvidia NVreg_RegistryDwords=RMEnableSMECC=1
    timeout -k 3 35 modprobe nvidia_uvm
    timeout -k 3 35 nvidia-smi -pm 1
}
reload_sm_helper
python3 gpcmmu_sm_selector_next.py enable
echo 'Reloading with hardware selector and SM-init parameter both enabled'
probe_result=0
if [ "${1:-initialized}" = helper-free ]; then
    reload_sm_plain
    timeout -k 3 30 python3 gpcmmu_helper_free_probe_next.py || probe_result=$?
    reload_sm_helper
    python3 gpcmmu_sm_selector_next.py restore
else
    reload_sm_helper
    python3 gpcmmu_initialized_probe_next.py
fi
rm -f "$trial_conf"
systemctl stop nvidia-persistenced.service
timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
timeout -k 3 15 modprobe -r nvidia
modprobe nvidia
modprobe nvidia_uvm
timeout -k 3 35 nvidia-smi -pm 1
bash ../next-step/all.sh status
trap - EXIT
exit "$probe_result"
