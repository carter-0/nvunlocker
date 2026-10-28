#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
recover() {
    set +e
    bash run_preinit_probe.sh >/tmp/h100-ecc-flr-recovery.log 2>&1
    rc=$?
    echo "FLR recovery exit=$rc"
    cat /tmp/h100-ecc-flr-recovery.log
}
trap recover EXIT
mode=$(nvidia-smi --query-gpu=ecc.mode.current,ecc.mode.pending --format=csv,noheader)
test "$mode" = 'Enabled, Enabled'
python3 trace_lmr_boot.py 6 > ecc-same-trace.jsonl &
trace_pid=$!
sleep .1
python3 fsp_read_probe.py --query ecc-same
wait "$trace_pid"
python3 - <<'PY'
import json
watch={'fbpa_geometry_plm','lmr','secure_scratch_12','fsp_boot','pmu_cmd_head','pmu_error','fbio_mask','fbfalcon_cpuctl'}
events=[]
for line in open('ecc-same-trace.jsonl'):
 e=json.loads(line)
 if e.get('name') in watch:events.append(e)
print(json.dumps({'trace_events':events,'trace_complete':True}))
PY
