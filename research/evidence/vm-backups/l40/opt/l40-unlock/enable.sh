#!/bin/bash
set -Eeuo pipefail
cd "$(dirname -- "$0")"
test "$(id -u)" = 0
if test "$(python3 scripts/select_l40.py mask)" != 0xffffffff; then bash scripts/bootstrap.sh; fi
# Initialize the normal driver and its management firmware with stock selectors.
# Early full-rate selectors can halt management firmware despite correct CUDA.
bash ./restore.sh
ready=0
for attempt in {1..10}; do
 clock=$(nvidia-smi --query-gpu=clocks.max.sm --format=csv,noheader,nounits)
 if [[ "$clock" =~ ^[0-9]+$ ]]; then ready=1; break; fi
 sleep 0.2
done
test "$ready" = 1
# Apply only after initialization, holding a CUDA context while validating.
if ! python3 scripts/select_l40.py enabled; then
 bash ./restore.sh
 exit 1
fi
