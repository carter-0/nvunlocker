# NVIDIA L40 Tensor throughput unlock (experimental)

Working on `Ubuntu@gpu-host-014.invalid`, NVIDIA L40 / AD102, 142 SMs,
GPU-fe2c01e2-ae03-5430-0d4e-f4a52254290b, PCI `0000:01:00.0`,
10de:26b5 / 10de:169d, VBIOS 95.02.5D.00.01,
normal NVIDIA open driver 580.126.09, kernel 6.8.0-90-generic.
No persistent boot service was installed. Later validation exposed a startup
reliability problem: some earlier sequences triggered Xid 62 while CUDA
arithmetic continued to work. Live writes of stock selectors were subsequently
shown to cause this fault even after CUDA teardown. The corrected controlled
sequence passed a one-minute load test, teardown and fresh CUDA contexts without
new kernel errors. The original enable helper has not been replaced by this test
harness; this package remains experimental.

| Measured dense format | Stock L40 | Enabled L40 | Gain |
|---|---:|---:|---:|
| FP16 inputs, FP32 accumulator | 175.8 TFLOP/s | 331.1 TFLOP/s | 1.88x |
| BF16 inputs, FP32 accumulator | 175.8 TFLOP/s | 331.0 TFLOP/s | 1.88x |
| TF32 inputs, FP32 accumulator | 87.9 TFLOP/s | 165.5 TFLOP/s | 1.88x |
| FP8 E4M3 inputs, FP32 output | 351.6 TFLOP/s | 656.6 TFLOP/s | 1.86x |
| INT8 inputs, INT32 accumulator | 359.3 TOPS | 693.0 TOPS | 1.93x |
| INT4 inputs, INT32 accumulator | 718.4 TOPS | 1,386.6 TOPS | 1.93x |
| Ordinary FP32 FMA | 76.4 TFLOP/s | 76.9 TFLOP/s | Essentially unchanged |
| FP16 accumulator | 343.1 TFLOP/s | 343.0 TFLOP/s | Essentially unchanged |
| OptiX triangle tracing | 23.06 billion rays/s | 23.19 billion rays/s | No demonstrated gain |

These are measured kernels, not theoretical peak specifications. No physical L40S
was benchmarked. NVIDIA lists L40S dense peaks of 183 TF32, 362.05 FP16/BF16,
733 FP8, and 733 INT8/INT4. The INT4 reference is conspicuously below our
measured enabled L40 result; this is not sufficient to claim a head-to-head
victory over L40S. Source: https://www.nvidia.com/en-us/data-center/l40s/

The board remains at a 300 W limit, 2,490 MHz maximum SM boost, 9,001 MHz memory
clock, with ECC enabled. SM clocks reached and maintained 2,490 MHz in the
sampled GEMM runs. The L40S reference is 350 W / 2,520 MHz.

## Real GEMM and correctness

CUDA 12.2 / cuBLAS 12.2.5, FP16 inputs and FP32 accumulation/output:

| Square M=N=K | Stock TFLOP/s | Enabled TFLOP/s | Gain |
|---|---:|---:|---:|
| 2048 | 143.40 | 194.87 | 35.9% |
| 4096 | 162.69 | 209.73 | 28.9% |
| 8192 | 146.83 | 151.85 | 3.4% |

Each number is a median of 15 CUDA-event timings after warmup, from one run per
state. These are preliminary workload measurements. Full output hashes agree
between states; 128 independent CPU reference positions per shape have zero
error with FP32 accumulation. FP16 accumulation has its expected rounding error.

The varied reference suite checks 40 matrices / 2,404,488 values against a scalar
FP64 GPU reference. Stock and enabled runs pass, with matching hashes. Ten-second
sustained GEMM checks pass; only the final full output in each ten-GEMM batch is
copied and checked. Eight separate format/precision sentinels pass. Direct-format
kernels also check every output. FP8 periodically promotes partial sums to ordinary
FP32 additions to avoid long-chain accumulation rounding. Integer tests were
repeated after a driver/GPU reset to obtain the actual stock baseline.

The OptiX test traces 33,554,432 rays through 8,192 triangles per launch, checks
262,144 per-thread hit counts, warms up 200 launches, and reports the median of
seven CUDA-event timings. It is a workload-specific ray rate, not a conversion
of NVIDIA's RT TFLOP/s specification.

## Commands on the VM

```sh
sudo bash /opt/l40-unlock/enable.sh
sudo bash /opt/l40-unlock/restore.sh
```

Stop GPU applications before either command: restoration unloads the normal driver
and resets the GPU. Both commands were tested, including restoration of the
integer throughput limits, followed by reapplication.

The bootstrap opens the volatile access mask at `0x823804` using the same AD102
Booter operation demonstrated on the RTX 4090. Its generated Booter source is
byte-for-byte identical between the two tested driver releases. A temporary
module performs this step and intentionally returns an initialization error;
the script then resets the GPU and reloads the original installed module.
No installed module or firmware file is replaced. No OTP fuse is programmed.

The selectors are `0x82381c` / `0x823820`: stock `0x40803088` / `7`, enabled
`0x88888888` / `8`. Some enable attempts caused Xid 62 management-firmware
errors despite correct, faster CUDA results. Avoiding pre-driver overrides was
not sufficient to fix this reliably. Earlier reports that the helper's startup
sequence was stable were contradicted by subsequent repetitions. An empty CUDA
context and a warmup in a separate child process were also insufficient.
The arithmetic and sustained-runtime tests use a genuinely active cuBLAS context
retained across the selector change. Leaving the enabled selectors unchanged
through CUDA teardown passed. Writing the stock words afterward, while the normal
driver/management firmware was still loaded, immediately caused Xid 62 and NVML
status 27. Use restore.sh: it unloads the driver before writing stock selectors.
Results from the controlled sequence do not establish the old helper as reliable
across arbitrary initialization or restarts.

Integer throughput can remain latched after writing stock selectors,
so the restore script includes the necessary driver/GPU reset.

The bundled bootstrap module is built for the exact driver/kernel above.
`build-bootstrap.sh` reproduces it from NVIDIA's matching source tag and the
included patch; normal kernel build dependencies and matching headers are
required. It does not install the module. The scripts are scoped to the tested
PCI identity. Behavior after a physical power cycle has not been tested.

## Power and clock investigation

The allowed power range is 100–300 W. A 350 W request is rejected by both
nvidia-smi and direct NVML; the enforced limit remains 300 W. Graphics and memory
VF offset APIs report a 0–0 MHz permitted range; the attempted +30 MHz graphics
offset failed and read back zero. No BIOS was flashed. Power and clock experiments
are separate from the measured Tensor throughput result.

A healthy-management under-load test also requested a 2,520 MHz GPU clock lock.
The request was accepted, but observed SM clocks never exceeded 2,490 MHz.
Clock locking was reset afterward. The ten-second matrix-validation run passed.
Power and clock controls were reset to their defaults. Check the latest validation
results for the final GPU state.

## Expanded numerical and stability validation (2026-10-18)

The CPU-reference suite now covers 96 matrix cases and 1,679,784 output values
per stock/enabled comparison, across FP16, BF16 and explicitly rounded TF32 input
formats. It includes full input mantissas, mixed signs, broad exponent ranges,
all transpose combinations, odd dimensions and Tensor-friendly aligned dimensions.
Every output passed a long-double CPU reference with a conservative FP32 rounding
bound. All enabled outputs were bitwise identical to stock. The first 48 cases
were also repeated after each sustained test and remained identical.

FP16/BF16/TF32 mantissa and range sentinels passed, including the sentinel that
separates FP32 accumulation from FP16 accumulation. Native FP8, INT8 and INT4
kernels separately checked 2,326,528 outputs each with zero errors; those inputs
are patterned, not the randomized full-reference suite above.

A five-minute arithmetic load completed 258,000 4096-square GEMMs, sampling one
complete output per 1,000 GEMMs: 4,328,521,728 values checked. A subsequent
one-minute run checked every output of all 50,000 GEMMs: 838,860,800,000 values.
Neither had arithmetic mismatches, but both first harnesses caused Xid 62 during
cleanup by writing stock selectors with the normal driver still loaded. Their
compute-pass records are not whole-system stability passes.

A corrected one-minute run checked every output of 51,000 GEMMs:
855,638,016,000 values, zero mismatches. CUDA teardown left the enabled selectors
unchanged; subsequent independent CUDA processes retained approximately
331 FP16/BF16 TFLOP/s, 165.5 TF32 TFLOP/s, 653.7 FP8 TFLOP/s,
691.6 INT8 TOPS and 1,385.8 INT4 TOPS, with correct outputs. The entire corrected
run and fresh-context checks added no kernel log entries. Management remained
responsive, and both volatile ECC counters were zero before restoration.
Driver-unload/reset restoration then returned the selectors to stock and healthy
2,490 MHz / 300 W management controls. Peak sampled temperature across the longer
runs was 58 C. This is a preliminary test, not an hours-long reliability result.

One warm 4096-square cuBLAS comparison illustrates the workload limitation:

| Input format / FP32 accumulation | Stock TFLOP/s | Enabled initially | Enabled after load |
|---|---:|---:|---:|
| FP16 | 132.44 | 140.11 | 133.45 |
| BF16 | 135.04 | 139.22 | 134.16 |
| TF32 | 79.11 | 104.36 | 101.93 |

These use five timed batches of 100 GEMMs, following 30 warmup GEMMs, unlike the
shorter measurements earlier in this document. The approximately 1.9x native
instruction gain is real; an application need not retain that gain, especially
under sustained board-power constraints. This run's FP16/BF16 GEMMs were roughly
unchanged after warming, while TF32 retained about 29% improvement.

Detailed logs are in results/deep-validation/. Reproducible corrected test
sources are validation-source/clean_lifetime.cu and aligned_reference.cu,
both including correctness_sustained.cu. They require CUDA/cuBLAS 12.2, the same
L40 BAR access mask/bootstrap, and the previously installed native test binaries.
They intentionally leave the selectors enabled on successful exit; restore stock
using restore.sh, never live stock selector writes.
