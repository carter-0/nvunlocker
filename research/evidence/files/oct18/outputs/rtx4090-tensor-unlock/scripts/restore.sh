#!/usr/bin/env bash
set -Eeuo pipefail
root=/root/rtx4090-unlock/volatile-selectors
exec >>"$root/recovery.log" 2>&1
date -u +'%Y-%m-%dT%H:%M:%SZ'
if [[ ${AD102_RUN_LOCKED:-0} = 1 ]]; then
    flock -n 8
else
    exec 8>"$root/run.lock"
    flock -w 180 8
    export AD102_RUN_LOCKED=1
fi
if [[ -n ${INVOCATION_ID:-} && $(cat "$root/active-invocation" 2>/dev/null || true) != "$INVOCATION_ID" ]]; then
    echo 'RECOVERY_SKIP: this invocation never owned the GPU operation'
    exit 0
fi
exec 9>"$root/recovery.lock"
flock -w 15 9
base=/sys/bus/pci/devices/0000:00:07.0
test "$(cat "$base/device")" = 0x2684
test "$(cat "$base/subsystem_device")" = 0x13b3
# ExecStopPost also runs after successful in-process cleanup. Avoid a second
# driver teardown when the installed driver and original words already agree.
if [[ $(cat /sys/module/nvidia/version 2>/dev/null || true) = 575.51.03 ]] &&
   python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$root/recovery-entry.json" &&
   python3 "$root/verify_snapshot.py" "$root/recovery-entry.json" stock &&
   timeout -k 3 20 nvidia-smi -L; then
    for mod in nvidia_modeset nvidia_uvm nvidia_drm; do timeout -k 3 20 modprobe "$mod"; done
    systemctl unmask --runtime nvidia-persistenced.service || true
    timeout -k 3 15 systemctl start nvidia-persistenced.service
    python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$root/recovered-state.json"
    python3 "$root/verify_snapshot.py" "$root/recovered-state.json" stock
    timeout -k 3 20 nvidia-smi -L
    echo 'RECOVERY_PASS: already at original words and installed driver'
    exit 0
fi
timeout -k 3 20 systemctl stop nvidia-persistenced.service || true
for attempt in 1 2 3; do
    mods=()
    for mod in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
        if grep -q "^$mod " /proc/modules; then mods+=("$mod"); fi
    done
    if [[ ${#mods[@]} = 0 ]]; then break; fi
    timeout -k 3 15 modprobe -r "${mods[@]}" || echo "Unload attempt $attempt failed; retrying after checking modules"
    if [[ ! -e /sys/module/nvidia ]]; then break; fi
    sleep 1
done
test ! -e /sys/module/nvidia
set +e
python3 "$root/selectors.py" stock
selector_rc=$?
set -e
set +e
timeout -k 3 10 /bin/sh -c 'echo 1 > /sys/bus/pci/devices/0000:00:07.0/reset'
reset_rc=$?
set -e
echo "reset_rc=$reset_rc; attempting installed driver reload"
sleep 1
for mod in nvidia nvidia_modeset nvidia_uvm nvidia_drm; do
    timeout -k 3 20 modprobe "$mod" || echo "Reload failed for $mod; proceeding to final health verification"
done
test "$(cat /sys/module/nvidia/version)" = 575.51.03
systemctl unmask --runtime nvidia-persistenced.service || true
timeout -k 3 15 systemctl start nvidia-persistenced.service
timeout -k 3 20 nvidia-smi --query-gpu=uuid,name,driver_version,vbios_version --format=csv,noheader
python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$root/recovered-state.json"
cat "$root/recovered-state.json"
python3 "$root/verify_snapshot.py" "$root/recovered-state.json" stock
test "$selector_rc" = 0
echo 'RECOVERY_PASS: original volatile selector words and installed driver'
