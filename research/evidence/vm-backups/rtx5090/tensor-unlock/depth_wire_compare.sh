#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
restore_needed=0
restore_baseline() {
    if (( restore_needed )); then
        bash pmu-unlock/control.sh bootstrap
        (cd pmu-unlock && python3 pmu_graphics_control_next.py field0)
        bash next-step/finish_unlock.sh enable
        restore_needed=0
    fi
}
trap restore_baseline EXIT
restore_needed=1
bash pmu-unlock/control.sh bootstrap
(cd pmu-unlock && python3 pmu_graphics_control_next.py both)
bash next-step/finish_unlock.sh enable
PROBE_STATE=both-reinitialized python3 depth_wire_frontier.py > /tmp/next-depth-wire-both.jsonl
cat /tmp/next-depth-wire-both.jsonl
restore_baseline
PROBE_STATE=field0-after python3 depth_wire_frontier.py > /tmp/next-depth-wire-after.jsonl
cat /tmp/next-depth-wire-after.jsonl
bash next-step/all.sh status
