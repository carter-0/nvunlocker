#!/bin/bash
set -Eeuo pipefail
setting=${1:?registry setting}
restore() {
  modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia 2>/dev/null || true
  modprobe nvidia NVreg_RegistryDwords=""
  modprobe nvidia_uvm
  systemctl start nvidia-persistenced 2>/dev/null || true
}
systemctl stop nvidia-persistenced 2>/dev/null || true
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
trap restore EXIT
modprobe nvidia NVreg_RegistryDwords="$setting"
modprobe nvidia_uvm
timeout -k 2 10 nvidia-smi --query-gpu=name,driver_version --format=csv,noheader
cd /root/tensor-unlock/cec0-context-throttle
timeout -k 3 30 env \
 LD_LIBRARY_PATH="$PWD/compiler/root/usr/lib/x86_64-linux-gnu" \
 CC="$PWD/compiler/root/usr/bin/clang-15" \
 PYTHONPATH="$PWD/tinygrad" DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG \
 XDG_CACHE_HOME="$PWD/cache" \
 .venv/bin/python fast_loop.py --cubin variants/wmma.cubin --op-factor 2
