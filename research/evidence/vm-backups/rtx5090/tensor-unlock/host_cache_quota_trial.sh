#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
/usr/local/cuda/bin/nvcc -O3 -arch=sm_120 host_cache_quota_probe.cu -o host_cache_quota_probe_next -ldl
restore() {
    trap - EXIT
    bash next-step/l2/access.sh restore
    bash next-step/all.sh status
}
trap restore EXIT
bash next-step/l2/access.sh enable
python3 host_cache_quota_trial.py
