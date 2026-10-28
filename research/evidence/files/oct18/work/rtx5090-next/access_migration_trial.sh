#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = -1
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_threshold)" = 256
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
trial_conf=/run/modprobe.d/rtx5090-access-migration-trial.conf
test ! -e "$trial_conf"
mkdir -p /run/modprobe.d
restore_uvm() {
    rm -f "$trial_conf"
    timeout -k 3 15 modprobe -r nvidia_uvm
    modprobe nvidia_uvm
    test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = -1
}
echo 'Default policy'
timeout -k 3 40 ./access_migration_probe_next
trap restore_uvm EXIT
printf '%s\n' 'options nvidia_uvm uvm_perf_access_counter_migration_enable=1' > "$trial_conf"
timeout -k 3 15 modprobe -r nvidia_uvm
modprobe nvidia_uvm
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = 1
echo 'Access-counter migration enabled, threshold unchanged at 256'
timeout -k 3 40 ./access_migration_probe_next
restore_uvm
trap - EXIT
echo 'Default policy with ordinary explicit prefetch as a reference'
timeout -k 3 40 ./access_migration_probe_next prefetch
bash next-step/all.sh status
