#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
cleanup() {
    trap - EXIT
    cd /root/tensor-unlock
    bash next-step/finish_unlock.sh enable
    bash next-step/all.sh status
}
trap cleanup EXIT
bash pmu-unlock/control.sh bootstrap
cd pmu-unlock
python3 pmu_ecc_bit31_pair10_map_next.py
cd /root/tensor-unlock
