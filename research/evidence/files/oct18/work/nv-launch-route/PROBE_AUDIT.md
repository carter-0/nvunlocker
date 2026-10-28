# Native probe arithmetic and runner audit

Reviewed source: `work/rtx5090-unlock/cec0-context-throttle/native_probe.cu`, `build.sh`, and `run_context.py`. This review uses local files only; no VM or GPU operations were performed. Both downloaded builds and the integrated runner are audited below.

**Material finding fixed before trials:** the first FMA32 control compiled to uniform-register `UFFMA`, with no `FFMA` instructions. The worker adopted a lane-parity input, and the corrected build contains native `FFMA` with no `UFFMA`. The failing SASS, source, and checksum manifest are preserved under `review-evidence/pre-ffma-lane-fix/`. No remaining source, ABI, or runner blocker was found for the planned smoke test.

## Source result

No arithmetic or output-layout error found. The kernels must be launched with `block=(128,1,1)` and `grid=(blocks,1,1)`. The sentinel must use exactly one block. The source uses only `threadIdx.x`, `blockIdx.x`, and `gridDim.x`, and its 128-element static completion array makes larger blocks invalid.

The build script compiles five separate SM120 cubins with one `extern "C" bench` entry each and three separate precision-sentinel cubins with one `extern "C" sentinel` entry each. It requests `-O3`, native `-cubin`, and preserves SASS/resource evidence. It does not invoke GPU execution or modify driver state. These one-entry cubins fit the audited tinygrad loader better than the earlier multi-entry executable.

## Expected output

Let `n=iters`, `j=0..3` be the chain index, `i=0..3` its scalar-output lane, `t=0..127` the thread, and `b=0..blocks-1` the CTA. All four scalar lanes of one chain have the same expected result:

| Mode | Operand A | Operand B | Scalar expected result | FLOPs / CTA / iteration |
|---|---:|---:|---:|---:|
| H16 | `2^j/64` | `1/64` | `n*2^j/256` | 65,536 |
| H32 | `2^j/64` | `1/64` | `n*2^j/256` | 65,536 |
| B32 | `2^j/64` | `1/64` | `n*2^j/256` | 65,536 |
| T32 | `2^j/64` | `1/64` | `n*2^j/512` | 32,768 |
| FMA32 (corrected) | `2^j/64` | `(1+(t&1))/64` | `n*2^j*(1+(t&1))/4096` | 4,096 |

Tensor modes perform 4 warp-level MMA instructions per warp per source iteration, with 4 warps per CTA. An `m16n8k16` MMA represents `2*16*8*16=4096` FLOPs; the K8 TF32 version represents 2048. FMA32 performs four scalar FMA instructions per chain per thread, so `128*4*4*2=4096` FLOPs per CTA per iteration. Do not apply the Tensor FLOP multiplier to FMA32. Count only these arithmetic operations for the primary throughput number; the segment bookkeeping is extra overhead.

The scalar index in the payload is `((b*128+t)*4+j)*4+i`. There are 2048 float32 values, or 8192 bytes, per CTA. The timing trailer begins at `blocks*8192` bytes. Each record is exactly 24 bytes and decodes as little-endian `<QQII`: start at +0, end at +8, SM ID at +16, marker at +20. The expected marker is `0x51a7e00d`. Total allocation size is `blocks*8216` bytes. The trailer start and each record are naturally 8-byte aligned.

The accumulation is divided into 256-iteration segments. H16 increments and each segment's maximum magnitude are exact in half precision, then segment totals accumulate in float32. This is essential: a long unsegmented FP16 recurrence would stall at large accumulators. Independent Python simulations of the original rounded recurrence passed exactly for all five modes, four chains, and `n` values 255, 256, 257, and 8191. The corrected parity-scaled FFMA remains exact through the canonical maximum 1,048,575 iterations: its largest integer numerator is 16,777,200, below 2^24. The runner uses a narrower 65,535 bound. Retain `255 mod 256` for direct comparison; arbitrary much larger int32 iteration counts need a renewed exactness analysis.

## Precision sentinels

Each sentinel writes 128 threads * 4 float32 lanes = 512 values = 2048 bytes. It starts the accumulator at 1024 and applies 257 MMA steps with A=B=1/64.

- H16: every output is exactly `1024.0`. Each increment `1/256` is lost to half rounding at that accumulator magnitude.
- H32: every output is exactly `1025.00390625`.
- B32: every output is exactly `1025.00390625`, because 1/64 is exactly representable in bfloat16 and the accumulator is float32.

The separation is 1.00390625. Validate every lane and require finite values; exact equality is appropriate for these chosen inputs. The script intentionally does not build T32 or FMA32 sentinels.

## Timing and per-SM aggregation

Thread 0 records the SM ID and start clock after register initialization and before the first CTA barrier. The end clock is taken after every thread has consumed every chain into a volatile shared-memory store and completed the second CTA barrier. It precedes the final numerical output stores. Therefore the interval contains arithmetic, loop/segment bookkeeping, barriers and scheduling delay, but excludes some setup and output work. The tinygrad GPU timestamp interval encloses the complete kernel and can be longer for legitimate reasons.

For each SM separately, form `span_sm = max(end of its CTAs) - min(start of its CTAs)`. Sum these spans, then divide total arithmetic FLOPs by that sum to obtain the observed work per participating SM cycle. This subtraction must occur within each SM; raw `clock64` values must not be aligned across SMs. Also retain the distribution of individual `end-start` intervals, number of used SMs, and min/max CTAs per used SM.

This span statistic is not intrinsic instruction throughput. It includes idle gaps between waves on one SM, possible preemption and contention, and all bookkeeping inside the recorded interval. It excludes unused SMs and the unmeasured setup/store tail. A change in scheduling, number of used SMs, occupancy, clock frequency or work distribution can change it without changing the per-instruction issue rate. Compare equal launch geometry and arithmetic; require agreement between elapsed-time, cycle, coverage and output evidence before attributing a change to the method.

## Integrated runner review

`run_context.py` meets the required checks. It fixes block dimensions to `(128,1,1)`, uses `(blocks,1,1)` grids, and uses one block for sentinels and smoke kernels. Each output allocation includes the exact payload/trailer plus a 64-byte canary. Every launch first fills all bytes with `0xa5`, then validates every numerical lane, each marker, each positive CTA interval, and the intact canary. Explicit raw-length and finite-positive GPU-duration checks were added after review. Raw samples and separate numerical hashes are retained.

The mode-specific logical FLOP multipliers and corrected FFMA parity formula match the derivation above. SM IDs are grouped as observed sparse keys; no dense-ID assumption is made. It checks the number of participating IDs rather than incorrectly requiring each ID below the active count. The span aggregation uses the min/max within each ID, then sums spans, as required.

All program timers are constructed and given an initial validated load launch before the optional method. The same prepared timers are reused after the method, so program-load/local-memory setup does not occur between the method and measurement. The method packet is checked against `[0x200121ff,value]`, and the helper checks NVK/CEC0. Omission performs no explicit throttle write. GPU UUID, driver, clocks, temperature, power and process-local timestamps are recorded. The source pin and audited artifact hashes are checked before opening the GPU.

Independent offline fixtures passed for all five bench modes and all three sentinels. Bench fixtures included non-dense IDs 0 and 7 and verified exact span math; corrupted numerical data, markers and canaries were rejected. The new length check rejects truncated buffers. Detailed decoded corrected-build metadata and fixture results are retained at `review-evidence/corrected-build-and-validator.json`. No GPU device was opened by these tests.

## First downloaded build evidence

The recorded compiler is CUDA 12.8, V12.8.93. All source/cubin hashes matched `build/SHA256SUMS`. Every cubin contains exactly one text entry, `bench` or `sentinel`; SASS and ELF flags identify native SM120. Each cubin's three relocations use the loader-supported CUDA type 2, with internal resolved symbols. The loader completed for every cubin using an offline fake device and allocated no GPU resources.

The bench cubins carry a `0x380` driver parameter bank, a pointer parameter at relative offset 0 with size 8, and an int32 parameter at offset 8 with size 4. Their constant-zero section is 908 bytes. Sentinel cubins have only the pointer parameter and a 904-byte constant-zero section. SASS independently loads the pointer from `c[0][0x380]` and the bench iteration count from `c[0][0x388]`.

| Artifact | Registers/thread | Cubin shared bytes | Tinygrad QMD shared bytes | Core SASS |
|---|---:|---:|---:|---|
| h16 | 40 | 1536 | 2560 | HMMA.16816.F16 |
| h32 | 44 | 1536 | 2560 | HMMA.16816.F32 |
| b32 | 44 | 1536 | 2560 | HMMA.16816.F32.BF16 |
| t32 | 44 | 1536 | 2560 | HMMA.1688.F32.TF32 |
| ffma (first build; unsuitable control) | 26 | 1536 | 2560 | UFFMA; no FFMA |
| sentinel-h16 | 14 | 0 | 1024 | HMMA.16816.F16 |
| sentinel-h32 | 14 | 0 | 1024 | HMMA.16816.F32 |
| sentinel-b32 | 14 | 0 | 1024 | HMMA.16816.F32.BF16 |

All ptxas reports show zero stack and zero spill loads/stores; resource dumps show zero local memory, globals, textures, surfaces and samplers. The SASS scan found no local load/store instructions. Each tensor bench has 40 static HMMA instructions across unrolled/control-flow paths; this static count is not a replacement for the dynamic source-level FLOP formula. The main repeated paths preserve the four accumulator groups.

The first FFMA cubin has 112 static UFFMA instructions in its control-flow paths. Its initial operands and state were lane-uniform, allowing ptxas to use the uniform datapath. The adopted repair multiplies the FMA32 B operand by `1+(threadIdx.x&1)`, with the updated exact formula above.

## Corrected build evidence

All eight corrected cubin hashes match the new manifest. The source SHA256 is `2d1c3236c48fe4b1e8caabcdbbf434d6083e10fa206af12a70cb4bf20d544117`; the corrected FFMA cubin SHA256 is `668b24f9cf0a71ecece948344eaba2b122964f17329aacc6798503e960759192`. The corrected FFMA has 40 registers per thread, 1536 bytes cubin shared memory / 2560 bytes effective tinygrad QMD shared memory, zero stack/spills, and 112 static **FFMA** instructions with zero UFFMA. The other modes retain the same verified instruction families and resources listed above.

The newly supplied `cuobjdump --dump-elf` output independently confirms the SM120 target, entry names and parameter layout. All eight corrected cubins pass the same offline loader checks, with supported internal type-2 relocations and no local load/store instructions.

The 4096 FLOPs/CTA/iteration number for FFMA is the logical source-work convention. Ptxas shares some initially identical accumulator work in the fixed prologue; its repeated main body still has the intended 16 per-thread FFMA operations per source iteration. Do not interpret the logical count as an exact dynamic SASS instruction count for the small prologue. This fixed difference is negligible for long loops and identical across all method arms using the same cubin and iteration count.

## Host-backend setup correction

The first stock attempts uncovered setup issues before native kernel dispatch. The correct renderer selection is `DEV=NVK+NV:CC`, because tinygrad strips the device prefix from `NVCCRenderer`. The earlier `NV:NVCC` spelling was incorrect. The worker then hit a pointer-type error with the LLVM 15 host-stub backend. Use `HCQ_RUNTIME_DEV=CPU:CLANG` with an explicit workspace-contained clang executable in `CC`; the worker extracted clang 15 and `libclang-cpp15` without installing system packages. These changes affect host submission-code compilation, not cubin arithmetic or device firmware/kernel configuration. See the setup correction in `AUDIT.md`.

## Stock smoke: grid builtin ABI mismatch

The worker's clang-backed stock smoke passed all three precision sentinels, then passed the H32 numerical payload but rejected an unchanged `0xa5` timing trailer. Source/SASS inspection explains this: the cubin loads `gridDim.x` from `c[0][0x370]`, while tinygrad's `NVProgramData` leaves that driver-parameter word zero. The timing pointer was computed at the start of `out`, and final numerical stores overwrote the timing records. This was detected before any throttle method submission.

Adopted correction: use a third explicit int32 kernel parameter for the block count instead of `gridDim.x`. Its argument offset is `0x38c`, after `out` at `0x380` and `iters` at `0x388`; the generic helper supports this argument signature. This adapts the test kernel to the supported native-loader ABI, without changing driver or firmware state.

The v3 rebuild passes independent checks for all eight cubins: one entry per cubin, correct SM120 target, correct three-parameter bench ABI, matching manifest hashes, intended HMMA/FFMA instruction families, and no local-spill or UFFMA instructions. No v3 SASS file reads `c[0][0x370]`. All remaining constant-bank accesses are `0x358` (global-memory descriptor), `0x37c` (R1 initialization, explicitly populated by the loader), and the explicit arguments at `0x380`, `0x388`, and `0x38c`. Thread and block IDs use hardware special registers; no other implicit launch-geometry constant was found.

V3 registers/thread are H16=34, H32/B32/T32=44, FFMA=40, and each sentinel=14. The effective shared allocations remain 2560 bytes for bench and 1024 for sentinel. The runner now binds the actual launched block count as the third argument. An offline generic-helper test confirms packing at exactly `0x380/0x388/0x38c`. Full decoded evidence is in `review-evidence/explicit-blocks-v3.json`.

## Confirmed stock smoke outcome

The worker's `evidence/smoke-stock-4/result.json` records completed no-method execution after the selector, host-compiler, FFMA, and explicit-block-count corrections. All three precision sentinels and the H32/FFMA smoke kernels passed exact numerical, timing, marker and canary checks. `method_packet` is null. The worker also preserved the earlier failed-smoke control logs in the same evidence directory and reported healthy post-run driver/process state. These results validate the executable baseline path; they do not establish any effect of THROTTLE_SM.
