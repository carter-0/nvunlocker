#!/bin/bash
# Enable/restore LTC host register access, then remove the temporary helper.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
mode=${1:-status}
case "$mode" in enable|restore|status) ;; *) echo 'Usage: access.sh {enable|restore|status}' >&2; exit 2;; esac
export PYTHONPATH=/root/tensor-unlock/pmu-unlock
cd /root/tensor-unlock/pmu-unlock
state=$(python3 "$here/access_state.py" "$mode")
if [ "$mode" = status ]; then printf '%s\n' "$state"; exit 0; fi
if [ "$state" = done ]; then echo 'Requested L2 access state already active; no driver reload needed.'; exit 0; fi
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
if grep -q '^gdrdrv ' /proc/modules; then
    echo 'Unload gdrdrv before changing L2 access; a driver reload is required.' >&2
    exit 1
fi
if [ "$state" = bootstrap ]; then bash control.sh bootstrap; fi
trap 'bash "$here/../finish_unlock.sh" enable' EXIT
if [ "$state" != cleanup ]; then python3 "$here/access_control.py" "$mode"; fi
bash "$here/../finish_unlock.sh" enable
trap - EXIT
test "$(python3 "$here/access_state.py" "$mode")" = done
python3 "$here/access_state.py" status
