# NVIDIA L40 Tensor throughput unlock

Working on `Ubuntu@gpu-host-014.invalid`, NVIDIA L40 / AD102, 142 SMs,
GPU-fe2c01e2-ae03-5430-0d4e-f4a52254290b, PCI `0000:01:00.0`,
10de:26b5 / 10de:169d, VBIOS 95.02.5D.00.01,
normal NVIDIA open driver 580.126.09, kernel 6.8.0-90-generic.
Left enabled on 2026-10-18. No persistent boot service was installed.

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
`0x88888888` / `8`. L40 needs selector initialization before the driver loads, followed by reapplication
after compute initialization. The helper holds a CUDA context while warming and
checking every format, then reapplies the words if initialization altered them.
The tested full restoration/reapplication converged on the second validation pass;
standalone CUDA and OptiX programs subsequently retained the complete faster state. Integer throughput can remain latched after writing stock selectors,
so the restore script includes the necessary driver/GPU reset.

The bundled bootstrap module is built for the exact driver/kernel above.
`build-bootstrap.sh` reproduces it from NVIDIA's matching source tag and the
included patch; normal kernel build dependencies and matching headers are
required. It does not install the module. The scripts are scoped to the tested
PCI identity. Behavior after a physical power cycle has not been tested.
