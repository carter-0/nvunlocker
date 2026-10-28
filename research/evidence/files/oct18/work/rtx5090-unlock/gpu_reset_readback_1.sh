#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/vbios-comparison/gpu-reset-1"
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/bus/pci/devices/0000:00:07.0/device)" = 0x2b85 ]
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
date -Is
nvidia-smi -q > "$out/nvidia-smi-before.txt"
python3 "$root/vbios-comparison/mailbox_snapshot.py" > "$out/mailboxes-before.json"
modinfo nvidia > "$out/modinfo-before.txt"
dmesg > "$out/dmesg-before.txt"
was_persist=$(systemctl is-active nvidia-persistenced.service || true)
systemd-run --unit=tensor-5090-gpu-reset-guard --on-active=90 /bin/bash "$root/recover_stock.sh"
cleanup() {
  if ! timeout -k 3 10 nvidia-smi >/dev/null 2>&1; then /bin/bash "$root/recover_stock.sh"; fi
  if [ "$was_persist" = active ]; then systemctl start nvidia-persistenced.service || true; fi
  systemctl stop tensor-5090-gpu-reset-guard.timer || true
}
trap cleanup EXIT
if [ "$was_persist" = active ]; then systemctl stop nvidia-persistenced.service; fi
set +e
timeout -k 3 30 nvidia-smi --gpu-reset -i 0 > "$out/gpu-reset.stdout.txt" 2> "$out/gpu-reset.stderr.txt"
reset_status=$?
set -e
printf '%s\n' "$reset_status" > "$out/gpu-reset.exit.txt"
cat "$out/gpu-reset.stdout.txt" "$out/gpu-reset.stderr.txt"
if ! timeout -k 3 20 nvidia-smi -q > "$out/nvidia-smi-after.txt"; then /bin/bash "$root/recover_stock.sh"; fi
python3 "$root/vbios-comparison/mailbox_snapshot.py" > "$out/mailboxes-after.json"
"$root/precision_cycles_probe" 8 2047 3 > "$out/precision-after.jsonl"
python3 "$root/query_rates_v2_throttle.py" --bdf 0000:00:07.0 --uuid GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea --driver 580.95.05 --memory-mib 32607 --expect locked > "$out/rates-after.txt"
dmesg > "$out/dmesg-after.txt"
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
printf 'RESET_API_EXIT=%s; stock precision completed\n' "$reset_status"
