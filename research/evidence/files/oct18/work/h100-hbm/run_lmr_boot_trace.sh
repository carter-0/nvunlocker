#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm

restore() {
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT

systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
printf '1\n' > /sys/bus/pci/devices/0000:01:00.0/reset
python3 trace_lmr_boot.py > lmr-boot-trace.jsonl &
trace_pid=$!
sleep 0.2
modprobe nvidia
systemctl start nvidia-persistenced
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
wait "$trace_pid"
cat lmr-boot-trace.jsonl
