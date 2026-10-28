#!/bin/bash
# Exact-machine, reversible experiment. Keep the installed 580.95.05 driver intact.
set -Eeuo pipefail
cd /root/tensor-unlock
exec 9>/run/tensor-unlock.lock
flock -n 9
gpu=/sys/bus/pci/devices/0000:00:07.0
candidate=$PWD/nvidia-open-580.159.03/kernel-open/nvidia.ko
[[ $(cat "$gpu/vendor") == 0x10de && $(cat "$gpu/device") == 0x2204 && $(cat "$gpu/subsystem_device") == 0x1454 ]]
[[ $(cat /sys/module/nvidia/version) == 580.95.05 ]]
[[ $(uname -r) == 6.8.0-59-generic ]]
[[ $(modinfo -F version "$candidate") == 580.159.03 ]]
logdir=$PWD/runs/$(date -u +%Y%m%dT%H%M%SZ)
mkdir -p "$logdir"
exec > >(tee "$logdir/unlock.log") 2>&1
date -Is
guard=tensor-unlock-recovery-$(date +%s)-$$
systemd-run --unit="$guard" --on-active=240 /bin/bash "$PWD/restore_stock.sh"
cleanup() {
    local status=$?
    trap - EXIT
    /bin/bash /root/tensor-unlock/restore_stock.sh
    systemctl stop "$guard.timer" || true
    exit "$status"
}
trap cleanup EXIT
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    if [[ -d /sys/module/$module ]]; then timeout -k 5 20 modprobe -r "$module"; fi
done
timeout -k 5 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
python3 read_gpu_state.py > "$logdir/before.json"
plm=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["registers"]["FEAT_OVR_PLM"]["value"])' "$logdir/before.json")
if [[ $plm != 0xffffffff ]]; then
    # The second value is the observed result of a one-time PLM reseal probe.
    [[ $plm == 0xffffff8f || $plm == 0xfffffcee ]]
    modprobe drm
    modprobe ecc
    insmod "$candidate" NVreg_OpenRmEnableUnsupportedGpus=1 NVreg_EnableGpuFirmware=18 NVreg_EnableGpuFirmwareLogs=2
    # The firmware exploit intentionally times out the Booter; about 63s is normal.
    # The privileged open intentionally fails after setting the overrides.
    timeout -k 10 100 python3 -c 'import os; f=os.open("/dev/nvidia0",os.O_RDWR); os.close(f)' || true
    python3 read_gpu_state.py > "$logdir/after-bootstrap.json"
    dmesg > "$logdir/dmesg-bootstrap.txt"
    timeout -k 5 20 rmmod nvidia
fi
python3 gpu_selectors.py unlocked
timeout -k 5 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
modprobe nvidia
modprobe nvidia_uvm
systemctl unmask --runtime nvidia-persistenced.service
timeout -k 5 30 nvidia-smi
python3 read_gpu_state.py > "$logdir/final.json"
timeout -k 5 30 python3 query_rates.py --bdf 0000:00:07.0 --uuid GPU-8187c1df-1c08-ad9e-1503-750776a2eeac --driver 580.95.05 --memory-mib 24576 --expect full > "$logdir/rates.json"
systemctl stop "$guard.timer"
trap - EXIT
systemctl start nvidia-persistenced.service
echo "Unlock confirmed; stock driver running. Evidence: $logdir"
