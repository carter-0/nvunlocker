#!/bin/bash
# Read-only observations and the previously validated stock CUDA sentinel.
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/post-user-reboot-1"
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
date -Is > "$out/time.txt"
cat /proc/sys/kernel/random/boot_id > "$out/kernel-boot-id.txt"
cat /proc/uptime > "$out/uptime.txt"
uname -a > "$out/uname.txt"
journalctl --list-boots --no-pager > "$out/journal-boots.txt" || true
timeout -k 3 25 nvidia-smi --query-gpu=uuid,name,driver_version,vbios_version,memory.total --format=csv,noheader > "$out/identity.txt"
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
cat /proc/driver/nvidia/params > "$out/params.txt"
grep -Fx 'RegistryDwords: ""' "$out/params.txt"
grep -Fx 'RegistryDwordsPerDevice: ""' "$out/params.txt"
python3 "$root/vbios-comparison/mailbox_snapshot.py" > "$out/status-before.json"
dmesg > "$out/dmesg-before.txt"
timeout -k 3 45 "$root/precision_cycles_probe" 2 255 1 > "$out/precision.jsonl"
python3 "$root/query_rates_v2_throttle.py" --bdf 0000:00:07.0 --uuid GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea --driver 580.95.05 --memory-mib 32607 --expect locked > "$out/rates.txt"
python3 "$root/vbios-comparison/mailbox_snapshot.py" > "$out/status-after.json"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-nvlog" > "$out/raw-nvlog.log"
dmesg > "$out/dmesg-after.txt"
echo 'Completed post-user-reboot read-only baseline'
