#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
candidate=${1:-"$here/source-580.159.03"}
official=${2:-"$here/official-580.159.03"}
patch_file="$here/ad102-plm-only-580.159.03.patch"
gsp="$candidate/src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c"
tu102="$candidate/src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_tu102.c"
header="$candidate/src/nvidia/generated/g_kernel_gsp_nvoc.h"

python3 "$here/validate_ad102_rop.py"

test "$(git -C "$official" rev-parse HEAD)" = \
    4dbb564094c7a73fe222b9b010d7782638643c65
grep -Fqx 'NVIDIA_VERSION = 580.159.03' "$candidate/version.mk"
git -C "$official" apply --check "$patch_file"

diff_lines=$(diff -qr --exclude=.git "$official" "$candidate" || true)
test "$(printf '%s\n' "$diff_lines" | sed '/^$/d' | wc -l | tr -d ' ')" = 3
printf '%s\n' "$diff_lines" | grep -Fq 'g_kernel_gsp_nvoc.h'
printf '%s\n' "$diff_lines" | grep -Fq 'kernel_gsp_tu102.c'
printf '%s\n' "$diff_lines" | grep -Fq 'kernel_gsp.c'

grep -Fqx '#define AD102_PCI_DEVICE_ID                  0x2684U' "$gsp"
grep -Fqx '#define AD102_PCI_SUBDEVICE_ID               0x13B3196EU' "$gsp"
grep -Fqx '#define AD102_SIGNATURE_SIZE                 0x0000FA00ULL' "$gsp"
grep -Fqx '#define AD102_SIGNATURE_FILL_DWORD           0x0000019CU' "$gsp"
grep -Fqx '#define AD102_FEAT_OVR_PLM                   0x00823804U' "$gsp"

expected_payload=(
    '0x1100, 0x00000007U'
    '0xf948, 0xffffffffU'
    '0xf950, 0x000021b2U'
    '0xf960, AD102_FEAT_OVR_PLM'
    '0xf968, 0x000033fcU'
    '0xf974, 0x00000000U'
    '0xf97c, 0x0000256fU'
    '0xf980, 0x00007a02U'
    '0xf984, 0x00000000U'
    '0xf98c, 0x00007a02U'
    '0xf990, 0x00000000U'
    '0xf998, 0x000033fcU'
    '0xf9a4, 0x00000000U'
    '0xf9ac, 0x0000302fU'
    '0xf9bc, 0x000021b2U'
    '0xf9cc, 0x00000003U'
    '0xf9d4, 0x000033fcU'
    '0xf9e8, 0x000021c0U'
    '0xf9ec, 0x0000771eU'
)
for word in "${expected_payload[@]}"; do
    grep -Fq "_kgspAd102PutU32(pSignatureVa, $word);" "$gsp"
done
test "$(grep -c '_kgspAd102PutU32(pSignatureVa, 0x' "$gsp")" = 19
test "$(grep -c '_kgspAd102PutU32(pSignatureVa, 0xf960, AD102_FEAT_OVR_PLM);' "$gsp")" = 1

function_body=$(mktemp)
trap 'rm -f "$function_body"' EXIT
sed -n '/^kgspAd102ApplyComputeOverrides$/,/^_kgspCreateSignatureMemdesc$/p' "$gsp" > "$function_body"
test "$(grep -c 'GPU_REG_WR32' "$function_body")" = 4
test "$(grep -c 'GPU_REG_WR32(pGpu, 0x001fa824U' "$function_body")" = 2
test "$(grep -c 'GPU_REG_WR32(pGpu, 0x001fa828U' "$function_body")" = 2
grep -Fq '_kgspAd102RestoreStockSignature(pGpu, pKernelGsp)' "$function_body"
grep -Fq 'AD102: FEAT_OVR_PLM opened (0x%08x); selectors untouched' "$function_body"

if rg -n 'CMP90|Cmp90|cmp90|FEAT_OVR_SM|0x0082381[cC]|0x00823820|0x88888888|selector readback' \
    "$gsp" "$tu102" "$header"; then
    echo 'FAIL: stale CMP/selector material remains' >&2
    exit 1
fi

echo 'PASS: candidate is exact 580.159.03 AD102 PLM-only source; selectors absent'
