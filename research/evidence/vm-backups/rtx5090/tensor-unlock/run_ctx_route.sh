#!/bin/bash
set -eu
cd /root/tensor-unlock
restore() {
  systemctl stop nvidia-persistenced || true
  modprobe -r nvidia_uvm nvidia_drm nvidia_modeset || true
  modprobe -r nvidia || true
  modprobe nvidia
  modprobe nvidia_uvm
  systemctl start nvidia-persistenced
  nvidia-smi -pm 1
  nvidia-smi --query-gpu=name,temperature.gpu --format=csv,noheader
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
modprobe -r nvidia
modprobe ecc
modprobe ecdh_generic
insmod /root/tensor-unlock/nvidia-open-580.95.05/kernel-open/nvidia.ko
modprobe nvidia_uvm
systemctl start nvidia-persistenced
nvidia-smi -pm 1
cd /root/tensor-unlock/cec0-context-throttle
LD_LIBRARY_PATH=$PWD/compiler/root/usr/lib/x86_64-linux-gnu \
CC=$PWD/compiler/root/usr/bin/clang-15 PYTHONPATH=$PWD/tinygrad \
DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG XDG_CACHE_HOME=$PWD/cache \
timeout 30s .venv/bin/python /root/tensor-unlock/ctx_route_run.py --cubin variants/wmma.cubin --op-factor 2
dmesg | grep CTXROUTE | tail -66
