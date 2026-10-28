#!/bin/bash
# One bounded attempt on the explicitly authorized single GPU. No persistent installation.
set -Eeuo pipefail
root=/root/tensor-unlock
gpu=/sys/bus/pci/devices/0000:00:07.0
candidate=$root/nvidia-open-580.159.03/kernel-open/nvidia.ko
exec > >(tee -a "$root/bootstrap-attempt.log") 2>&1
date -Is
[[ $(cat "$gpu/vendor") == 0x10de && $(cat "$gpu/device") == 0x2204 && $(cat "$gpu/subsystem_device") == 0x1454 ]] || exit 2
[[ $(cat /sys/module/nvidia/version) == 580.95.05 ]] || exit 3
[[ -s "$root/baseline/stock-benchmark.jsonl" && -s "$candidate" ]] || exit 4
[[ $(modinfo -F version "$candidate") == 580.159.03 ]] || exit 5
systemd-run --unit=tensor-experiment-guard --on-active=180 /bin/bash "$root/restore_stock.sh"
trap '/bin/bash /root/tensor-unlock/restore_stock.sh' EXIT
systemctl stop nvidia-persistenced.service
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    if lsmod | awk -v name="$module" '$1==name {found=1} END{exit !found}'; then
        timeout 15 modprobe -r "$module"
    fi
done
timeout 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
python3 "$root/read_gpu_state.py" > "$root/pre-candidate-registers.json"
modprobe drm
modprobe ecc
insmod "$candidate" NVreg_OpenRmEnableUnsupportedGpus=1 NVreg_EnableGpuFirmware=18 NVreg_EnableGpuFirmwareLogs=2
echo 'Opening target device once to trigger the bounded bootstrap'
timeout 8 python3 -c 'import os; fd=os.open("/dev/nvidia0",os.O_RDWR); os.close(fd)' || true
sleep 2
python3 "$root/read_gpu_state.py" > "$root/post-candidate-registers.json"
dmesg > "$root/dmesg-post-candidate.txt"
timeout 20 rmmod nvidia
timeout 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
sleep 2
python3 "$root/read_gpu_state.py" > "$root/post-candidate-flr-registers.json"
modprobe nvidia
modprobe nvidia_uvm
timeout 30 nvidia-smi
python3 "$root/read_gpu_state.py" > "$root/post-stock-handoff-registers.json"
dmesg > "$root/dmesg-post-handoff.txt"
systemctl stop tensor-experiment-guard.timer
trap - EXIT
systemctl start nvidia-persistenced.service
echo 'Attempt and stock handoff finished; register data saved for inspection'
