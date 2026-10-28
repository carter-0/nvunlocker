#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <sm_89|sm_120> [output-directory]" >&2
  exit 1
}

[[ $# -ge 1 && $# -le 2 ]] || usage
arch=$1
case "$arch" in
  sm_89|sm_120) ;;
  *) usage ;;
esac

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output_dir=${2:-"$script_dir/build/$arch"}
cuda_root=${CUDA_ROOT:-/usr/local/cuda}
nvcc="$cuda_root/bin/nvcc"
cuobjdump="$cuda_root/bin/cuobjdump"

[[ -x "$nvcc" ]] || { echo "nvcc not found at $nvcc" >&2; exit 2; }
[[ -x "$cuobjdump" ]] || { echo "cuobjdump not found at $cuobjdump" >&2; exit 2; }
mkdir -p -- "$output_dir"

"$nvcc" --version > "$output_dir/nvcc-version.txt"
"$cuobjdump" --version > "$output_dir/cuobjdump-version.txt" 2>&1 || true

"$nvcc" -std=c++17 -O3 -lineinfo -arch="$arch" -Xptxas=-v \
  "$script_dir/precision_cycles_probe.cu" -o "$output_dir/precision_cycles_probe" \
  > "$output_dir/precision-build.stdout.txt" 2> "$output_dir/precision-build.stderr.txt"

"$nvcc" -std=c++17 -O3 -lineinfo -arch="$arch" -Xptxas=-v \
  "$script_dir/correctness_sustained.cu" -lcublas -o "$output_dir/correctness_sustained" \
  > "$output_dir/correctness-build.stdout.txt" 2> "$output_dir/correctness-build.stderr.txt"

"$cuobjdump" --dump-sass "$output_dir/precision_cycles_probe" > "$output_dir/precision_cycles_probe.sass"
"$cuobjdump" --dump-resource-usage "$output_dir/precision_cycles_probe" > "$output_dir/precision_cycles_probe.resources.txt"
"$cuobjdump" --dump-ptx "$output_dir/precision_cycles_probe" > "$output_dir/precision_cycles_probe.ptx.txt"
"$cuobjdump" --dump-sass "$output_dir/correctness_sustained" > "$output_dir/correctness_sustained.sass"
"$cuobjdump" --dump-resource-usage "$output_dir/correctness_sustained" > "$output_dir/correctness_sustained.resources.txt"
grep -E 'HMMA|MMA' "$output_dir/precision_cycles_probe.sass" > "$output_dir/precision_cycles_probe.mma-sass-lines.txt"

ldd "$output_dir/precision_cycles_probe" > "$output_dir/precision_cycles_probe.ldd.txt"
ldd "$output_dir/correctness_sustained" > "$output_dir/correctness_sustained.ldd.txt"

(
  cd -- "$output_dir"
  sha256sum precision_cycles_probe correctness_sustained > BINARY_SHA256SUMS
)
sha256sum "$script_dir/precision_cycles_probe.cu" "$script_dir/correctness_sustained.cu" \
  > "$output_dir/SOURCE_SHA256SUMS"

cat > "$output_dir/build-metadata.txt" <<EOF
architecture=$arch
cuda_root=$cuda_root
build_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
hostname=$(hostname)
kernel=$(uname -srmo)
precision_command=$nvcc -std=c++17 -O3 -lineinfo -arch=$arch -Xptxas=-v precision_cycles_probe.cu -o precision_cycles_probe
correctness_command=$nvcc -std=c++17 -O3 -lineinfo -arch=$arch -Xptxas=-v correctness_sustained.cu -lcublas -o correctness_sustained
EOF

echo "Built $arch validation binaries in $output_dir"
cat "$output_dir/BINARY_SHA256SUMS"
echo "Review precision_cycles_probe.mma-sass-lines.txt before treating measurements as evidence."
