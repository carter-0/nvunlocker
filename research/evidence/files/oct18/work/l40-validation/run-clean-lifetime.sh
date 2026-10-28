#!/usr/bin/env bash
set -euo pipefail
cd /tmp/l40-validation
/usr/local/cuda-12.2/bin/nvcc -ccbin /usr/bin/g++-11 -std=c++17 -O3 -arch=sm_89 clean_lifetime.cu -lcublas -ldl -o clean_lifetime
sudo -n dmesg > clean-lifetime-dmesg-before.txt
set +e
sudo -n env LD_LIBRARY_PATH=/usr/local/cuda-12.2/lib64 ./clean_lifetime 60 > clean-lifetime.jsonl 2> clean-lifetime.err
validation_status=$?
set -e
if test "$validation_status" = 0; then
  /tmp/precision_cycles_probe 8 8191 1 > clean-fresh-context-rates.jsonl
  (cd /tmp/l40-unlock && ./extra_jit) > clean-fresh-context-extra.jsonl
  /tmp/format_sentinels > clean-fresh-context-formats.jsonl
fi
nvidia-smi --query-gpu=name,clocks.max.sm,power.limit,temperature.gpu,ecc.errors.corrected.volatile.total,ecc.errors.uncorrected.volatile.total --format=csv > clean-before-restore-health.csv
sudo -n dmesg > clean-lifetime-dmesg-after.txt
sudo -n bash /opt/l40-unlock/restore.sh > clean-restore.log 2>&1
nvidia-smi --query-gpu=name,clocks.max.sm,power.limit,temperature.gpu --format=csv > clean-final-health.csv
printf 'clean_lifetime_exit=%s\n' "$validation_status"
tail -n 5 clean-lifetime.jsonl
cat clean-lifetime.err clean-before-restore-health.csv clean-final-health.csv
exit "$validation_status"
