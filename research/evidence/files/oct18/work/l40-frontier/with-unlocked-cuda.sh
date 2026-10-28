#!/bin/bash
# Use a separate JIT cache for kernels compiled with the Tensor overrides active.
set -Eeuo pipefail
export CUDA_CACHE_PATH="/tmp/l40-unlocked-jit-${UID}"
mkdir -p "$CUDA_CACHE_PATH"
exec "$@"
