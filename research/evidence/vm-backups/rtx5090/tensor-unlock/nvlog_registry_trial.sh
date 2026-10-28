#!/bin/bash
# One bounded ordinary-module-parameter trial. No probes, firmware changes or raw MMIO.
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/nvlog-registry-trial-1"
guard=tensor-5090-nvlog-registry-guard
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
printf '%s  %s\n' c4ffb9c45b6565b0cd5405b3621747253e9fbca404f3cdbf16cd53488c066826 /lib/modules/6.8.0-59-generic/updates/dkms/nvidia.ko | sha256sum -c -
cat /proc/driver/nvidia/params > "$out/params-before.txt"
dmesg > "$out/dmesg-before.txt"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-before" > "$out/raw-before.log"
systemd-run --unit="$guard" --on-active=120 /bin/bash "$root/recover_stock.sh"
cleanup() {
  set +e
  /bin/bash "$root/recover_stock.sh"
  systemctl stop "$guard.timer"
}
trap cleanup EXIT
systemctl stop nvidia-persistenced.service || true
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
  if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
modprobe nvidia 'NVreg_RegistryDwords=RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=0x00000008'
modprobe nvidia_uvm
timeout -k 3 25 nvidia-smi > "$out/nvidia-smi-overrides.txt"
cat /proc/driver/nvidia/params > "$out/params-overrides.txt"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-overrides-early" > "$out/raw-overrides-early.log"
"$root/precision_cycles_probe" 2 255 1 > "$out/precision-overrides.jsonl"
python3 "$root/query_rates_v2_throttle.py" --bdf 0000:00:07.0 --uuid GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea --driver 580.95.05 --memory-mib 32607 --expect locked > "$out/rates-overrides.txt"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-overrides-postcompute" > "$out/raw-overrides-postcompute.log"
dmesg > "$out/dmesg-overrides.txt"
cleanup
trap - EXIT
cat /proc/driver/nvidia/params > "$out/params-restored.txt"
timeout -k 3 25 nvidia-smi > "$out/nvidia-smi-restored.txt"
"$root/precision_cycles_probe" 2 255 1 > "$out/precision-restored.jsonl"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-restored" > "$out/raw-restored.log"
dmesg > "$out/dmesg-restored.txt"
systemctl show "$guard.timer" -p ActiveState -p SubState > "$out/guard-final.txt"
echo 'Completed one registry consumer logging trial and stock restoration'
