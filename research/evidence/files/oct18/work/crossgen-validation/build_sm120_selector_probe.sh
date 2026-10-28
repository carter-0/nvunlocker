#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output_dir=${1:-"$script_dir/build/sm_120a-selector"}
cuda_root=${CUDA_ROOT:-/usr/local/cuda}
nvcc="$cuda_root/bin/nvcc"
cuobjdump="$cuda_root/bin/cuobjdump"

[[ -x "$nvcc" ]] || { echo "nvcc not found at $nvcc" >&2; exit 2; }
[[ -x "$cuobjdump" ]] || { echo "cuobjdump not found at $cuobjdump" >&2; exit 2; }
mkdir -p -- "$output_dir"

"$nvcc" --version > "$output_dir/nvcc-version.txt"
"$cuobjdump" --version > "$output_dir/cuobjdump-version.txt" 2>&1 || true
"$nvcc" -std=c++17 -O3 -lineinfo -arch=sm_120a -Xptxas=-v \
  "$script_dir/sm120_selector_probe.cu" -o "$output_dir/sm120_selector_probe" \
  > "$output_dir/build.stdout.txt" 2> "$output_dir/build.stderr.txt"
"$cuobjdump" --dump-sass "$output_dir/sm120_selector_probe" > "$output_dir/sm120_selector_probe.sass"
"$cuobjdump" --dump-resource-usage "$output_dir/sm120_selector_probe" > "$output_dir/sm120_selector_probe.resources.txt"
"$cuobjdump" --dump-ptx "$output_dir/sm120_selector_probe" > "$output_dir/sm120_selector_probe.ptx.txt"
grep -E 'QMMA|MMA' "$output_dir/sm120_selector_probe.sass" > "$output_dir/sm120_selector_probe.mma-sass-lines.txt"
ldd "$output_dir/sm120_selector_probe" > "$output_dir/sm120_selector_probe.ldd.txt"
sha256sum "$output_dir/sm120_selector_probe" > "$output_dir/BINARY_SHA256SUMS"
sha256sum "$script_dir/sm120_selector_probe.cu" > "$output_dir/SOURCE_SHA256SUMS"
cat > "$output_dir/build-metadata.txt" <<EOF
architecture=sm_120a
cuda_root=$cuda_root
build_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
hostname=$(hostname)
kernel=$(uname -srmo)
command=$nvcc -std=c++17 -O3 -lineinfo -arch=sm_120a -Xptxas=-v sm120_selector_probe.cu -o sm120_selector_probe
EOF

plain_count=$(grep -c 'QMMA\.16832\.F32\.E4M3\.E4M3' "$output_dir/sm120_selector_probe.sass" || true)
scaled_count=$(grep -c 'QMMA\.SF\.16832\.F32\.E4M3\.E4M3\.E8' "$output_dir/sm120_selector_probe.sass" || true)
if [[ "$plain_count" -lt 1 || "$scaled_count" -lt 1 ]]; then
  echo "Expected both plain QMMA and QMMA.SF in SASS; inspect sm120_selector_probe.sass" >&2
  exit 3
fi
printf 'Built SM120a selector diagnostic in %s (plain SASS lines=%s, scaled SASS lines=%s)\n' \
  "$output_dir" "$plain_count" "$scaled_count"
cat "$output_dir/BINARY_SHA256SUMS"

