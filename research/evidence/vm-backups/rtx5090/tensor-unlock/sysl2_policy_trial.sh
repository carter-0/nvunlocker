#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
export PYTHONPATH=/root/tensor-unlock/pmu-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
restore() {
    trap - EXIT
    bash pmu-unlock/control.sh bootstrap
    python3 pmu-unlock/pmu_sysl2_access_control_next.py restore
    bash next-step/finish_unlock.sh enable
    bash next-step/all.sh status
}
trap restore EXIT
bash pmu-unlock/control.sh bootstrap
python3 pmu-unlock/pmu_sysl2_access_control_next.py enable
bash next-step/finish_unlock.sh enable
python3 sysl2_policy_trial.py
