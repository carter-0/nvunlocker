#!/usr/bin/env bash
set -Eeuo pipefail
# ExecStopPost for the optional, fully validated reapplication service.
root=/root/rtx4090-unlock/volatile-selectors
exec 8>"$root/run.lock"
flock -w 180 8
export AD102_RUN_LOCKED=1
if [[ -n ${INVOCATION_ID:-} && $(cat "$root/active-invocation" 2>/dev/null || true) != "$INVOCATION_ID" ]]; then
    echo 'COMMIT_SKIP: this invocation never owned the GPU operation'
    exit 0
fi
if [[ ${SERVICE_RESULT:-} = success && ${EXIT_CODE:-} = exited && ${EXIT_STATUS:-} = 0 &&
      -n "${INVOCATION_ID:-}" && -f "$root/committed/$INVOCATION_ID.ok" ]]; then
    if [[ $(cat /sys/module/nvidia/version 2>/dev/null || true) = 575.51.03 ]] &&
       [[ $(timeout -k 3 20 nvidia-smi --query-gpu=uuid --format=csv,noheader) = GPU-147ee936-c7a6-9291-e31b-a100c9b275e5 ]] &&
       python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$root/committed/$INVOCATION_ID.post.json" &&
       python3 "$root/verify_snapshot.py" "$root/committed/$INVOCATION_ID.post.json" both; then
        # Restore the normal persistence service without changing validated words.
        for mod in nvidia_modeset nvidia_uvm nvidia_drm; do
            timeout -k 3 20 modprobe "$mod" || exec /bin/bash "$root/restore.sh"
        done
        systemctl unmask --runtime nvidia-persistenced.service || true
        timeout -k 3 15 systemctl start nvidia-persistenced.service || exec /bin/bash "$root/restore.sh"
        if ! python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$root/committed/$INVOCATION_ID.final.json" ||
           ! python3 "$root/verify_snapshot.py" "$root/committed/$INVOCATION_ID.final.json" both ||
           ! timeout -k 3 20 nvidia-smi -L; then
            exec /bin/bash "$root/restore.sh"
        fi
        echo 'COMMIT_PASS: validated session left enabled'
        exit 0
    fi
fi
exec /bin/bash "$root/restore.sh"
