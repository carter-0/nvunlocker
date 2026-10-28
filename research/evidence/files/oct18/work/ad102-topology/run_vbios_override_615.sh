#!/usr/bin/env bash
set -euo pipefail

payload=${1:?usage: run_vbios_override_615.sh PAYLOAD}
bdf=0000:00:07.0
version=615.71.09
root=/root/ad102-topology/driver615
source_tree=$root/open-gpu-$version-vbios
runfile=$root/NVIDIA-Linux-x86_64-$version
firmware_dir=/lib/firmware/nvidia/$version/vbios-override
firmware_name=${bdf}-$(sha256sum "$payload" | cut -c1-16).bin
payload_size=$(stat -c %s "$payload")

mkdir -p "$firmware_dir" "$root/runtime-libs"
cp -f "$payload" "$firmware_dir/$firmware_name"
ln -sfn "$runfile/libcuda.so.$version" "$root/runtime-libs/libcuda.so.1"
ln -sfn "$runfile/libnvidia-ml.so.$version" "$root/runtime-libs/libnvidia-ml.so.1"

systemctl stop nvidia-persistenced.service 2>/dev/null || true
pkill -9 nvidia-persistenced 2>/dev/null || true
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia 2>/dev/null || true
if lsmod | grep -q '^nvidia'; then
    echo 'NVIDIA modules remain loaded' >&2
    lsmod | grep nvidia >&2
    exit 1
fi
echo 1 > /sys/bus/pci/devices/$bdf/reset
dmesg -C

insmod "$source_tree/kernel-open/nvidia.ko" \
    NVreg_RegistryDwords='RmLinuxVbiosOverrideDisable=0' \
    NVreg_RegistryDwordsPerDevice="pci=$bdf;RmLinuxVbiosOverride=2;RmLinuxVbiosOverrideSize=$payload_size" \
    NVreg_RegistryBinaryFilePerDevice="pci=$bdf;RmLinuxVbiosOverrideImage=$version/vbios-override/$firmware_name"
insmod "$source_tree/kernel-open/nvidia-uvm.ko"

"$runfile/nvidia-modprobe" -c 0 -u || true
export LD_LIBRARY_PATH="$root/runtime-libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
"$runfile/nvidia-smi" --query-gpu=name,driver_version,vbios_version --format=csv,noheader
/root/ad102-topology/cuda_topology
dmesg | grep -E 'vbios_override|NVRM|Xid' | tail -100
