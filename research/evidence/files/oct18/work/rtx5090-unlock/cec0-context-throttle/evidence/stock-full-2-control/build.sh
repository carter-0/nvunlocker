#!/bin/bash
set -Eeuo pipefail
cd "$(dirname "$0")"
mkdir -p build
nvcc=/usr/local/cuda-12.8/bin/nvcc
dump=/usr/local/cuda-12.8/bin/cuobjdump
"$nvcc" --version > build/nvcc-version.txt
for spec in h16:0 h32:1 b32:2 t32:3 ffma:4; do
  name=${spec%:*}; mode=${spec#*:}
  "$nvcc" -std=c++17 -O3 -arch=sm_120 -cubin -lineinfo -Xptxas=-v -DMODE="$mode" native_probe.cu -o "build/$name.cubin" > "build/$name-build.log" 2>&1
  "$dump" --dump-sass "build/$name.cubin" > "build/$name.sass"
  "$dump" --dump-resource-usage "build/$name.cubin" > "build/$name.resources"
  "$dump" --dump-elf "build/$name.cubin" > "build/$name.elf.txt"
done
for spec in h16:0 h32:1 b32:2; do
  name=${spec%:*}; mode=${spec#*:}
  "$nvcc" -std=c++17 -O3 -arch=sm_120 -cubin -lineinfo -Xptxas=-v -DSENTINEL=1 -DMODE="$mode" native_probe.cu -o "build/sentinel-$name.cubin" > "build/sentinel-$name-build.log" 2>&1
  "$dump" --dump-sass "build/sentinel-$name.cubin" > "build/sentinel-$name.sass"
  "$dump" --dump-resource-usage "build/sentinel-$name.cubin" > "build/sentinel-$name.resources"
  "$dump" --dump-elf "build/sentinel-$name.cubin" > "build/sentinel-$name.elf.txt"
done
sha256sum native_probe.cu build/*.cubin > build/SHA256SUMS
