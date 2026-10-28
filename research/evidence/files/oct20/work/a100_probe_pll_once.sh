#!/usr/bin/env bash
set -euo pipefail

expected_uuid=GPU-fee1c896-51e9-b8da-033c-891168d1683b
bdf=0000:01:00.0
probe=/home/Ubuntu/a100-boot-probe-src/kernel-open/nvidia.ko
log=/home/Ubuntu/a100-boot-probe.log

exec > >(tee -a "$log") 2>&1
date -u
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader | tr -d ' ')" = "$expected_uuid"
test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x20b2
test "$(modinfo -F version "$probe")" = 580.126.09

restore() {
    rc=$?
    trap - EXIT
    echo "A100_BOOT_PROBE: restoring stock driver (probe exit $rc)"
    timeout 40 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia_peermem nvidia || true
    if ! lsmod | grep -q '^nvidia '; then
        timeout 20 sh -c "echo 1 > /sys/bus/pci/devices/$bdf/reset" || true
        timeout 40 modprobe nvidia || true
    fi
    systemctl start nvidia-persistenced || true
    timeout 40 nvidia-smi --query-gpu=name,memory.total,ecc.errors.uncorrected.volatile.total --format=csv,noheader || true
    echo "A100_BOOT_PROBE: restore attempt finished"
    exit "$rc"
}
trap restore EXIT

systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia_peermem nvidia
test ! -e /sys/module/nvidia
modprobe ecc
insmod "$probe"
timeout 40 nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
timeout 20 python3 /home/Ubuntu/a100_i1500_control_probe.py --fbpa 14
dmesg | grep 'A100_BOOT_PROBE:' | tail -15
