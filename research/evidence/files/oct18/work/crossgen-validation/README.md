# RTX 4090 / RTX 5090 cross-generation validation harness

This directory contains a read-only measurement and correctness harness for the
authorized RTX 4090 (`sm_89`) and RTX 5090 (`sm_120`) experiments. It does not
change registers, firmware, clocks, power limits, or driver state.

## What it proves

`precision_cycles_probe.cu` issues native `mma.sync` instructions directly. It
measures FP16-input/FP32-accumulator throughput and a separate
FP16-input/FP16-accumulator control. Each sample reports CUDA-event time,
`clock64` spans grouped by SM, block distribution, and output checks. Runs are
interleaved ABBA to reduce drift. Its precision sentinel starts at 1024 and adds
257 increments of 1/256, yielding exactly **1025.00390625** with FP32
accumulation while the FP16 accumulator cannot retain the increments.

`correctness_sustained.cu` validates 20 varied full matrices before and after
the sustained run against a scalar FP64 reference. Its inputs make all exact
sums representable, so any nonzero element error fails. It also creates an
identity manifest of deterministic full-output hashes on the stock run and
requires every identity and hash to match in later runs. The manifest is
generated per physical GPU and software stack; it has no RTX 3090 hash.

The sustained test defaults to a complete output comparison after every 100
GEMMs. Therefore 1% of produced full outputs are copied and compared; the
preceding 99 outputs in each batch are overwritten. Every GEMM API call is
checked and every batch is synchronized. The JSON result reports the exact
GEMM count, check count, percentage, and number of overwritten intermediate
outputs. Set `BATCH_GEMMS=1` for complete output checking after every GEMM,
with substantial copy/synchronization overhead.

`run_validation.sh` records 250 ms GPU clock/power/temperature/utilization
telemetry where the driver supports it, full `nvidia-smi -q` snapshots, binary
hashes, SASS, resource usage, runtime-library hashes, CUDA/cuBLAS versions, and
the exact commands. Comparison runs refuse a changed binary, test parameter,
GPU identity, driver version, or linked userspace library.  The NVIDIA kernel
module is the intended candidate variable: its exact stock/candidate hashes and
unified diff are preserved, while only that module-file line is excluded from
the invariant comparison.

## Build once per GPU

On the RTX 4090:

```bash
cd /root/crossgen-validation
chmod +x build.sh run_validation.sh
./build.sh sm_89
```

On the RTX 5090, use CUDA 12.8 or newer with native `sm_120` support:

```bash
cd /root/crossgen-validation
chmod +x build.sh run_validation.sh
./build.sh sm_120
```

The minimal CUDA 12.8 compiler image used in this experiment did not initially
include the disassembly tools.  If `$CUDA_ROOT/bin/cuobjdump` is absent, install
the matching `cuda-cuobjdump-12-8` and `cuda-nvdisasm-12-8` packages before the
build; do not substitute a tool from a different CUDA release in the evidence
capture.

Before running a mode transition, inspect:

```bash
cat build/sm_89/BINARY_SHA256SUMS
cat build/sm_89/precision_cycles_probe.mma-sass-lines.txt
cat build/sm_89/precision_cycles_probe.resources.txt
```

Use `sm_120` in those paths for the RTX 5090. Preserve the complete build
directory. The exact same executable and linked libraries must be used for all
stock, unlocked, restored, and reapplied measurements on a given GPU.

## Reversible A/B/A run sequence

RTX 4090 example:

```bash
./run_validation.sh capture-stock \
  evidence/stock evidence/baseline.tsv build/sm_89

# Apply the separately reviewed mode transition, then run:
./run_validation.sh compare-unlocked \
  evidence/unlocked evidence/baseline.tsv build/sm_89

# Restore stock selectors/driver, then run:
./run_validation.sh compare-restored \
  evidence/restored evidence/baseline.tsv build/sm_89

# Reapply only after recovery has passed, then run:
./run_validation.sh compare-reapplied \
  evidence/reapplied evidence/baseline.tsv build/sm_89
```

Use `build/sm_120` on the RTX 5090. Run the stock capture before any state
write. The capture refuses to overwrite an existing baseline, and comparison
runs fail immediately on a changed GPU identity, CUDA/cuBLAS version, dynamic
library hash, test parameters, or output hash.  A changed NVIDIA kernel-module
hash is recorded in `runtime-state-fingerprint.diff` and is allowed so the
reviewed driver/RM candidate can actually be measured.

Default controls, all recorded in `run-metadata.txt`:

```bash
SUSTAIN_SECONDS=120 BATCH_GEMMS=100 MATRIX_N=4096 \
BLOCKS_PER_SM=8 MMA_ITERS=8191 MMA_REPEATS=5 \
./run_validation.sh capture-stock evidence/stock evidence/baseline.tsv build/sm_89
```

For both architectures the direct instruction count is 4096 dense FLOPs per
`m16n8k16` warp instruction: 16×8×16 multiply-adds, counting multiply and add
as two operations. The `clock64` metric includes scheduling, barriers, loop
overhead, and time slicing, so it is a paired diagnostic rather than an exact
architectural issue counter. A convincing issue-rate change requires all of:

- unchanged executable, SASS, occupancy/resource report, libraries, and test
  parameters;
- exact precision-sentinel and correctness results;
- higher event-time and per-SM-cycle throughput for FP32 accumulation;
- a stable FP16-accumulator control and telemetry that rules out clock drift;
- restored stock performance in A/B/A testing; and
- an independent driver/RM issue-rate query where available.

The BF16 and TF32 samples are useful secondary evidence. They do not replace
the FP16-input/FP32-accumulator objective. cuBLAS is used for correctness and
sustained load here; its algorithm choice alone does not identify a particular
Tensor Core instruction, so preserve profiler/SASS evidence before making an
architectural claim.

## SM120 selector-path diagnostic

The RTX 5090 has one additional, deliberately separate diagnostic.  It compares
plain E4M3-input/FP32-accumulator `QMMA` with the documented block-scaled
`QMMA.SF` form using exact UE8M0 unit scales.  Both paths must produce the same
full-output hash.  This distinguishes the GeForce half-rate selector from the
physical low-precision datapath; it is not an FP16 unlock and does not alter the
stock FP16 baseline above.

It requires CUDA 12.8 or newer and the architecture-specific `sm_120a` target:

```bash
cd /root/crossgen-validation
chmod +x build_sm120_selector_probe.sh run_sm120_selector_probe.sh
./build_sm120_selector_probe.sh
./run_sm120_selector_probe.sh stock evidence/selector-stock

# Run the same unchanged binary after a candidate transition and after restore:
./run_sm120_selector_probe.sh candidate evidence/selector-candidate
./run_sm120_selector_probe.sh restored evidence/selector-restored
```

The build refuses to pass unless the preserved SASS contains both
`QMMA.16832.F32.E4M3.E4M3` and
`QMMA.SF.16832.F32.E4M3.E4M3.E8`.  The run uses eight independent accumulator
chains, interleaved ABBA samples, `clock64`, CUDA event timing, exact
262,144-word comparisons on random finite inputs and a precision sentinel, and
250 ms clock/power/utilization telemetry.  Its default command is equivalent
to:

```bash
BLOCKS_PER_SM=4 MMA_ITERS=2047 MMA_REPEATS=3 \
  ./run_sm120_selector_probe.sh stock evidence/selector-stock
```

See [BLACKWELL_CEILING.md](BLACKWELL_CEILING.md) for the instruction-level
ceiling derivation, supported operand/accumulator modes, and why no analogous
published full-rate encoding accepts FP16 or BF16 inputs.

The source in this directory is byte-identical to the version compiled and run
on the authorized RTX 5090.  Preserved evidence is in
`tested-sm120-selector/`.  With four blocks/SM, its medians were 486.128
TFLOP/s and 1009.914 observed FLOP/SM/cycle for plain `QMMA`, versus 966.479
TFLOP/s and 2035.958 observed FLOP/SM/cycle for unit-scale `QMMA.SF`.  The two
forms differed in zero of 262,144 output words for random finite E4M3 inputs;
the scale-by-two negative control changed all 262,144 words.
