#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea
cleanup() {
    trap - EXIT
    cd /root/tensor-unlock
    bash next-step/finish_unlock.sh enable
    bash next-step/all.sh status
}
trap cleanup EXIT
bash pmu-unlock/control.sh bootstrap
cd pmu-unlock
python3 pmu_gpcmmu_memory_probe_next.py
