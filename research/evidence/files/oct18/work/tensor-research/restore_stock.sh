#!/bin/bash
# Recovery for this one authorized VM; never modifies firmware or installed modules.
set -u
exec >>/root/tensor-unlock/recovery.log 2>&1
date -Is
gpu=/sys/bus/pci/devices/0000:00:07.0
[[ $(cat "$gpu/vendor") == 0x10de && $(cat "$gpu/device") == 0x2204 ]] || exit 2
systemctl stop nvidia-persistenced.service || true
for module in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
    timeout 15 modprobe -r "$module" || true
done
if ! lsmod | awk '$1=="nvidia" {found=1} END{exit !found}'; then
    printf '\n' > "$gpu/driver_override"
    if [[ -w "$gpu/reset" ]]; then
        timeout 20 sh -c 'printf 1 > /sys/bus/pci/devices/0000:00:07.0/reset' || true
    fi
    modprobe nvidia || true
    modprobe nvidia_uvm || true
fi
timeout 20 nvidia-smi || true
systemctl start nvidia-persistenced.service || true
date -Is
