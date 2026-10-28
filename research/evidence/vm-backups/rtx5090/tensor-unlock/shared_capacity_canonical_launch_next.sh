#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
runtime=/root/tensor-unlock/cec0-context-throttle
export LD_LIBRARY_PATH="$runtime/compiler/root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export CC="$runtime/compiler/root/usr/bin/clang-15"
export PYTHONPATH="$runtime/tinygrad" DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG
export XDG_CACHE_HOME="$runtime/cache" TMPDIR="$runtime/tmp"
exec "$runtime/.venv/bin/python" shared_capacity_canonical_launch_next.py "${1:?user KiB}" "${2:?QMD carveout encoding}"
