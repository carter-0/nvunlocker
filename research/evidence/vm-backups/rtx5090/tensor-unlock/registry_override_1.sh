#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out=$root/registry-override-1
base=/sys/bus/pci/devices/0000:00:07.0
mkdir -p "$out"
exec > >(tee -a "$out/lifecycle.log") 2>&1
date -Is
[ "$(cat "$base/device")" = 0x2b85 ]
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ -f "$root/crossgen-validation/evidence/baseline.tsv" ]
systemd-run --unit=tensor-5090-registry-guard-1 --on-active=180 /bin/bash "$root/recover_stock.sh"
finish() {
 /bin/bash "$root/recover_stock.sh"
 systemctl stop tensor-5090-registry-guard-1.timer || true
 cat /proc/driver/nvidia/params > "$out/params-restored.txt" || true
 python3 "$root/read_legacy_hypothesis.py" > "$out/bar-restored.json" || true
 timeout -k 3 30 "$root/crossgen-validation/build/sm_120/precision_cycles_probe" 8 8191 2 > "$out/precision-restored.jsonl" 2> "$out/precision-restored.stderr.txt" || true
 nvidia-smi --query-gpu=name,uuid,driver_version,vbios_version --format=csv > "$out/identity-restored.csv" || true
 dmesg > "$out/dmesg-restored.txt"
 date -Is
}
trap finish EXIT
cat /proc/driver/nvidia/params > "$out/params-before.txt"
nvidia-smi -q > "$out/nvidia-smi-before.txt"
lspci -vvnn -s 00:07.0 > "$out/pci-before.txt"
python3 "$root/read_legacy_hypothesis.py" > "$out/bar-before.json"
systemctl mask --runtime nvidia-persistenced.service
systemctl stop nvidia-persistenced.service
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
 if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
[ ! -L "$base/driver" ]
timeout -k 3 20 sh -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
sleep 2
python3 "$root/read_legacy_hypothesis.py" > "$out/bar-unbound-before.json"
modprobe nvidia 'NVreg_RegistryDwords=RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=0x00000008'
modprobe nvidia_uvm
timeout -k 3 30 nvidia-smi > "$out/nvidia-smi-candidate.txt"
cat /proc/driver/nvidia/params > "$out/params-candidate.txt"
python3 "$root/read_legacy_hypothesis.py" > "$out/bar-candidate.json"
python3 "$root/query_rates_v2_throttle.py" --bdf 0000:00:07.0 --uuid GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea --driver 580.95.05 --memory-mib 32607 --expect locked > "$out/rates-candidate.txt"
nvidia-smi --query-gpu=timestamp,clocks.sm,power.draw,temperature.gpu --format=csv -lms 100 > "$out/clocks-candidate.csv" & sampler=$!
timeout -k 3 30 "$root/crossgen-validation/build/sm_120/precision_cycles_probe" 8 8191 5 > "$out/precision-candidate.jsonl" 2> "$out/precision-candidate.stderr.txt"
kill "$sampler" 2>/dev/null || true
wait "$sampler" 2>/dev/null || true
dmesg > "$out/dmesg-candidate.txt"
echo 'Candidate measurement complete; automatically restoring defaults.'
