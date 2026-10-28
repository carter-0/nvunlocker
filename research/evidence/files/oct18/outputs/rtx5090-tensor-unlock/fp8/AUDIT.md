# SM120 FP8 GEMM audit — 2026-10-18

The full dense GEMM experiment passed correctness and reproducibility checks. On this RTX 5090, replacing the plain E4M3 MMA with the block-scaled form using numeric unit scales increased measured kernel throughput by 1.5937× at 4096³ and 1.4627× at 8192³.

| Matrix M=N=K | Timed launches per run | Plain median TFLOP/s | Unit-scale median TFLOP/s | Ratio |
|---|---:|---:|---:|---:|
| 4096³ | 3000 | 411.862 | 656.386 | 1.5937× |
| 8192³ | 1000 | 468.871 | 685.831 | 1.4627× |

Each size used three ABBA rounds: six runs per mode, five warmups before each run, and identical input seed 0x1205090. There were 36,000 timed 4096³ GEMMs and 12,000 timed 8192³ GEMMs. Plain/unit throughput ranges were 411.037–412.695 / 655.603–658.628 TFLOP/s at 4096³ and 468.501–470.931 / 683.379–687.863 TFLOP/s at 8192³.

The arithmetic count is `2*M*N*K`: 137,438,953,472 FLOPs per 4096³ GEMM and 1,099,511,627,776 per 8192³ GEMM. Independent recomputation from the recorded CUDA event times agrees with every reported throughput to within 3.6e-12 relative error. CUDA events include repeated GEMM execution and any launch gaps; allocations, transfers, reference calculation, and hashing are outside the interval. Inputs and output buffers are reused between launches. Clocks were not fixed, and telemetry was sampled separately; these are observed timings, not clock-normalized or per-cycle measurements.

## Correctness and saved evidence

Every 256³ correctness run checked all 65,536 FP32 outputs against an exact host reference. Large runs independently checked one seeded output in every 128x128 output tile: 1,024 reference elements per 4096³ run and 4,096 per 8192³ run. Every reference comparison had zero bit mismatches, and every output was finite. All final output bytes matched across the twelve runs at each size.

| Output | FP32 elements per file | SHA256 |
|---|---:|---|
| 256³ correctness | 65,536 | `e7c84f8073e5a0cdef7cd15904dcbf09ea8bd958fc1ffb538562027249dd7825` |
| 4096³ performance | 16,777,216 | `01f52b694338598dcf52a742dff76c23ef4f827782b00edfc6177e4cfb6e750d` |
| 8192³ performance | 67,108,864 | `01b4af5bb53bf4c31e15309403ba934fa659762b8ec768ec59de868f01a34533` |

The local audit verified all 13 build-manifest entries and all 46 evidence-manifest entries for each size, including all 28 raw output filenames. All four correctness/performance summaries were regenerated locally and exactly matched their saved versions. The export stores identical output contents as hard links; the original remote outputs were compared before packaging. The full archive SHA256 is `b39acb3153231fe7b71d49f1c877fdbd3251754f6bed7febbef5c5ef7bc17df4`.

The input family is {-1, -0.75, ..., 0.75, 1}; products and partial sums are exactly representable in FP32 for permitted K. Results therefore do not establish arbitrary-E4M3 or special-value equivalence. Large mathematical references are sampled, and output validation occurs after the final timed launch, not after every repetition.

## Compiled code

The build used CUDA 12.8.93, target `sm_120a`, driver 580.95.05, and clean CUTLASS commit `78e46228a1bfc5c972e2f9a634223af784cd6949`. The final local source matches the source hashes recorded by the builder. Nine CPU-only negative-control tests passed, including corrupted/truncated output, incorrect FLOP counts, incomplete reference coverage, incomplete ABBA order, and incorrect SASS-family/count rejection.

Both SASS images contain exactly 128 static MMA instructions: the plain image uses only `QMMA.16832.F32.E4M3.E4M3`, and the unit image uses only `QMMA.SF.16832.F32.E4M3.E4M3.E8`. The unit SASS loads `0x7f7f7f7f` into R0 and supplies R0 for both scale operands. Both kernels report 168 registers per thread and zero stack/local bytes. Across the image, the opcode-count differences are the 128 replacements, three extra MOV instructions, and two extra NOP instructions (2753 versus 2758 static instructions). These are static counts, not measured runtime instruction counts.

The high-level tile, mainloop, epilogue, layouts, and data are the same. The experiment measures the effect of the instruction-family substitution with its compiler consequences; it does not identify a firmware change or prove the physical cause of the throughput difference.

## FP16/BF16 scope

The [NVIDIA PTX ISA](https://docs.nvidia.com/cuda/parallel-thread-execution/#warp-level-matrix-instructions-mma) documents SM120 `mma.sync` block-scaled `kind::mxf8f6f4` multiplicands as E4M3, E5M2, E3M2, E2M3, and E2M1. FP16 and BF16 are not in that operand set. `.scale_vec::1X` specifies scale grouping; it is not a numeric-unit flag. Numeric 1 is UE8M0 byte `0x7f` (or UE4M3 byte `0x38` for opcode forms that accept that distinct scale format).

The pinned [CUTLASS SM120 wrappers](https://github.com/NVIDIA/cutlass/blob/78e46228a1bfc5c972e2f9a634223af784cd6949/include/cute/arch/mma_sm120.hpp) and [scale conversions](https://github.com/NVIDIA/cutlass/blob/78e46228a1bfc5c972e2f9a634223af784cd6949/include/cutlass/float8.h) corroborate these types and encodings. Unit scales preserve supported low-precision inputs; they do not make FP16/BF16 input encodings legal. Converting FP16/BF16 to FP8 can change the computation. This conclusion concerns the public documented interface.

## Files

- Source and scripts: `/SOURCE/oct18/work/crossgen-validation/fp8-gemm`
- Machine-readable local audit: [metadata-audit.json](../../../work/crossgen-validation/fp8-gemm/metadata-audit.json)
- [4096 performance summary](../../../work/rtx5090-unlock/fp8-gemm/fp8-gemm-evidence-export/evidence/stock-4096/performance-summary.json)
- [8192 performance summary](../../../work/rtx5090-unlock/fp8-gemm/fp8-gemm-evidence-export/evidence/stock-8192/performance-summary.json)
- [Compiled SASS audit](../../../work/rtx5090-unlock/fp8-gemm/fp8-gemm-evidence-export/build/sass-audit.json)
- Complete build and evidence: `/SOURCE/oct18/work/rtx5090-unlock/fp8-gemm/fp8-gemm-evidence-export`
