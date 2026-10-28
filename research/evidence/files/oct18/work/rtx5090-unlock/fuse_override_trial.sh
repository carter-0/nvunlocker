#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/fuse-gsp-override-trial-1"
guard=tensor-5090-fuse-read-guard
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
printf '%s  %s\n' c4ffb9c45b6565b0cd5405b3621747253e9fbca404f3cdbf16cd53488c066826 /lib/modules/6.8.0-59-generic/updates/dkms/nvidia.ko | sha256sum -c -
cat /proc/driver/nvidia/params > "$out/params-before.txt"
cat /proc/sys/kernel/random/boot_id > "$out/boot-id.txt"
dmesg > "$out/dmesg-before.txt"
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
cat /proc/driver/nvidia/params > "$out/params-overrides.txt"
timeout -k 3 90 python3 "$root/fuse_override_sequence.py" "$out/overrides"
dmesg > "$out/dmesg-overrides.txt"
cleanup
trap - EXIT
cat /proc/driver/nvidia/params > "$out/params-restored.txt"
timeout -k 3 25 nvidia-smi > "$out/nvidia-smi-restored.txt"
"$root/precision_cycles_probe" 2 255 1 > "$out/precision-restored.jsonl"
python3 "$root/capture_gsp_nvlog.py" "$out/raw-restored" > "$out/raw-restored.log"
dmesg > "$out/dmesg-restored.txt"
systemctl show "$guard.timer" -p ActiveState -p SubState > "$out/guard-final.txt"
echo 'Completed one held-client GSP FUSE read trial and default restoration'
