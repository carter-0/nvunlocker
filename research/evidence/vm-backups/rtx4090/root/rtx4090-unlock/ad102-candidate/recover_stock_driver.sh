#!/usr/bin/env bash
set -uo pipefail

bdf=0000:00:07.0
root=/root/rtx4090-unlock
log_dir="$root/ad102-candidate/evidence"
mkdir -p "$log_dir"
log="$log_dir/recovery-latest.log"
exec >"$log" 2>&1

stamp() { date -u +'%Y-%m-%dT%H:%M:%SZ'; }
echo "$(stamp) recovery start"

if [[ $(<"/sys/bus/pci/devices/$bdf/vendor") != 0x10de ||
      $(<"/sys/bus/pci/devices/$bdf/device") != 0x2684 ||
      $(<"/sys/bus/pci/devices/$bdf/subsystem_vendor") != 0x196e ||
      $(<"/sys/bus/pci/devices/$bdf/subsystem_device") != 0x13b3 ]]; then
    echo "identity gate failed" >&2
    exit 2
fi

systemctl stop nvidia-persistenced.service 2>/dev/null || true
pkill -KILL -f '^ad102-plm-open-trigger ' 2>/dev/null || true

for attempt in $(seq 1 15); do
    modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia 2>/dev/null || true
    if ! grep -q '^nvidia' /proc/modules; then
        break
    fi
    echo "$(stamp) unload retry $attempt"
    sleep 1
done

if grep -q '^nvidia' /proc/modules; then
    echo "candidate modules remain loaded" >&2
    grep '^nvidia' /proc/modules >&2
    exit 3
fi

echo 1 > "/sys/bus/pci/devices/$bdf/reset"
sleep 1
modprobe nvidia
modprobe nvidia_modeset
modprobe nvidia_uvm
modprobe nvidia_drm

version=$(modinfo -F version nvidia)
if [[ $version != 575.51.03 ]]; then
    echo "wrong recovered module version: $version" >&2
    exit 4
fi

systemctl unmask --runtime nvidia-persistenced.service 2>/dev/null || true
systemctl start nvidia-persistenced.service
nvidia-smi -L
nvidia-smi --query-gpu=name,uuid,driver_version,pci.bus_id --format=csv,noheader
echo "$(stamp) recovery PASS stock=$version"

