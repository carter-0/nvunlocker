# SM120 Tensor Core ceiling and alternative-encoding audit

## Result

For dense FP16 or BF16 inputs with FP32 accumulation, **1024 FLOP/SM/cycle is
the best supported estimate of the physical SM120 datapath ceiling**.  The
GeForce RTX 5090 exposes approximately 512 FLOP/SM/cycle for that mode.  This
is a GeForce product/mode limit rather than an intrinsic limit of the SM120
Tensor Core: an RTX PRO 6000 Blackwell (also SM120) has measured plain
FP16/FP32 accumulation at essentially the same rate as FP16/FP16 accumulation.

There is no published FP16/BF16 opcode alias comparable to the unit-scale FP8
block-scaled workaround.  The ordinary dense FP16/BF16 instruction with the
largest K dimension on SM120 is `mma.sync.m16n8k16`.  SM120's wider K=32 and
K=64 dense instructions accept FP8/FP6/FP4-family operands, not FP16/BF16.
`tcgen05.mma` is unavailable on consumer Blackwell.  Consequently, preserving
both FP16/BF16 inputs and FP32 accumulation while reaching the physical full
rate still requires changing the rate selector/product policy (or finding an
undocumented encoding), rather than selecting a documented alternative
instruction.

This conclusion deliberately separates three kinds of evidence:

* **Published**: supported PTX shapes/types and NVIDIA's product rates.
* **Derived**: FLOP/SM/cycle and equivalent issue spacing calculated from the
  published shape, SM count, boost clock, and rate.
* **Empirical**: measurements in NVIDIA/CUTLASS issue #3732 and this project's
  direct probes.  PTX does not promise an instruction issue rate.

## Derivation from the RTX 5090 specification

NVIDIA specifies 170 SMs, a 2.407 GHz boost clock, and four fifth-generation
Tensor Cores per SM.  Its dense rates (the first value in each `dense/sparse`
pair) are 419 TFLOP/s FP16/FP16, 209.5 TFLOP/s FP16/FP32, 209.5 TFLOP/s
BF16/FP32, 104.8 TFLOP/s TF32, 838 TFLOP/s FP8/FP16, 419 TFLOP/s FP8/FP32,
and 1676 TFLOP/s FP4/FP32.  The footnote says those rates use boost clock.

The conversion is:

```
FLOP/SM/cycle = published FLOP/s / (170 SM * 2.407e9 cycle/s)
```

The denominator is 409.19 billion SM-cycles/s.  Rounded results:

| RTX 5090 dense mode | Published rate | Published FLOP/SM/cycle | Largest relevant warp MMA | FLOPs per warp instruction | Equivalent aggregate spacing |
|---|---:|---:|---|---:|---:|
| FP16 input, FP16 accumulate | 419 TFLOP/s | 1024 | `m16n8k16` | 4096 | 1 instruction / 4 SM cycles |
| FP16 input, FP32 accumulate | 209.5 TFLOP/s | 512 | `m16n8k16` | 4096 | 1 / 8 cycles |
| BF16 input, FP32 accumulate | 209.5 TFLOP/s | 512 | `m16n8k16` | 4096 | 1 / 8 cycles |
| TF32 input, FP32 accumulate | 104.8 TFLOP/s | 256 | `m16n8k8` | 2048 | 1 / 8 cycles |
| FP8 input, FP16 accumulate | 838 TFLOP/s | 2048 | `m16n8k32` | 8192 | 1 / 4 cycles |
| plain FP8 input, FP32 accumulate | 419 TFLOP/s | 1024 | `m16n8k32` | 8192 | 1 / 8 cycles |
| FP4 input, FP32 accumulate | 1676 TFLOP/s | 4096 | `m16n8k64` | 16384 | 1 / 4 cycles |

Each matrix multiply-add counts as two operations, so a warp instruction has
`2*M*N*K` FLOPs.  “Equivalent aggregate spacing” is just
`instruction FLOPs / FLOP/SM/cycle`; it is not a claim about latency, a single
warp scheduler, or the undocumented internal decomposition across the four
Tensor Cores.

The 2:1 split tracks the accumulator class on GeForce: modes using the
full-rate path are equivalent to one of these warp instructions per four SM
cycles, while the listed FP32-accumulating modes are equivalent to one per
eight.  This project's stock RTX 5090 result—approximately 470 TFLOP/s for
FP16 accumulation and 237 TFLOP/s for FP32 accumulation at its actual clocks—
independently reproduces that ratio.  Absolute application measurements may
exceed boost-clock table values when the card boosts above 2.407 GHz.

## Dense warp-level shapes exposed to SM120

The following is the floating-point shape/type surface relevant to this audit.
The op-count column is semantic work per warp instruction and does not imply
that all shapes issue at the same instruction rate.

| Operand family | Dense shapes | Accumulator/destination modes | FLOPs per instruction | Consequence |
|---|---|---|---:|---|
| FP16 | `m8n8k4` | FP16 or FP32 | 512 | Legacy form; PTX warns that it is optimized for SM70 and may be substantially slower elsewhere. |
| FP16 | `m16n8k8` | FP16 or FP32 | 2048 | Half the work of K=16; not a wider bypass. |
| FP16 | `m16n8k16` | FP16 or FP32 | 4096 | Largest documented dense FP16 form and the validation harness's instruction. |
| BF16 | `m16n8k8`, `m16n8k16` | FP32 | 2048, 4096 | No documented BF16 block-scaled or K=32 dense form. |
| TF32 | `m16n8k4`, `m16n8k8` | FP32 | 1024, 2048 | K=8 is the largest documented dense form. |
| E4M3/E5M2 FP8 | `m16n8k16`, `m16n8k32` | FP16 or FP32 on the PTX 8.7 SM120a forms | 4096, 8192 | K=32 permits twice the FP16 work per instruction because the operands are half the width. |
| E4M3/E5M2/E3M2/E2M3/E2M1 | `kind::f8f6f4.m16n8k32` | FP16 or FP32 | 8192 | Low-precision family only. |
| Block-scaled MXF8/MXF6/MXF4 | `kind::mxf8f6f4.block_scale.m16n8k32` | FP32, UE8M0 scale | 8192 | This is the `QMMA.SF.16832...` alternative used by the FP8 workaround. |
| Block-scaled MXF4 | `kind::mxf4.block_scale.m16n8k64` | FP32, UE8M0 scale | 16384 | Low-precision E2M1 input only. |

For completeness, the arithmetic equivalents at the two observed aggregate
cadences are below.  These are useful when reading a `clock64` result, but only
the bold rows have direct product-rate or cross-SKU evidence for that cadence.
Smaller legacy shapes can have a different instruction throughput; their
entries are conditional calculations, not a performance promise.

| Dense shape | FLOPs/instruction | If one instruction / 4 SM cycles | If one / 8 SM cycles | Evidence status |
|---|---:|---:|---:|---|
| FP16 `m8n8k4` | 512 | 128 FLOP/SM/cycle | 64 | Conditional; PTX warns of reduced post-SM70 performance. |
| FP16 `m16n8k8` | 2048 | 512 | 256 | Conditional; included to rule out a shape-only bypass. |
| **FP16/BF16 `m16n8k16`** | **4096** | **1024** | **512** | Full path demonstrated on SM120 PRO; half path specified and measured on GeForce. |
| TF32 `m16n8k4` | 1024 | 256 | 128 | Conditional. |
| **TF32 `m16n8k8`** | **2048** | **512** | **256** | GeForce product rate supports the one/eight result; full rate remains an inference. |
| FP8 `m16n8k16` | 4096 | 1024 | 512 | Conditional smaller FP8 shape. |
| **FP8/FP6/FP4-family `m16n8k32`** | **8192** | **2048** | **1024** | Both cadences directly observed for plain/block-scaled paths and across SKUs. |
| **block-scaled FP4 `m16n8k64`** | **16384** | **4096** | **2048** | Full-path value agrees with the RTX 5090 dense FP4 product rate. |

This table should not be inverted into a claim that every instruction has a
four- or eight-cycle latency.  It is an aggregate issue-throughput equivalence
across an SM with enough independent warps/chains to hide dependencies.

PTX 8.7 marks the new `.kind`, `.block_scale`, low-precision K=32, and related
features as requiring the architecture-specific `sm_120a` target.  A native
`sm_120` cubin remains correct for the standard FP16/BF16/TF32 probe.  A probe
of the block-scaled alternative must be compiled separately for `sm_120a` and
must preserve that cubin/SASS; architecture-specific code is not portable to a
future compute capability merely because its number is higher.

Sparse FP16/BF16 has a K=32 form, but its A operand contains a structured 2:4
pattern and is packed as K/2 nonzero elements.  The doubled “effective” sparse
rate therefore cannot implement an arbitrary dense FP16/BF16 multiplication
with one instruction.  It is useful as a hardware control, not as a transparent
unlock.

## What CUTLASS issue #3732 changes

Issue #3732 reports a real, already usable bypass for **FP8**, and it is strong
evidence about the underlying hardware:

* On a GeForce RTX 5080, plain E4M3 FP8 with FP32 accumulation reached only
  47.9% of peak MMA instruction rate while the Tensor pipe was 96% busy.
* Substituting block-scaled MXF8 MMA with every UE8M0 scale byte set to `0x7f`
  (exactly 1.0) produced bit-identical accumulators in the reported tests.  The
  large GEMMs improved by 1.55–1.72x; a kernel cited in the report improved
  from 123.6 ms to 83.6 ms.  Those GEMM results used `max_swizzle_size=8`;
  the reporter also found three memory-bound shapes regressed to 0.88x with a
  default swizzle of one, so the raw 2x instruction result is not a universal
  2x application result.
* cuBLASLt already emitted `QMMA.SF.16832.F32.E4M3.E4M3.E8` and no plain
  `QMMA` for the measured FP8 kernel.
* The reporter found the SASS difference was essentially a unit-scale register
  setup plus `QMMA.SF`; an NVIDIA contributor agreed that an explicit optimized
  SM120 example should be documented, while noting possible register-pressure
  costs for an implicit API substitution.
* A separate RTX PRO 6000 Blackwell SM120 measurement reached roughly the same
  rate for plain FP16/FP32 as FP16/FP16, and roughly the same rate for plain
  FP8/FP32 as FP8/FP16.  The issue author consequently corrected the conclusion:
  the half-rate behavior is a GeForce product limit, not an SM120 property.

This project independently reproduced the encoding split on the authorized RTX
5090 with eight live accumulator chains and identical kernel resources (48
registers/thread, no spills).  Median raw rates were 486.128 TFLOP/s and
1009.914 observed FLOP/SM/cycle for plain `QMMA`, versus 966.479 TFLOP/s and
2035.958 observed FLOP/SM/cycle for unit-scale `QMMA.SF`.  Random finite E4M3
inputs produced zero bit differences across 262,144 accumulator words.  A
UE8M0 scale-by-two negative control changed every word, and both forms passed
an exact FP32-accumulation sentinel.  This is raw register-fed instruction
throughput; it does not by itself establish the speedup of an end-to-end GEMM.

A subsequent end-to-end CUTLASS experiment on this same RTX 5090 measured
411.862 to 656.386 TFLOP/s at 4096 cubed (1.5937x), and 468.871 to 685.831
TFLOP/s at 8192 cubed (1.4627x). Three ABBA rounds per size preserved every
final output byte; small cases had full host references and large cases had
one host reference per output tile. The complete independently verified
[GEMM audit](fp8-gemm/AUDIT.md) records the exact input family, source/build
hashes, raw outputs, and timing limitations. This application result is still
limited to FP8 input.

The plain and block-scaled FP8 forms can be bit-identical with unit scales
because the multiplicands are already FP8 and the scale is exactly one.  This
does **not** generalize to FP16 or BF16.  The block-scaled grammar and CUTLASS
SM120 specializations accept the low-precision E4M3/E5M2/E3M2/E2M3/E2M1
families; neither accepts FP16/BF16 multiplicands.  Converting FP16/BF16 to FP8
would discard information, and decomposing each input into multiple FP8 terms
would consume multiple MMAs and require a new error/performance analysis.

The other documented alternatives also fail the required semantics:

* FP16 accumulation uses the full-rate path but loses small increments.  The
  harness's exact `1025.00390625` sentinel rejects this substitution.
* Sparse FP16/BF16 changes the input constraint to structured 2:4 sparsity.
* TF32 and FP8 change the multiplicand precision.
* The narrower FP16 `m16n8k8` form performs half as much work and exposes no
  evidence of a separate full-rate FP32-accumulator selector.

The practical experimental target therefore remains: make the unchanged SASS
`HMMA.16816.F32` path issue at the same per-clock rate as its FP16-accumulator
control, while retaining the sentinel, full-output hashes, telemetry, and
A/B/A restoration results.  The FP8 plain-versus-`QMMA.SF` pair is an excellent
SM120 selector-path control, but success there alone is not an FP16/BF16
throughput unlock.

## Why no wider consumer-Blackwell instruction supersedes the harness

Current CUTLASS explicitly diagnoses `tcgen05` as requiring datacenter
Blackwell (SM100/SM103) and directs consumer SM120/SM121 to warp-level MMA.
Thus the Tensor Memory / `tcgen05.mma` family is not a hidden wider path that an
RTX 5090 kernel can legally select.  CUTLASS's SM120 warp-level specializations
likewise provide K=32 only for the low-precision types described above.

For exact dense FP16/BF16 inputs, `m16n8k16` is consequently the right probe.
At the full physical issue rate it represents 1024 FLOP/SM/cycle; there is no
documented dense FP16/BF16 instruction whose shape implies a ceiling above
that.  NVIDIA's doubled sparse numbers are logical work on constrained sparse
data rather than a denser physical FP16/BF16 datapath.

## Sources

* [NVIDIA RTX Blackwell GPU Architecture whitepaper](https://images.nvidia.com/aem-dam/Solutions/geforce/blackwell/nvidia-rtx-blackwell-gpu-architecture.pdf), Table 1 and Appendix A.
* [NVIDIA PTX ISA 8.7: warp-level `mma`](https://docs.nvidia.com/cuda/archive/12.8.1/parallel-thread-execution/index.html#warp-level-matrix-instructions-mma).
* [NVIDIA PTX ISA 8.7: sparse `mma`](https://docs.nvidia.com/cuda/archive/12.8.1/parallel-thread-execution/index.html#matrix-multiply-accumulate-operation-using-mma-sp-instruction-with-sparse-matrix-a).
* [NVIDIA CUTLASS SM120 warp-MMA source](https://github.com/NVIDIA/cutlass/blob/main/include/cute/arch/mma_sm120.hpp) and [SM120 traits](https://github.com/NVIDIA/cutlass/blob/main/include/cute/atom/mma_traits_sm120.hpp).
* [NVIDIA CUTLASS consumer/datacenter Blackwell `tcgen05` guard](https://github.com/NVIDIA/cutlass/blob/main/python/CuTeDSL/cutlass/cute/nvgpu/tcgen05/mma.py).
* [NVIDIA/CUTLASS issue #3732](https://github.com/NVIDIA/cutlass/issues/3732).  Its performance results are contributor measurements, not a contractual ISA guarantee.

