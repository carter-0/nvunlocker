#!/usr/bin/env bash
set -euo pipefail

bdf=0000:00:07.0
root=/root/rtx4090-unlock
candidate_root="$root/ad102-candidate"
source_root="$candidate_root/source"
candidate="$source_root/kernel-open/nvidia.ko"
recover="$candidate_root/recover_stock_driver.sh"
evidence="$candidate_root/evidence/first-fire"
mkdir -p "$evidence"

exec > >(tee "$evidence/run.log") 2>&1
stamp() { date -u +'%Y-%m-%dT%H:%M:%SZ'; }
echo "$(stamp) AD102 PLM-only first fire start"

test "$(<"/sys/bus/pci/devices/$bdf/vendor")" = 0x10de
test "$(<"/sys/bus/pci/devices/$bdf/device")" = 0x2684
test "$(<"/sys/bus/pci/devices/$bdf/subsystem_vendor")" = 0x196e
test "$(<"/sys/bus/pci/devices/$bdf/subsystem_device")" = 0x13b3
test "$(git -C "$source_root" rev-parse HEAD)" = 4dbb564094c7a73fe222b9b010d7782638643c65
test "$(sha256sum "$candidate" | awk '{print $1}')" = cc8563c303baf4ff8d08f9d29eba9fec563e568c3cdcba77658516b475bbff91
test "$(modinfo -F version "$candidate")" = 580.159.03
test "$(sha256sum /lib/firmware/nvidia/580.159.03/gsp_ga10x.bin | awk '{print $1}')" = 4b517b1ad30b72c9ae5bf6724def8b817875f5fc62c89e2700c2c4fa2a37e43b
python3 "$candidate_root/validate_ad102_rop.py" "$candidate_root/booter_load_dbg_fuc6.asm" | tee "$evidence/static-rop-validation.txt"

mapfile -t changed < <(git -C "$source_root" diff --name-only)
expected=(
    src/nvidia/generated/g_kernel_gsp_nvoc.h
    src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_tu102.c
    src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c
)
test "${#changed[@]}" = 3
for i in 0 1 2; do test "${changed[$i]}" = "${expected[$i]}"; done
git -C "$source_root" diff --check
if grep -En 'CMP90|Cmp90|cmp90|FEAT_OVR_SM|0x0082381[cC]|0x00823820|0x88888888|selector readback' \
    "$source_root/src/nvidia/generated/g_kernel_gsp_nvoc.h" \
    "$source_root/src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_tu102.c" \
    "$source_root/src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c"; then
    echo 'stale selector or CMP code detected' >&2
    exit 10
fi

nvidia-smi --query-gpu=name,uuid,driver_version,pci.bus_id --format=csv,noheader | tee "$evidence/pre-stock-gpu.txt"
find /lib/modules/"$(uname -r)"/updates/dkms -maxdepth 1 -name 'nvidia*.ko' -type f -print0 \
    | sort -z | xargs -0 sha256sum > "$evidence/stock-module-sha256-before.txt"
cp "$source_root/src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c" "$evidence/kernel_gsp.c"
cp "$candidate_root/ad102-plm-only-580.159.03.patch" "$evidence/"
sha256sum "$candidate" "$candidate_root/ad102-plm-only-580.159.03.patch" \
    /lib/firmware/nvidia/580.159.03/gsp_ga10x.bin > "$evidence/candidate-sha256.txt"

systemctl stop ad102-recovery.timer ad102-recovery.service 2>/dev/null || true
systemctl reset-failed ad102-recovery.service 2>/dev/null || true
systemd-run --unit=ad102-recovery --on-active=90s --timer-property=AccuracySec=1s "$recover"
systemctl status ad102-recovery.timer --no-pager | tee "$evidence/recovery-timer-armed.txt"

systemctl mask --runtime --now nvidia-persistenced.service
if fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset 2>"$evidence/fuser-before-unload.txt"; then
    cat "$evidence/fuser-before-unload.txt" >&2
    echo 'unexpected GPU client remains after persistenced stop' >&2
    exit 11
fi

modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
sleep 1
python3 "$candidate_root/read_ad102_bar0.py" > "$evidence/bar0-pre-candidate.json"
modprobe ecdh_generic
modprobe ecdsa_generic
dmesg --clear > "$evidence/dmesg-pre-candidate.txt" 2>&1 || true

set +e
insmod "$candidate"
insmod_rc=$?
set -e
echo "candidate insmod rc=$insmod_rc"
if [[ $insmod_rc -ne 0 ]]; then
    "$recover"
    exit 12
fi

set +e
timeout --kill-after=5s 30s bash -c \
    'exec -a ad102-plm-open-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print("open-ok", fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "candidate open trigger rc=$trigger_rc"
dmesg > "$evidence/dmesg-candidate.txt"
pkill -KILL -f '^ad102-plm-open-trigger ' 2>/dev/null || true
rmmod nvidia
python3 "$candidate_root/read_ad102_bar0.py" > "$evidence/bar0-post-candidate.json"

set +e
"$recover"
recover_rc=$?
set -e
systemctl stop ad102-recovery.timer 2>/dev/null || true
systemctl reset-failed ad102-recovery.service 2>/dev/null || true

dmesg > "$evidence/dmesg-after-recovery.txt"
nvidia-smi --query-gpu=name,uuid,driver_version,pci.bus_id --format=csv,noheader | tee "$evidence/post-stock-gpu.txt"
find /lib/modules/"$(uname -r)"/updates/dkms -maxdepth 1 -name 'nvidia*.ko' -type f -print0 \
    | sort -z | xargs -0 sha256sum > "$evidence/stock-module-sha256-after.txt"
diff -u "$evidence/stock-module-sha256-before.txt" "$evidence/stock-module-sha256-after.txt"

if [[ $recover_rc -ne 0 ]]; then
    echo "stock recovery failed rc=$recover_rc" >&2
    exit 13
fi
if ! grep -Fq 'AD102: FEAT_OVR_PLM opened (0xffffffff); selectors untouched' "$evidence/dmesg-candidate.txt"; then
    echo 'PLM-open readback was not observed' >&2
    exit 14
fi
if grep -Eiq 'Xid|fallen off the bus' "$evidence/dmesg-candidate.txt" "$evidence/dmesg-after-recovery.txt"; then
    echo 'GPU fault detected in kernel log' >&2
    exit 15
fi

"$root/query_rates_sm89.py" \
    --bdf 0000:00:07.0 \
    --uuid GPU-147ee936-c7a6-9291-e31b-a100c9b275e5 \
    --driver 575.51.03 \
    --memory-mib 24564 \
    --expect locked \
    --output "$evidence/issue-rates-post-recovery.json"
"$root/precision_cycles_probe_sm89" 8 8191 1 > "$evidence/precision-post-recovery.txt"
echo "$(stamp) PASS: PLM opened; selector registers untouched; stock 575.51.03 recovered"
