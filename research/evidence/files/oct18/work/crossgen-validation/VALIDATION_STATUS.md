# Cross-generation validation status

## Stock captures

Both native builds and full 120-second stock captures completed successfully.
These establish controls; they are not evidence that an FP16/FP32 throughput
unlock has been achieved.

| GPU | Native target | Precision binary SHA-256 | Correctness binary SHA-256 | Median FP16/FP16 | Median FP16/FP32 | Observed SM-span FLOP/cycle | Sustained result |
|---|---|---|---|---:|---:|---:|---|
| RTX 4090 | `sm_89` | `cfb4b93175f3ef7f18ae145a98f9d908c04d0984779042ec9629808d9bd9f6c8` | `93de9c5326d50252e1d110127085ec92d3fe2f0f5997bb10d5c64e739b3b5b6b` | 312.636 TFLOP/s | 160.293 TFLOP/s | 979.04 / 500.00 | 110,100 GEMMs; 1,101 full outputs (1%) checked; zero errors |
| RTX 5090 | `sm_120` | `e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0` | `3754d4deb8c387a69da916e55433fe21abd6514bc105d4cc1d92f49bfa68c14b` | 469.951 TFLOP/s | 237.918 TFLOP/s | 979.27 / 495.29 | 164,100 GEMMs; 1,641 full outputs (1%) checked; zero errors |

On both cards the precision sentinel produced exactly 1025.00390625 on the
FP32-accumulator path and 1024.0 on the FP16 control.  Each capture also ran 20
varied scalar-reference cases before and after sustained load: 40 cases and
2,404,488 complete matrix elements per GPU, all exact.

The sustained N=4096 output hash was
`fnv1a64:2924f9d2c347e057:67108864` on both stock GPUs.  This agreement is a
useful cross-check, but candidate runs are compared with their own per-GPU
manifests and identities.

| Artifact | SHA-256 |
|---|---|
| RTX 4090 baseline TSV | `aadaeeba0d24f0202e5d13bc9160544c262e7852e30fb0bd600c1e4a62261cc3` |
| RTX 5090 baseline TSV | `a9dff686c5cbb40292f0798082f037038731b49e8dd68f8097a0bf19cc7e52fe` |
| RTX 4090 evidence checksum manifest | `1bd64fff40d3dd920a9ba1d24b2c90efb19bc57f9272c66b85d9d008ef86af27` |
| RTX 5090 evidence checksum manifest | `1b57a434060316a6c64c5d388dd9fc9fa022a7fcbf9f5c0cf362900bb7abc9c2` |

Local fetched evidence lives at:

* `work/rtx4090-unlock/remote/crossgen-evidence/evidence/stock`
* `work/rtx5090-unlock/evidence/stock`

## SM120 selector control

The separate `sm_120a` raw probe also passed on the RTX 5090.  Plain
E4M3/FP32 `QMMA` reached a median 486.128 TFLOP/s and 1009.914 observed
FLOP/SM/cycle.  Unit-scale block-scaled `QMMA.SF` reached 966.479 TFLOP/s and
2035.958 observed FLOP/SM/cycle.  Kernel resources were identical (48
registers/thread, no spills), and SASS contained both intended encodings.

Across 262,144 random finite accumulator words, the two forms were bit-equal.
The UE8M0 scale-by-two negative control changed every word; the FP32
accumulation sentinel was exact.  This confirms a nearly 2x alternative
encoding for FP8 only.  It does not preserve general FP16/BF16 input semantics
and is not an FP16 unlock.

Tested selector artifacts are in `tested-sm120-selector/`.  The tested source
SHA-256 is `85fb222d937992402cdf771751a049fa9c9e823b132e4aa8702cd36656ea232b`;
the tested binary SHA-256 is
`1a8201db96c5cb1fb3e83312c6d2921391dc36ad5368de681e93ba7d1d3e799c`.

## RTX 5090 full FP8 GEMM validation

The unit-scale substitution also passed a separate end-to-end CUTLASS GEMM
experiment and independent local evidence audit:

| Dense E4M3 input, FP32 output/accumulation | Plain median | Unit-scale median | Ratio |
|---|---:|---:|---:|
| 4096 x 4096 x 4096 | 411.862 TFLOP/s | 656.386 TFLOP/s | 1.5937x |
| 8192 x 8192 x 8192 | 468.871 TFLOP/s | 685.831 TFLOP/s | 1.4627x |

Three ABBA rounds per size preserved all final output bytes across twelve runs.
Small 256-cubed cases checked every output against a host reference. Large
cases checked a seeded host reference in every 128-by-128 output tile. All
checks were exact. The auditor verified 13 build files, 46 evidence files per
shape, all 28 raw output paths, and regenerated every summary.

Both native `sm_120a` kernels have 128 intended MMA instructions, 168 registers,
and no stack/local bytes. These are observed CUDA-event timings with reused
resident buffers and final-output checks, not a fixed-clock or every-launch
stability claim. The input family uses exact quarter-valued E4M3 numbers;
arbitrary inputs and special values were not exhaustively tested.

This remains an **FP8-only** result. The FP16/BF16 goal on the 5090 is unresolved.
See [FP8 GEMM audit](fp8-gemm/AUDIT.md) for source pins, hashes, limitations,
and evidence paths.

## RTX 5090 ordinary per-context command

The published CEC0 `THROTTLE_SM.MULTIPLY_ADD` boolean was tested using native
SM120 cubins through the stock driver's ordinary private compute queue. Four
fresh-process arms were omitted / 0 / 1 / omitted. Value 1 reduces scalar FFMA
by 40.33% in the per-SM span metric, and the final omitted arm restores its rate.
All four Tensor formats retain approximately stock throughput; their changes
are below 0.8%. Value 0 does not remove the FP32 Tensor rate restriction.

The independent raw audit reconstructs all 256 buffers, 222,871,552 exact
numerical outputs and 108,800 CTA timing records. Every bench uses the same
170 SMs and four CTAs per SM. Precision sentinels, canaries, hashes and health
checks pass. The positive scalar response validates a functional command
effect; it is not bit readback, proof of the proprietary default, or a claim
about every possible Tensor opcode. Clocks were not locked.

Full report: `../rtx5090-unlock/cec0-context-throttle/RESULTS.md`; independent
audit: `../gr-issue-controls/context-trial-audit/REPORT.md`. The complete archive
SHA256 is `82b65da42b3a840202b66c7f665844036f33ed135a3ba9ed93b164d059ce6ee0`.
The GPU is idle at stock and the canonical CUDA precision probe still passes.

## RTX 4090 selector experiment

Separate SS0/SS1 tests and combined before/candidate/restored tests show about
1.887x higher clock-normalized FP16/BF16 throughput with FP32 accumulation.
SS1 affects TF32 instead. The original FP16-accumulation control is unchanged;
all recorded selector words and throughput return to stock after restoration.
The first independent audit is in `../ada-volatile/audit/precision_audit.md`.

Full stock/candidate/restored captures and a final reapplication now pass.
The reapplication was left enabled on the normal 575.51.03 driver; final
readback after normal module/persistence startup and subsequent live readback
retain both selectors. The independent full-run and reapplication reports are
in `../ada-volatile/audit/full_validation_audit.md` and
`../ada-volatile/audit/reapplied_validation_audit.md`.

Each full phase checks 40 complete small matrices against a scalar FP64 GPU
reference (2,404,488 values) and runs at least 120 seconds of cuBLAS load.
The final reapplied phase executed 135,700 GEMMs and checked 1,357 complete
outputs (1% of outputs; the other 99 in each batch were overwritten).
All eight supplemental format/precision cases pass before/candidate/restored.

Separate cuBLAS CUDA-event timings, medians of three run medians, show:

| FP16 input, FP32 accumulation/output | Stock | Reapplied | Gain |
|---|---:|---:|---:|
| 2048 cubed | 156.80 TFLOP/s | 176.60 TFLOP/s | 12.63% |
| 4096 cubed | 152.17 TFLOP/s | 219.66 TFLOP/s | 44.35% |
| 8192 cubed | 172.57 TFLOP/s | 183.20 TFLOP/s | 6.16% |

All final full-output hashes agree per shape, and all 128 sampled CPU reference
entries per case have zero error. These application rates vary by shape and
operating conditions; they are distinct from the approximately 1.888x native
per-clock Tensor-rate result and the stress loop's wall-clock rate.

The procedure requires this card's already-open access mask. It changes only
volatile selector words, does not establish a cold-boot bootstrap or permanent
firmware change, and restores performance without claiming to close that mask.
The two earlier harness failures and their successful recovery are preserved.

## Candidate acceptance

A candidate only passes if the same native executable and linked userspace
libraries retain the exact sentinel and every stock output hash while the
FP16/FP32 direct rate rises per clock.  The NVIDIA kernel module is the
intentional candidate variable, so the harness records its exact hash and
unified diff without treating that one file as invariant.  A convincing result
still requires A/B/A restoration and reapplication, with telemetry ruling out
clock, power, temperature, and scheduling drift.

