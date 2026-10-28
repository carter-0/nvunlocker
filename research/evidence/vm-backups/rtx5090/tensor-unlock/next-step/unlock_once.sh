#!/bin/bash
# Requires the previously validated package in /root/tensor-unlock/pmu-unlock.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
bash "$here/manage.sh" enable
