#!/usr/bin/env bash
set -Eeuo pipefail

root=/root/ad103-topology
bdf=0000:00:07.0
evidence="$root/baseline-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

recover() {
    "$root/recover_stock.sh" > "$evidence/recovery.log" 2>&1 || true
}
trap recover EXIT

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2705
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x19da
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x5712

date --utc --iso-8601=seconds > "$evidence/captured-at.txt"
nvidia-smi -q > "$evidence/nvidia-smi-q.txt"
nvidia-smi --query-gpu=name,uuid,pci.device_id,pci.sub_device_id,driver_version,vbios_version,memory.total,power.limit,power.max_limit,clocks.max.sm,clocks.max.memory,compute_cap --format=csv,noheader,nounits > "$evidence/identity.csv"
lspci -vvv -s 00:07.0 > "$evidence/lspci-vvv.txt"
cat /proc/driver/nvidia/params > "$evidence/nvidia-params.txt"
"$root/cuda_topology" > "$evidence/cuda-before.txt"
dmesg > "$evidence/dmesg-before.txt"

systemctl stop nvidia-persistenced.service 2>/dev/null || true
if fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset 2>"$evidence/fuser.txt"; then
    cat "$evidence/fuser.txt" >&2
    echo "GPU client remains" >&2
    exit 10
fi

modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
python3 "$root/read_ad103_topology.py" > "$evidence/topology-stock-post-flr.json"

recover
trap - EXIT
nvidia-smi -L > "$evidence/nvidia-smi-after.txt"
"$root/cuda_topology" > "$evidence/cuda-after.txt"
printf '%s\n' "$evidence"
