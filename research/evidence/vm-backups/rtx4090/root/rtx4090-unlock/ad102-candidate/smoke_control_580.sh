#!/usr/bin/env bash
set -euo pipefail

bdf=0000:00:07.0
root=/root/rtx4090-unlock
candidate_root="$root/ad102-candidate"
control="$candidate_root/source-stock/kernel-open/nvidia.ko"
recover="$candidate_root/recover_stock_driver.sh"
evidence="$candidate_root/evidence/control-580-smoke"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

test "$(<"/sys/bus/pci/devices/$bdf/vendor")" = 0x10de
test "$(<"/sys/bus/pci/devices/$bdf/device")" = 0x2684
test "$(<"/sys/bus/pci/devices/$bdf/subsystem_vendor")" = 0x196e
test "$(<"/sys/bus/pci/devices/$bdf/subsystem_device")" = 0x13b3
test "$(sha256sum "$control" | awk '{print $1}')" = 9409dfdf08072bd169e2ad0c3434a85c653d1c87dd3353353e7c71cffecd41b2
test "$(modinfo -F version "$control")" = 580.159.03

systemctl stop ad102-recovery.timer ad102-recovery.service 2>/dev/null || true
systemctl reset-failed ad102-recovery.service 2>/dev/null || true
systemd-run --unit=ad102-recovery --on-active=90s --timer-property=AccuracySec=1s "$recover"
systemctl mask --runtime --now nvidia-persistenced.service
if fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset 2>"$evidence/fuser-before-unload.txt"; then
    cat "$evidence/fuser-before-unload.txt" >&2
    exit 20
fi

modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
sleep 1
python3 "$candidate_root/read_ad102_bar0.py" > "$evidence/bar0-pre-control.json"
modprobe ecdh_generic
modprobe ecdsa_generic
dmesg --clear > "$evidence/dmesg-pre-control.txt" 2>&1 || true
insmod "$control"
timeout --kill-after=5s 30s bash -c \
    'exec -a ad102-plm-open-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print("control-open-ok", fd); os.close(fd)'\'''
dmesg > "$evidence/dmesg-control.txt"
rmmod nvidia
python3 "$candidate_root/read_ad102_bar0.py" > "$evidence/bar0-post-control.json"

set +e
"$recover"
recover_rc=$?
set -e
systemctl stop ad102-recovery.timer 2>/dev/null || true
systemctl reset-failed ad102-recovery.service 2>/dev/null || true
test "$recover_rc" = 0
nvidia-smi --query-gpu=name,uuid,driver_version,pci.bus_id --format=csv,noheader | tee "$evidence/post-stock-gpu.txt"

if grep -Fq 'AD102: FEAT_OVR_PLM' "$evidence/dmesg-control.txt"; then
    echo 'control unexpectedly contains candidate path' >&2
    exit 21
fi
if grep -Eiq 'Xid|fallen off the bus' "$evidence/dmesg-control.txt"; then
    echo 'control initialization logged a GPU fault' >&2
    exit 22
fi
echo 'PASS: unmodified 580.159.03 module initialized; stock 575.51.03 recovered'
