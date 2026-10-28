#!/bin/bash
set -Eeuo pipefail

root=/root/rtx4090-unlock
base="$root/baseline"
gpu=/sys/bus/pci/devices/0000:00:07.0
mkdir -p "$base"

test "$(cat "$gpu/vendor")" = 0x10de
test "$(cat "$gpu/device")" = 0x2684
test "$(cat "$gpu/subsystem_vendor")" = 0x196e
test "$(cat "$gpu/subsystem_device")" = 0x13b3

date --utc --iso-8601=seconds > "$base/captured-at-utc.txt"
uname -a > "$base/uname.txt"
cat /etc/os-release > "$base/os-release.txt"
nvidia-smi -q > "$base/nvidia-smi-q.txt"
nvidia-smi --query-gpu=name,uuid,pci.bus_id,pci.device_id,pci.sub_device_id,driver_version,vbios_version,memory.total,power.limit,power.max_limit,clocks.max.sm,clocks.max.memory,compute_cap --format=csv,noheader,nounits > "$base/gpu-identity.csv"
lspci -nnk -s 00:07.0 > "$base/lspci-nnk.txt"
lspci -vvv -s 00:07.0 > "$base/lspci-vvv.txt"
cat "$gpu/reset_method" > "$base/reset-method.txt"
cat /proc/driver/nvidia/version > "$base/nvidia-driver-version.txt"
lsmod > "$base/lsmod.txt"
for module in nvidia nvidia_uvm nvidia_drm nvidia_modeset; do
  modinfo "$module"
done > "$base/modinfo.txt"
for module in nvidia nvidia_uvm nvidia_drm nvidia_modeset; do
  path=$(modinfo -F filename "$module")
  sha256sum "$path"
done > "$base/driver-module-sha256.txt"
dpkg-query -W > "$base/dpkg-packages.txt"
/usr/local/cuda-12.8/bin/nvcc --version > "$base/nvcc-version.txt"
nvidia-smi pmon -c 1 > "$base/gpu-clients.txt"
find "$root" -maxdepth 2 -type f -printf '%P\n' | sort > "$base/file-inventory-before-benchmark.txt"
