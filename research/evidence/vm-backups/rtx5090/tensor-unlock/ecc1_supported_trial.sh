#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
cleanup() {
    trap - EXIT
    cd /root/tensor-unlock
    bash pmu-unlock/control.sh bootstrap
    python3 pmu-unlock/pmu_ecc1_supported_control_next.py restore
    bash next-step/finish_unlock.sh enable
    python3 pmu-unlock/ecc_status_next.py
    bash next-step/all.sh status
}
python3 pmu-unlock/ecc_status_next.py
trap cleanup EXIT
bash pmu-unlock/control.sh bootstrap
python3 pmu-unlock/pmu_ecc1_supported_control_next.py enable
bash next-step/finish_unlock.sh enable
python3 pmu-unlock/ecc_status_next.py
timeout -k 3 20 ./shared_capacity_cuda_next 99
python3 pmu-unlock/sm_ecc_snapshot_next.py
python3 pmu-unlock/ecc_status_next.py
timeout -k 3 25 ./precision_cycles_probe 4 8191 1
