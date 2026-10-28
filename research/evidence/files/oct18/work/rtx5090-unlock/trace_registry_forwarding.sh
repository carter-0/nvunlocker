#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/registry-forward-trace-1"
tr=/sys/kernel/tracing
inst="$tr/instances/tensor5090_registry"
module=/lib/modules/6.8.0-59-generic/updates/dkms/nvidia.ko
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
printf '%s  %s\n' c4ffb9c45b6565b0cd5405b3621747253e9fbca404f3cdbf16cd53488c066826 "$module" | sha256sum -c -
objdump -d -M intel --disassemble=regCopyEntriesToPackedBuffer "$module" > "$out/pack-disassembly.txt"
objdump -d -M intel --disassemble=rpcSetRegistry_v17_00 "$module" > "$out/rpc-disassembly.txt"
cat /proc/driver/nvidia/params > "$out/params-before.txt"
cp "$tr/kprobe_events" "$out/kprobe-events-before.txt"
if grep -q tensor5090_registry "$tr/kprobe_events" || [ -e "$inst" ]; then echo existing-test-trace-refused; exit 2; fi
systemd-run --unit=tensor-5090-registry-trace-guard --on-active=120 /bin/bash "$root/recover_stock.sh"
cleanup() {
 set +e
 [ -e "$inst/tracing_on" ] && echo 0 > "$inst/tracing_on"
 [ -e "$inst/events/tensor5090_registry/enable" ] && echo 0 > "$inst/events/tensor5090_registry/enable"
 echo '-:tensor5090_registry/pack' >> "$tr/kprobe_events"
 echo '-:tensor5090_registry/queue' >> "$tr/kprobe_events"
 [ -d "$inst" ] && rmdir "$inst"
 /bin/bash "$root/recover_stock.sh"
 systemctl stop tensor-5090-registry-trace-guard.timer
}
trap cleanup EXIT
printf '%s\n' 'p:tensor5090_registry/pack nvidia:regCopyEntriesToPackedBuffer+0x18f name=+0(+0(%bx)):string wire_value=+16(%r8):x32 wire_type=+12(%r8):u8 wire_length=+20(%r8):u32 entry_index=%r13:u32 total_entries=+4(%r12):u32' >> "$tr/kprobe_events"
printf '%s\n' 'r:tensor5090_registry/queue nvidia:rpcSetRegistry_v17_00 status=$retval:x32' >> "$tr/kprobe_events"
mkdir "$inst"
printf '%s\n' 'name == "RMOverrideSmSpeedSelect" || name == "RMOverrideSmSpeedSelect1"' > "$inst/events/tensor5090_registry/pack/filter"
echo 1 > "$inst/events/tensor5090_registry/enable"
echo 1 > "$inst/tracing_on"
cat "$inst/events/tensor5090_registry/pack/format" > "$out/pack-format.txt"
cat "$inst/events/tensor5090_registry/pack/filter" > "$out/pack-filter.txt"
cp "$tr/kprobe_events" "$out/kprobe-events-active.txt"
systemctl stop nvidia-persistenced.service || true
for mod in nvidia_uvm nvidia_drm nvidia_modeset nvidia; do
 if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
# The tracepoint registers by module:symbol and remains defined while module is unloaded.
modprobe nvidia 'NVreg_RegistryDwords=RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=0x00000008'
modprobe nvidia_uvm
timeout -k 3 25 nvidia-smi > "$out/nvidia-smi-overrides.txt"
cat /proc/driver/nvidia/params > "$out/params-overrides.txt"
"$root/precision_cycles_probe" 2 255 1 > "$out/precision-overrides.jsonl"
python3 "$root/query_rates_v2_throttle.py" --bdf 0000:00:07.0 --uuid GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea --driver 580.95.05 --memory-mib 32607 --expect locked > "$out/rates-overrides.txt"
echo 0 > "$inst/tracing_on"
cat "$inst/trace" > "$out/trace.txt"
cat "$tr/kprobe_profile" > "$out/kprobe-profile.txt"
cat "$out/trace.txt"
# Cleanup removes probes first, restores defaults, and performs the already-tested FLR recovery.
cleanup
trap - EXIT
cat /proc/driver/nvidia/params > "$out/params-restored.txt"
timeout -k 3 20 nvidia-smi > "$out/nvidia-smi-restored.txt"
"$root/precision_cycles_probe" 2 255 1 > "$out/precision-restored.jsonl"
cp "$tr/kprobe_events" "$out/kprobe-events-after.txt"
dmesg > "$out/dmesg-after.txt"
echo 'Completed host-forwarding trace and default-driver restoration'
