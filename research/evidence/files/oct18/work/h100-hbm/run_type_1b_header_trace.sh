#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
recover() {
    set +e
    bash run_preinit_probe.sh >/tmp/h100-type-1b-recovery.log 2>&1
    rc=$?
    echo "FLR recovery exit=$rc"
    cat /tmp/h100-type-1b-recovery.log
}
trap recover EXIT
python3 trace_lmr_boot.py 5 > type-1b-header-trace.jsonl &
trace_pid=$!
sleep .1
set +e
python3 fsp_read_probe.py --query type-1b-header
query_rc=$?
set -e
echo "type-1b query exit=$query_rc"
wait "$trace_pid"
python3 - <<'PY'
import json
watch={'fbpa_geometry_plm','lmr','secure_scratch_12','fsp_boot','pmu_cmd_head','pmu_error','fbio_mask','fbfalcon_cpuctl'}
events=[]
for line in open('type-1b-header-trace.jsonl'):
 e=json.loads(line)
 if e.get('name') in watch:events.append(e)
print(json.dumps({'trace_events':events,'trace_complete':True}))
PY
