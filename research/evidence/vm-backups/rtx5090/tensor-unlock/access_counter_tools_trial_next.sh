#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = -1
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_enable_builtin_tests)" = 0
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
trial_conf=/run/modprobe.d/rtx5090-access-migration-trial.conf
test ! -e "$trial_conf"
mkdir -p /run/modprobe.d
restore_uvm() {
    rm -f "$trial_conf"
    timeout -k 3 15 modprobe -r nvidia_uvm
    modprobe nvidia_uvm
    test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = -1
    test "$(cat /sys/module/nvidia_uvm/parameters/uvm_enable_builtin_tests)" = 0
}
trap restore_uvm EXIT
printf '%s\n' 'options nvidia_uvm uvm_perf_access_counter_migration_enable=1 uvm_enable_builtin_tests=1' > "$trial_conf"
timeout -k 3 15 modprobe -r nvidia_uvm
modprobe nvidia_uvm
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_perf_access_counter_migration_enable)" = 1
test "$(cat /sys/module/nvidia_uvm/parameters/uvm_enable_builtin_tests)" = 1
echo 'Observe hardware events on our allocation'
timeout -k 3 35 ./access_counter_tools_probe_next "observe${1:+-shift}"
echo 'Prefetch only regions reported by hardware events'
timeout -k 3 35 ./access_counter_tools_probe_next "adaptive${1:+-shift}"
restore_uvm
trap - EXIT
bash next-step/all.sh status
