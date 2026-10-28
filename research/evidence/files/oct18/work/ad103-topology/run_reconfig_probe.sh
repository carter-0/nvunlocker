#!/usr/bin/env bash
set -Eeuo pipefail

root=/root/ad103-topology
bdf=0000:00:07.0
candidate="$root/source-580.95.05/kernel-open/nvidia.ko"
registry_dwords=${REGISTRY_DWORDS:-}
label=${PROBE_LABEL:-stock-registry}
evidence="$root/reconfig-probe-${label}-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

recover() {
    set +e
    timeout --kill-after=2s 15s modprobe -r \
        nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
    echo 1 > "/sys/bus/pci/devices/$bdf/reset"
    modprobe nvidia
    modprobe nvidia_uvm
    systemctl unmask --runtime nvidia-persistenced.service 2>/dev/null || true
    systemctl start nvidia-persistenced.service 2>/dev/null || true
    nvidia-smi -L
}
trap recover EXIT

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2705
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x19da
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x5712
test -s "$candidate"

cat /proc/sys/kernel/random/boot_id > "$evidence/boot-id.txt"
nvidia-smi --query-gpu=name,uuid,driver_version \
    --format=csv,noheader > "$evidence/stock-before.csv"
"$root/cuda_topology" > "$evidence/cuda-before.txt"

systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
for _ in {1..20}; do
    ! fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset >/dev/null 2>&1 && break
    sleep .25
done
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
dmesg --clear >/dev/null 2>&1 || true
modprobe ecdh_generic
modprobe ecdsa_generic
if [[ -n "$registry_dwords" ]]; then
    insmod "$candidate" "NVreg_RegistryDwords=$registry_dwords"
else
    insmod "$candidate"
fi
modprobe nvidia_uvm

printf '%s\n' "$registry_dwords" > "$evidence/registry-dwords.txt"
cat /proc/driver/nvidia/params > "$evidence/nvidia-params.txt"
timeout --kill-after=2s 25s nvidia-smi -L > "$evidence/candidate-nvidia-smi.txt"
timeout --kill-after=2s 25s "$root/cuda_topology" > "$evidence/candidate-cuda.txt"
dmesg > "$evidence/candidate-dmesg.txt"
grep 'AD103_RECONFIG:' "$evidence/candidate-dmesg.txt" | tee "$evidence/reconfig-lines.txt"
cat "$evidence/candidate-cuda.txt"

recover
trap - EXIT
nvidia-smi --query-gpu=name,uuid,driver_version \
    --format=csv,noheader > "$evidence/stock-after.csv"
"$root/cuda_topology" > "$evidence/cuda-after.txt"
cat "$evidence/stock-after.csv"
cat "$evidence/cuda-after.txt"
printf '%s\n' "$evidence"
