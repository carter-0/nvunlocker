#!/bin/bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
cd "$here"
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea
test "$(nvidia-smi --query-gpu=driver_version --format=csv,noheader)" = 580.95.05
/usr/local/cuda/bin/nvcc -O2 -std=c++17 -arch=sm_120 -DCOUNTER_TOOLS \
    -I/usr/src/nvidia-580.95.05/nvidia-uvm \
    -I/usr/src/nvidia-580.95.05/common/inc \
    access_migration_probe.cu -o access_counter_probe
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
timeout -k 3 35 ./access_counter_probe observe-shift
echo 'Prefetch only regions reported by hardware events'
timeout -k 3 35 ./access_counter_probe adaptive-shift
restore_uvm
trap - EXIT
echo 'Original UVM settings restored.'
