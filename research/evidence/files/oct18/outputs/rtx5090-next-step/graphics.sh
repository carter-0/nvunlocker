#!/bin/bash
# Apply the smooth-line field and remove the temporary helper with a stock driver reload.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
mode=${1:-status}
case "$mode" in enable|restore|status) ;; *) echo 'Usage: graphics.sh {enable|restore|status}' >&2; exit 2;; esac
export PYTHONPATH=/root/tensor-unlock/pmu-unlock
cd /root/tensor-unlock/pmu-unlock
state=$(python3 "$here/graphics_state.py" "$mode")
if [ "$mode" = status ]; then printf '%s\n' "$state"; exit 0; fi
if [ "$state" = done ]; then echo 'Requested smooth-line state already active; no driver reload needed.'; exit 0; fi
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
if grep -q '^gdrdrv ' /proc/modules; then
    echo 'Unload gdrdrv before changing state; the NVIDIA driver must reload.' >&2
    exit 1
fi
if [ "$state" = bootstrap ]; then bash control.sh bootstrap; fi
if [ "$state" != cleanup ]; then python3 "$here/graphics_control.py" "$mode"; fi
bash "$here/finish_unlock.sh" enable
test "$(python3 "$here/graphics_state.py" "$mode")" = done
python3 "$here/graphics_state.py" status
