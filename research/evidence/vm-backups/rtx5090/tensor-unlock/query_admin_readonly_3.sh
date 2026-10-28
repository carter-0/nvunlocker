#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out=$root/prc-readonly-3
base=/sys/bus/pci/devices/0000:00:07.0
mkdir -p "$out"
exec > >(tee -a "$out/lifecycle.log") 2>&1
date -Is
[ "$(cat "$base/device")" = 0x2b85 ]
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ -f "$root/crossgen-validation/evidence/baseline.tsv" ]
[ -s "$root/gpu-admin-tools/nvidia_gpu_tools.py" ]
[ -s "$root/gb202_prc_readonly.py" ]
systemd-run --unit=tensor-5090-admin-guard-3 --on-active=180 /bin/bash "$root/recover_stock.sh"
finish() {
 /bin/bash "$root/recover_stock.sh"
 systemctl stop tensor-5090-admin-guard-3.timer || true
 nvidia-smi --query-gpu=name,uuid,driver_version,vbios_version --format=csv > "$out/identity-after.csv" || true
 lspci -vvnn -s 00:07.0 > "$out/pci-after.txt"
 dd if="$base/config" of="$out/config-after.bin" bs=4096 count=1 status=none || true
 date -Is
}
trap finish EXIT
nvidia-smi -q > "$out/nvidia-smi-before.txt"
lspci -vvnn -s 00:07.0 > "$out/pci-before.txt"
dd if="$base/config" of="$out/config-before.bin" bs=4096 count=1 status=none || true
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
 if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
[ ! -L "$base/driver" ]
timeout -k 3 20 sh -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
sleep 2
cd "$root/gpu-admin-tools"
timeout -k 3 45 python3 nvidia_gpu_tools.py --devices 0000:00:07.0 --query-prc-knobs --log debug > "$out/official-prc-query.txt" 2>&1 || echo "official query status=$?"
GPU_ADMIN_TOOLS_DIR="$root/gpu-admin-tools" timeout -k 3 45 python3 "$root/gb202_prc_readonly.py" --bdf 0000:00:07.0 --delay-ms 2 > "$out/prc-scan-0-255.jsonl" 2> "$out/prc-scan.stderr.txt" || echo "query-only scan status=$?"
timeout -k 3 20 python3 nvidia_gpu_tools.py --devices 0000:00:07.0 --read-bar0 0x823804 --log debug > "$out/official-bar-read.txt" 2>&1 || echo "official BAR read status=$?"
python3 "$root/read_legacy_hypothesis.py" > "$out/legacy-offset-hypothesis.json"
timeout -k 3 30 python3 nvidia_gpu_tools.py --devices 0000:00:07.0 --debug-dump --log debug > "$out/debug-dump.txt" 2>&1 || echo "debug query status=$?"
dd if="$base/config" of="$out/config-unbound-after-query.bin" bs=4096 count=1 status=none || true
echo 'All requested queries finished; restoring original driver now.'
