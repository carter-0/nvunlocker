#!/usr/bin/env bash
set -Eeuo pipefail
for mod in nvidia nvidia_uvm nvidia_modeset nvidia_drm; do
    path=$(modinfo -n "$mod")
    path=$(readlink -f "$path")
    test -s "$path"
    sha256sum "$path"
done
