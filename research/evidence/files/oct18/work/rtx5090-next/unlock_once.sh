#!/bin/bash
# Requires the previously validated package in /root/tensor-unlock/pmu-unlock.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
bash /root/tensor-unlock/pmu-unlock/control.sh bootstrap
bash /root/tensor-unlock/pmu-unlock/control.sh enable
bash "$here/finish_unlock.sh"
