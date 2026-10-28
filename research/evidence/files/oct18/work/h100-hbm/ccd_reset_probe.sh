#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm

restore() {
    echo 'restoring CCD=0 and stock GPU state'
    timeout 20 python3 fsp_ccd_probe.py --query ccd-set-0 --channel 2 || true
    timeout 75 bash run_preinit_probe.sh || true
    nvidia-smi --query-gpu=name,memory.total,ecc.errors.uncorrected.volatile.total --format=csv,noheader || true
}
trap restore EXIT

timeout 20 python3 fsp_ccd_probe.py --query ccd-set-1 --channel 2
timeout 75 bash run_preinit_probe.sh
timeout 20 python3 fsp_ccd_probe.py --query ccd-read --channel 2
nvidia-smi --query-gpu=name,memory.total,ecc.errors.uncorrected.volatile.total --format=csv,noheader
