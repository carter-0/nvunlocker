# SM120 plain-vs-unit-scale FP8 GEMM

This is an end-to-end dense E4M3 x E4M3 -> FP32 CUTLASS GEMM A/B test for
RTX 5090 (`sm_120a`). Both binaries use the same 128x128x128 tile, global-memory
loads, shared-memory mainloop, epilogue, deterministic inputs, and FP32 output.
The unit build changes one CUTLASS instruction wrapper: plain
`QMMA.16832.F32.E4M3.E4M3` becomes
`QMMA.SF.16832.F32.E4M3.E4M3.E8` with exact UE8M0 unit scales in registers.
It does not load scale tensors. This compares instruction families within the
same high-level GEMM; compiler scheduling and register allocation can also change.

The overlay follows the experiment in NVIDIA/CUTLASS issue #3732. It is not an
FP16/BF16 unlock and it does not establish that firmware selectors are changed.
Reported TFLOP/s count dense GEMM work as `2*M*N*K`. CUDA events cover repeated
kernel execution only; allocation, input initialization, transfers, full-output
hashing, and the host reference are excluded and explicitly recorded in the
summary's `claim_scope`.

## Pinned source and build

The patcher pins CUTLASS commit
`78e46228a1bfc5c972e2f9a634223af784cd6949` (2026-10-15 checkout) by the SHA256
of `include/cute/arch/mma_sm120.hpp`,
`4848512808aa9c1c461445ff4b35f5a02f25ce734f81a5994176e0a46e57c37a`.
CUDA 12.8 or newer is required, including `nvcc` and `cuobjdump` (some packages
name the latter `cuda-cuobjdump`). `NVCC` and `CUOBJDUMP` can select absolute
tool paths. The builder also requires the pinned Git commit and a clean include
tree; `ALLOW_UNPINNED_CUTLASS=1` explicitly opts out of the commit/header pin.

```bash
git clone https://github.com/NVIDIA/cutlass.git /root/cutlass
git -C /root/cutlass checkout 78e46228a1bfc5c972e2f9a634223af784cd6949
cd /root/tensor-unlock/crossgen-validation/fp8-gemm
./build.sh /root/cutlass
```

`build.sh` saves both full SASS listings, resource reports, compiler versions,
the generated overlay, binary hashes, nine CPU-only validation controls, and the
CUTLASS commit. It fails unless
the plain image contains the plain QMMA and no unit-scale QMMA, and the unit
image contains only the expected unit-scale QMMA. Both static MMA instruction
counts must match; these static counts are not runtime instruction counts.

## Stock comparison

```bash
cd /root/tensor-unlock/crossgen-validation/fp8-gemm
M=4096 N=4096 K=4096 ITERS=3000 WARMUP=5 ROUNDS=3 \
  ./run_compare.sh ./build ./evidence/stock
```

The runner first executes two 256-cubed correctness cases. Every one of 65,536
FP32 outputs must bit-match an exact host reference and the plain/unit raw files
must be byte-identical. It then repeats ABBA order for three rounds by default
(six timed runs per mode), compares every performance-output bit, computes SHA256 and
FNV-1a hashes, samples clocks/power/utilization, and writes an evidence manifest.
Large performance cases independently check one seeded output per 128x128
output tile against the host reference (1024 elements at 4096x4096), alongside
paired full-output identity. The summarizer also
independently checks file lengths, SHA256 identity, reported reference coverage,
the `2*M*N*K` work count, and the relationship between event duration and TFLOP/s.
It rejects mixed devices/tool versions, truncated runs, or incomplete ABBA rounds.
The runner requires a new evidence directory and checks binary/source manifests
before starting. Event intervals include any gaps between kernel launches;
host Unix timestamps identify those intervals in the 50 ms telemetry.

Inputs are deterministic values from {-1, -0.75, ..., 0.75, 1}. Every product is
an exact multiple of 1/16; even at the maximum permitted K=32768, every partial
sum remains exactly representable in FP32. This permits a bitwise host reference
without a rounding tolerance. These cases establish correctness for this input
family, not arbitrary E4M3 data or special values. The large-case independent
host reference is sampled; every output is compared across both GPU paths.
The default ITERS=30 is a quick
smoke setting; use a longer interval such as ITERS=3000 for useful telemetry.

Use the same binaries, dimensions, seed, and run cadence for a candidate. A
candidate is correct only if its complete output files retain the stock hashes.
Performance evidence should be based on repeated runs with stable telemetry;
this harness reports observed kernel throughput and does not by itself explain
the physical cause of a speed change.

## Documented scope of unit scales

The [NVIDIA PTX ISA](https://docs.nvidia.com/cuda/parallel-thread-execution/#warp-level-matrix-instructions-mma)
defines the SM120 `mma.sync ... kind::mxf8f6f4.block_scale` input formats as
E4M3, E5M2, E3M2, E2M3, and E2M1. FP16/BF16 are absent from that operand-type
set. Its `.scale_vec::1X` qualifier describes scale grouping; numeric 1 instead
comes from scale metadata. UE8M0 byte `0x7f` is exactly 1, so the overlay supplies
`0x7f7f7f7f` for every selectable scale byte. The distinct UE4M3 format encodes
1 as `0x38`. These values are corroborated by
[CUTLASS scale conversions](https://github.com/NVIDIA/cutlass/blob/78e46228a1bfc5c972e2f9a634223af784cd6949/include/cutlass/float8.h)
and its [SM120 instruction wrappers](https://github.com/NVIDIA/cutlass/blob/78e46228a1bfc5c972e2f9a634223af784cd6949/include/cute/arch/mma_sm120.hpp).
Unit scales preserve already-supported low-precision inputs; the documented
interface provides no corresponding FP16/BF16 input encoding. Converting those
inputs to FP8 can change the computation. This conclusion concerns the public
ISA and does not establish undocumented hardware behavior.

