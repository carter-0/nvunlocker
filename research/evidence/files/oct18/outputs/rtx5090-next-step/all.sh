#!/bin/bash
# Enable/restore tensor, workstation and smooth-line overrides in one lifecycle.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
mode=${1:-status}
case "$mode" in enable|restore|status) ;; *) echo 'Usage: all.sh {enable|restore|status}' >&2; exit 2;; esac
export PYTHONPATH=/root/tensor-unlock/pmu-unlock
cd /root/tensor-unlock/pmu-unlock
state=$(python3 "$here/all_control.py" "$mode")
if [ "$mode" = status ]; then printf '%s\n' "$state"; exit 0; fi
if [ "$state" = done ]; then echo 'All requested overrides already set; no driver reload needed.'; exit 0; fi
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
if grep -q '^gdrdrv ' /proc/modules; then
    echo 'Unload gdrdrv before changing state; the NVIDIA driver must reload.' >&2
    exit 1
fi
if [ "$state" = bootstrap ]; then bash control.sh bootstrap; fi
if [ "$state" != cleanup ]; then python3 "$here/all_control.py" "$mode" --apply; fi
bash "$here/finish_unlock.sh" "$mode"
test "$(python3 "$here/all_control.py" "$mode")" = done
python3 "$here/all_control.py" status
