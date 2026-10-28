#!/usr/bin/env bash
set -euo pipefail

expected_uuid=GPU-fee1c896-51e9-b8da-033c-891168d1683b
bdf=0000:01:00.0
log=/home/Ubuntu/a100-post-bus-reset-timeline.log

exec > >(tee -a "$log") 2>&1
date -u
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader | tr -d ' ')" = "$expected_uuid"
test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x20b2
grep -qw bus "/sys/bus/pci/devices/$bdf/reset_method"

restore() {
    rc=$?
    trap - EXIT
    if [[ -e /sys/bus/pci/devices/$bdf/reset_method ]]; then
        echo default > "/sys/bus/pci/devices/$bdf/reset_method" || true
    fi
    echo "A100_RESET_TIMELINE: restoring stock driver (probe exit $rc)"
    timeout 40 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia_peermem nvidia || true
    if ! lsmod | grep -q '^nvidia '; then
        timeout 40 modprobe nvidia || true
    fi
    systemctl start nvidia-persistenced || true
    if ! timeout 40 nvidia-smi --query-gpu=name,memory.total,ecc.errors.corrected.volatile.total,ecc.errors.uncorrected.volatile.total --format=csv,noheader; then
        timeout 40 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia_peermem nvidia || true
        if [[ -e /sys/bus/pci/devices/$bdf/reset_method ]]; then
            echo bus > "/sys/bus/pci/devices/$bdf/reset_method" || true
            timeout 20 sh -c "echo 1 > /sys/bus/pci/devices/$bdf/reset" || true
            echo default > "/sys/bus/pci/devices/$bdf/reset_method" || true
        fi
        timeout 40 modprobe nvidia || true
        timeout 40 nvidia-smi --query-gpu=name,memory.total,ecc.errors.corrected.volatile.total,ecc.errors.uncorrected.volatile.total --format=csv,noheader || true
    fi
    echo "A100_RESET_TIMELINE: restore attempt finished"
    exit "$rc"
}
trap restore EXIT

systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia_peermem nvidia
test ! -e /sys/module/nvidia
echo bus > "/sys/bus/pci/devices/$bdf/reset_method"
test "$(cat /sys/bus/pci/devices/$bdf/reset_method)" = bus
echo "A100_RESET_TIMELINE: reset start $(date -u +%H:%M:%S.%N)"
timeout 20 sh -c "echo 1 > /sys/bus/pci/devices/$bdf/reset"
echo "A100_RESET_TIMELINE: reset returned $(date -u +%H:%M:%S.%N)"
timeout --signal=INT --kill-after=5s 10s python3 /home/Ubuntu/a100_post_reset_timeline.py
