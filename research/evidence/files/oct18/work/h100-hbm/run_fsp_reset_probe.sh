#!/bin/bash
set -uo pipefail
cd /home/Ubuntu/h100-hbm

restore() {
    timeout 75 bash run_preinit_probe.sh || true
}
trap restore EXIT

python3 trace_lmr_boot.py 6 > fsp-reset-trace.jsonl &
trace_pid=$!
sleep 0.2
timeout 10 python3 fsp_read_probe.py --query reset-zero --channel 2
request_status=$?
wait "$trace_pid"
echo "reset request status: $request_status"
cat fsp-reset-trace.jsonl
timeout 10 nvidia-smi --query-gpu=name,memory.total --format=csv,noheader || true
