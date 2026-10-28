#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm

restore() {
    nvidia-smi mig -dgi -i 0 || true
    nvidia-smi -i 0 -mig 0 || true
    nvidia-smi --query-gpu=mig.mode.current,memory.total --format=csv,noheader || true
}
trap restore EXIT

test "$(nvidia-smi --query-gpu=mig.mode.current --format=csv,noheader | tr -d '\r')" = Disabled
nvidia-smi -i 0 -mig 1
python3 trace_lmr_boot.py 8 > mig-instance-trace.jsonl &
trace_pid=$!
sleep 0.2
nvidia-smi mig -cgi 19 -i 0
nvidia-smi mig -lgi -i 0
wait "$trace_pid"
python3 - <<'PY'
import json
keep={'fbpa_geometry_plm','fuse_gate_plm','fuse_override_gate',
      'lmr','secure_scratch_12','fsp_boot','fbio_mask',
      'gsp_mailbox0','fbfalcon_cpuctl'}
for line in open('mig-instance-trace.jsonl'):
    row=json.loads(line)
    if row.get('name') in keep or 'trace_complete' in row:
        print(line.rstrip())
PY
