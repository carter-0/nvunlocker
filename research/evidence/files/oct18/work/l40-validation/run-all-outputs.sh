#!/usr/bin/env bash
set -euo pipefail
cd /tmp/l40-validation
while test -d /proc/32883; do sleep 1; done
sleep 1
mkdir -p sampled-run
cp ./*.jsonl ./*.err ./dmesg-*.txt sampled-run/
sudo -n bash /opt/l40-unlock/restore.sh > restore-before-all-outputs.log 2>&1
sudo -n dmesg > all-outputs-dmesg-before.txt
set +e
sudo -n env LD_LIBRARY_PATH=/usr/local/cuda-12.2/lib64 ./deep_validation_all_outputs 60 > all-outputs.jsonl 2> all-outputs.err
validation_status=$?
set -e
sudo -n dmesg > all-outputs-dmesg-after.txt
sudo -n bash /opt/l40-unlock/restore.sh > restore-after-all-outputs.log 2>&1
nvidia-smi --query-gpu=name,clocks.max.sm,power.limit,temperature.gpu,ecc.errors.corrected.volatile.total,ecc.errors.uncorrected.volatile.total --format=csv > final-health.csv
printf 'all_outputs_validation_exit=%s\n' "$validation_status"
tail -n 4 all-outputs.jsonl
cat all-outputs.err final-health.csv
exit "$validation_status"
