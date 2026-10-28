#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock/pmu-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea
# The runtime-only option also covers a background modprobe racing our reload.
# /run is temporary; remove our exact file on every script exit and before the
# final normal reload. The driver binaries and persistent config stay unchanged.
trial_conf=/run/modprobe.d/rtx5090-gpcmmu-trial.conf
test ! -e "$trial_conf"
mkdir -p /run/modprobe.d
printf '%s\n' 'options nvidia NVreg_RegistryDwords=RMEnableSMECC=1' > "$trial_conf"
trap 'rm -f "$trial_conf"' EXIT
gcc -O2 -Wall -Wextra vfe_boot_probe.c -o vfe_boot_probe
systemctl stop nvidia-persistenced.service
timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
timeout -k 3 15 modprobe -r nvidia
./vfe_boot_probe > next-sm-init-bootstrap.log 2>&1 &
monitor_pid=$!
modprobe nvidia NVreg_RegistryDwords=RMEnableSMECC=1
modprobe nvidia_uvm
timeout -k 3 35 nvidia-smi -pm 1
wait "$monitor_pid"
cat next-sm-init-bootstrap.log
if [ "${1:-remap}" = inject ]; then
    python3 gpcmmu_inject_probe_next.py
elif [ "${1:-remap}" = generation ]; then
    python3 gpcmmu_generation_probe_next.py
else
    GPCMMU_SM_INIT=1 python3 gpcmmu_timed_probe_next.py "${1:-remap}"
fi
# The probe restores the hardware selector before returning. Normal cleanup
# reloads the unmodified driver with its normal parameter defaults.
rm -f "$trial_conf"
systemctl stop nvidia-persistenced.service
timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
timeout -k 3 15 modprobe -r nvidia
modprobe nvidia
modprobe nvidia_uvm
timeout -k 3 35 nvidia-smi -pm 1
bash /root/tensor-unlock/next-step/all.sh status
trap - EXIT
