#!/bin/bash
set -Eeuo pipefail
root=$(cd "$(dirname -- "$0")" && pwd)
source_dir="$root/source-580.126.09"
test ! -e "$source_dir"
mkdir "$source_dir"
curl -fL https://codeload.github.com/NVIDIA/open-gpu-kernel-modules/tar.gz/refs/tags/580.126.09 | tar -xz --strip-components=1 -C "$source_dir"
cd "$source_dir"
test "$(sha256sum src/nvidia/generated/g_bindata_kgspGetBinArchiveBooterLoadUcode_AD102.c | cut -d' ' -f1)" = 26642a3a1fd2490e82e0b71128eb6ae3a930262a19630b25197859ad8d2fbe7b
patch -p1 < "$root/bootstrap-source.patch"
make -j"$(nproc)" modules
cp kernel-open/nvidia.ko "$root/bootstrap-nvidia.ko"
