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
python3 trace_lmr_boot.py 6 > lmr-driver-reload-trace.jsonl &
trace_pid=$!
sleep 0.2
modprobe nvidia
systemctl start nvidia-persistenced
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
wait "$trace_pid"
python3 - <<'PY'
import json
for line in open('lmr-driver-reload-trace.jsonl'):
    row=json.loads(line)
    if row.get('name') not in ('pmu_msg_head',):
        print(line.rstrip())
PY
