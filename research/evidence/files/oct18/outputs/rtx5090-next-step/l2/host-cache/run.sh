#!/bin/bash
# Controlled single-device research example, not a general CUDA allocator.
# ForceCached UVM mappings work on stock RTX 5090; no PMU or MMIO writes.
# Both cache-maintenance calls operate on the system cache, not one buffer.
# CPU/GPU ownership must alternate: no concurrent access to the cached buffer.
set -euo pipefail
cd -- "$(dirname -- "$0")"
gcc -O2 -shared -fPIC mapping.c -o libmapping.so -ldl
/usr/local/cuda/bin/nvcc -O3 -arch=sm_120 handoff.cu -o handoff -ldl
printf '%s\n' 'Ordinary mapping, explicit handoff:'
env -u HOST_CACHE_ENABLE LD_PRELOAD="$PWD/libmapping.so" ./handoff
printf '%s\n' 'Cacheable mapping, identical explicit handoff:'
env HOST_CACHE_ENABLE=1 LD_PRELOAD="$PWD/libmapping.so" ./handoff
