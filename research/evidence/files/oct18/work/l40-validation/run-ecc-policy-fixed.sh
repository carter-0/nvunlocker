#!/bin/bash
set -Eeuo pipefail
cd /tmp/l40-validation
sudo -n bash /opt/l40-unlock/restore.sh > ecc-policy-pre-restore.log 2>&1
sudo -n systemctl mask --runtime --now nvidia-persistenced.service
for m in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
 if test -d /sys/module/$m; then sudo -n timeout -k 3 15 modprobe -r "$m"; fi
done
sudo -n sh -c 'echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset'
sleep 1
sudo -n insmod /tmp/l40-frontier/ecc-policy-nvidia.ko
set +e
sudo -n timeout -k 3 30 nvidia-smi -L > ecc-policy-init.log 2>&1
initialization_status=$?
if test "$initialization_status" = 0; then
 sudo -n modprobe nvidia_uvm
 sudo -n nvidia-smi -lgc 1200,1200
 sudo -n timeout -k 3 30 env LD_LIBRARY_PATH=/usr/local/cuda-12.2/lib64 ./ecc_policy_bench no-unlock > ecc-policy-disabled.jsonl 2> ecc-policy-disabled.err
 benchmark_status=$?
 if test "$benchmark_status" = 0; then
  sudo -n timeout -k 3 30 env LD_LIBRARY_PATH=/usr/local/cuda-12.2/lib64 ./ecc_policy_bench > ecc-fixed-sram-off-unlocked.jsonl 2> ecc-fixed-sram-off-unlocked.err
  unlocked_status=$?
  printf 'unlocked_status=%s\n' "$unlocked_status"
 fi
 sudo -n nvidia-smi -rgc
else
 benchmark_status=99
fi
set -e
sudo -n dmesg > ecc-policy-dmesg.txt
sudo -n bash /opt/l40-unlock/restore.sh > ecc-policy-post-restore.log 2>&1
printf 'initialization_status=%s benchmark_status=%s\n' "$initialization_status" "$benchmark_status"
cat ecc-policy-init.log
if test -f ecc-policy-disabled.jsonl; then tail -n 8 ecc-policy-disabled.jsonl; fi
if test -f ecc-policy-disabled.err; then cat ecc-policy-disabled.err; fi
nvidia-smi --query-gpu=name,clocks.max.sm,power.limit --format=csv
