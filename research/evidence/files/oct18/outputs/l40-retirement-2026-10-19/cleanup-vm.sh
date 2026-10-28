#!/bin/bash
set -Eeuo pipefail
# Explicit experiment paths, all preserved in vm-experiments.tgz locally.
rm -rf -- /opt/l40-unlock /opt/l40-power-unlock \
 /tmp/l40-clock-retry /tmp/l40-fast-jit-cache /tmp/l40-final-scripts \
 /tmp/l40-frontier /tmp/l40-micro-rerun /tmp/l40-package-final-v2 \
 /tmp/l40-package-fresh-check /tmp/l40-unlock /tmp/l40-unlocked-jit-1002 \
 /tmp/l40-validation /tmp/nvml_offsets.py /tmp/precision_cycles_probe \
 /tmp/try_power.py /tmp/working-unlock-save.tgz /tmp/l40-retirement-backup.tgz \
 /tmp/l40-restore-stock.sh /tmp/l40-close-mask.sh /tmp/l40-close-mask.log \
 /tmp/l40-close-mask-nvidia.ko
# Remove only CUDA compiler/library packages added during this session.
apt-get purge -y cuda-nvcc-12-2 libcublas-dev-12-2 cuda-cudart-dev-12-2 \
 cuda-driver-dev-12-2 cuda-cccl-12-2 cuda-nvvm-12-2 libcublas-12-2 \
 cuda-cudart-12-2 cuda-crt-12-2 cuda-toolkit-12-2-config-common \
 cuda-toolkit-12-config-common cuda-toolkit-config-common
