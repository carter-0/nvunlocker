#!/usr/bin/env bash
set -u

host=gpu-host-025.invalid
port=40887
module=/root/ad102-topology/source-580.95.05/kernel-open/nvidia.ko

wait_for_ssh() {
    local attempt
    for attempt in $(seq 1 30); do
        if ssh -o ConnectTimeout=4 -o BatchMode=yes -p "$port" root@"$host" \
            'uptime -s' 2>/dev/null; then
            return 0
        fi
        sleep 4
    done
    return 1
}

reboot_vm() {
    ssh -o ConnectTimeout=8 -p "$port" root@"$host" \
        'nohup sh -c "sleep 1; reboot" >/dev/null 2>&1 &' >/dev/null 2>&1 || true
    sleep 6
    wait_for_ssh
}

scan_batch() {
    local first=$1
    local last=$2

    ssh -o ConnectTimeout=8 -p "$port" root@"$host" bash -s -- "$first" "$last" "$module" <<'REMOTE'
set +e
first=$1
last=$2
module=$3
systemctl stop nvidia-persistenced.service >/dev/null 2>&1
systemctl mask --runtime nvidia-persistenced.service >/dev/null 2>&1

for tok in $(seq "$first" "$last"); do
    printf 'trying %3d 0x%02x\n' "$tok" "$tok"
    pkill -9 nvidia-smi >/dev/null 2>&1
    fuser -k /dev/nvidia0 /dev/nvidiactl /dev/nvidia-uvm /dev/nvidia-modeset \
        >/dev/null 2>&1
    for pass in 1 2 3; do
        rmmod nvidia_drm >/dev/null 2>&1
        rmmod nvidia_modeset >/dev/null 2>&1
        rmmod nvidia_uvm >/dev/null 2>&1
        rmmod nvidia_peermem >/dev/null 2>&1
    done
    rmmod nvidia >/dev/null 2>&1
    echo 1 >/sys/bus/pci/devices/0000:00:07.0/reset || exit 20
    dmesg -C
    insmod "$module" NVreg_RegistryDwords="Ad102MutexToken=$tok" || exit 21
    timeout 1 nvidia-smi -L >/dev/null 2>&1
    out=$(dmesg | grep -E \
        'AD102_MUTEX_TOKEN|AD102_PASS WPR|AD102_WPR_FIRST|Booter failed|Timeout waiting for Falcon')
    if printf '%s\n' "$out" | grep -q 'error code: 0x35'; then
        printf 'miss   %3d 0x%02x\n' "$tok" "$tok"
    elif printf '%s\n' "$out" | grep -q 'AD102_PASS WPR'; then
        printf 'FOUND  %3d 0x%02x\n%s\n' "$tok" "$tok" "$out"
        exit 10
    else
        printf 'INCONCLUSIVE %3d 0x%02x\n%s\n' "$tok" "$tok" "$out"
        exit 22
    fi
done
REMOTE
}

scan_range() {
    local first=$1
    local last=$2
    local batch_first batch_last rc
    batch_first=$first
    while (( batch_first <= last )); do
        batch_last=$((batch_first + 2))
        if (( batch_last > last )); then
            batch_last=$last
        fi
        set +e
        scan_batch "$batch_first" "$batch_last"
        rc=$?
        set -e
        if (( rc == 10 )); then
            exit 0
        fi
        if (( rc != 0 )); then
            echo "batch_failed first=$batch_first last=$batch_last rc=$rc"
            exit "$rc"
        fi
        echo "reboot_after $batch_first-$batch_last"
        reboot_vm || { echo "reboot_recovery_failed"; exit 30; }
        batch_first=$((batch_last + 1))
    done
}

set -e
if (( $# == 2 )); then
    scan_range "$1" "$2"
else
    scan_range 150 254
    scan_range 1 127
fi
echo 'NO_TOKEN_MATCH'
