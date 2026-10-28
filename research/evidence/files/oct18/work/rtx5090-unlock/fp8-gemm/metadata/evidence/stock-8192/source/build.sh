#!/usr/bin/env bash
set -euo pipefail

here=$(cd -- "$(dirname -- "$0")" && pwd)
cutlass_root=${1:-${CUTLASS_ROOT:-}}
build_dir=${BUILD_DIR:-"$here/build"}
nvcc=${NVCC:-nvcc}
cuobjdump=${CUOBJDUMP:-}
if [[ -z "$cuobjdump" ]]; then
  if command -v cuobjdump >/dev/null 2>&1; then cuobjdump=cuobjdump
  else cuobjdump=cuda-cuobjdump; fi
fi
pinned_commit=78e46228a1bfc5c972e2f9a634223af784cd6949

if [[ -z "$cutlass_root" || ! -f "$cutlass_root/include/cute/arch/mma_sm120.hpp" ]]; then
  echo "usage: $0 /path/to/pinned-cutlass" >&2
  exit 1
fi
cutlass_root=$(cd -- "$cutlass_root" && pwd)

mkdir -p "$build_dir/unit-overlay/cute/arch"
build_dir=$(cd -- "$build_dir" && pwd)
commit=$(git -C "$cutlass_root" rev-parse HEAD)
git -C "$cutlass_root" diff --exit-code HEAD -- include tools/util/include >"$build_dir/cutlass-include.diff" || {
  echo "CUTLASS include tree has tracked changes; use a clean checkout" >&2
  exit 1
}
if [[ -n $(git -C "$cutlass_root" ls-files --others --exclude-standard -- include tools/util/include) ]]; then
  echo "CUTLASS include tree has untracked files; use a clean checkout" >&2
  exit 1
fi
if [[ "$commit" != "$pinned_commit" && ${ALLOW_UNPINNED_CUTLASS:-0} != 1 ]]; then
  echo "unexpected CUTLASS commit $commit; expected $pinned_commit" >&2
  exit 1
fi
patch_args=()
if [[ ${ALLOW_UNPINNED_CUTLASS:-0} == 1 ]]; then patch_args+=(--allow-unpinned); fi
python3 "$here/make_unit_overlay.py" \
  "$cutlass_root/include/cute/arch/mma_sm120.hpp" \
  "$build_dir/unit-overlay/cute/arch/mma_sm120.hpp" \
  "${patch_args[@]}" | tee "$build_dir/overlay-generation.txt"
python3 "$here/test_validation.py" -v >"$build_dir/validation-tests.txt" 2>&1

common=(
  -std=c++17 -O3 -lineinfo -arch=sm_120a --expt-relaxed-constexpr
  -I"$cutlass_root/include"
  -I"$cutlass_root/tools/util/include"
  "$here/fp8_gemm.cu"
)

"$nvcc" "${common[@]}" -DFP8_GEMM_MODE='"plain"' -o "$build_dir/fp8_gemm_plain" \
  >"$build_dir/plain-build.stdout.txt" 2>"$build_dir/plain-build.stderr.txt"
"$nvcc" -I"$build_dir/unit-overlay" "${common[@]}" -DFP8_GEMM_MODE='"unit_scale"' \
  -o "$build_dir/fp8_gemm_unit" \
  >"$build_dir/unit-build.stdout.txt" 2>"$build_dir/unit-build.stderr.txt"

"$cuobjdump" --dump-sass "$build_dir/fp8_gemm_plain" >"$build_dir/fp8_gemm_plain.sass"
"$cuobjdump" --dump-sass "$build_dir/fp8_gemm_unit" >"$build_dir/fp8_gemm_unit.sass"
"$cuobjdump" --dump-resource-usage "$build_dir/fp8_gemm_plain" >"$build_dir/fp8_gemm_plain.resources.txt" 2>&1
"$cuobjdump" --dump-resource-usage "$build_dir/fp8_gemm_unit" >"$build_dir/fp8_gemm_unit.resources.txt" 2>&1

python3 "$here/audit_sass.py" "$build_dir/fp8_gemm_plain.sass" \
  "$build_dir/fp8_gemm_unit.sass" >"$build_dir/sass-audit.json"

"$nvcc" --version >"$build_dir/nvcc-version.txt"
"$cuobjdump" --version >"$build_dir/cuobjdump-version.txt" 2>&1
if git -C "$cutlass_root" rev-parse HEAD >"$build_dir/cutlass-commit.txt" 2>/dev/null; then
  git -C "$cutlass_root" status --short >>"$build_dir/cutlass-commit.txt"
fi
sha256sum "$here/fp8_gemm.cu" "$here/make_unit_overlay.py" "$here/build.sh" \
  "$here/audit_sass.py" "$here/run_compare.sh" "$here/summarize.py" \
  "$here/test_validation.py" \
  >"$build_dir/source-SHA256SUMS"
(cd "$build_dir" && sha256sum \
  fp8_gemm_plain fp8_gemm_unit \
  fp8_gemm_plain.sass fp8_gemm_unit.sass \
  fp8_gemm_plain.resources.txt fp8_gemm_unit.resources.txt \
  unit-overlay/cute/arch/mma_sm120.hpp overlay-generation.txt \
  sass-audit.json cutlass-commit.txt cutlass-include.diff validation-tests.txt \
  source-SHA256SUMS >SHA256SUMS)

echo "built $build_dir/fp8_gemm_plain and $build_dir/fp8_gemm_unit"

