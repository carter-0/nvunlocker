# RTX 5090 Tensor throughput unlock

**Working on the authorized GB202 RTX 5090 VM, 2026-10-18.** The final state is unlocked with the stock NVIDIA 580.95.05 driver and healthy PMU. This is a measured FP32-accumulation throughput unlock, separate from the earlier FP8 optimization retained in `fp8/`.

| Final matched WMMA test, dense FP16 inputs / FP32 accumulation | Stock | Unlocked |
|---|---:|---:|
| TFLOP/s | 247.561 | 491.072 |
| FLOPs per participating SM cycle | 511.378 | 1021.567 |

That is **1.984x elapsed-time throughput and 1.998x per-clock throughput**. An earlier unlocked run reached 503.636 TFLOP/s; clocks were not fixed. All 1,392,640 stored output values were checked on each of the final three measured runs per state. The timing loop executes real `HMMA.16816.F32` instructions.

The separate native CUDA benchmark improves from 490.342 to 905.947 FLOPs/SM-cycle for FP16/FP32, 490.328 to 905.934 for BF16/FP32, and 245.190 to 452.689 for TF32/FP32. Its accumulation-reset overhead limits the observed speedup to approximately 1.847x. FP16 accumulation remains essentially unchanged at 961.5 FLOPs/SM-cycle.

| cuBLAS square GEMM, FP16 inputs / FP32 accumulation | Stock TFLOP/s | Two unlocked captures, TFLOP/s | Observed gain |
|---|---:|---:|---:|
| 2048 | 163.930 | 287.404–297.435 | 75–81% |
| 4096 | 223.057 | 294.539–302.377 | 32–36% |
| 8192 | 242.282 | 310.807–310.968 | 28% |

These are resident-buffer CUDA-event timings. Application gains depend on the workload; the peak instruction-rate improvement is not a promise of doubled application performance.

## BF16 comparison requested against B200 / GB200

Four captures alternated stock, unlocked, stock, unlocked with the same 2400 MHz GPU clock target and 600 W default power limit. Telemetry usually reports 2392 MHz, but actual sampled clocks range from 2265 to 2392 MHz and droop more under unlocked load. The table averages the two captures in each state. All operations are dense BF16 input with FP32 accumulation; output storage precision is specified separately.

| Operation | Stock TFLOP/s | Unlocked TFLOP/s | Gain |
|---|---:|---:|---:|
| BF16 WMMA instruction loop | 206.35 | 404.30 | 1.96x |
| cuBLAS 2048 cubed, FP32 output | 139.47 | 246.20 | 1.77x |
| cuBLAS 4096 cubed, FP32 output | 150.68 | 282.35 | 1.87x |
| cuBLAS 8192 cubed, FP32 output | 197.05 | 372.74 | 1.89x |
| cuBLAS 16384 cubed, FP32 output | 204.18 | 375.60 | 1.84x |
| cuBLAS 8192 cubed, BF16 output | 197.88 | 382.40 | 1.93x |

The default cuBLAS path and a separate cuBLASLt heuristic search were both measured. Up to 32 candidates were requested; this library returned 2–3 supported candidates for the larger shapes. The selected cuBLASLt candidates did not materially improve on default cuBLAS. BF16-output candidates using reduced-precision split-K intermediates were excluded. Normal cuBLAS also disallows reduced-precision reductions.

All 80 GEMM checks pass: each 256-square result is checked completely against a CPU FP64 reference, and each larger result has 128 reference entries. The sampled output hashes match across all four captures. BF16-specific sentinels pass for FP32 accumulation precision and for operands 2^80 and 2^-80, which FP16 cannot represent. The instruction benchmark checks all 1,392,640 stored values per measured run. Automatic GPU clocks were restored and the card was left unlocked.

NVIDIA's [GeForce architecture whitepaper](https://images.nvidia.com/aem-dam/Solutions/geforce/blackwell/nvidia-rtx-blackwell-gpu-architecture.pdf), pages 46–48, lists stock 5090 dense BF16/FP32 at 209.5 TFLOP/s at 2407 MHz. Removing the measured twofold rate restriction gives approximately **419 TFLOP/s at that same advertised clock**. This is an inference from the observed rate change, not an official unlocked product specification.

NVIDIA's [HGX specifications](https://www.nvidia.com/en-us/data-center/hgx/) list 36 sparse BF16 PFLOP/s for eight B200 GPUs: dividing by eight GPUs and two for sparsity gives **2250 dense TFLOP/s per B200**. The [GB200 specification](https://www.nvidia.com/en-us/data-center/gb200-nvl72/) lists 10 sparse PFLOP/s for its two GPUs, giving **2500 dense TFLOP/s per GPU**. These server numbers are specifications; no B200 or GB200 hardware was benchmarked here.

Thus the unlocked 5090 has roughly 19% of B200's nominal dense BF16 peak, or 17% of the per-GPU GB200 figure. This restriction appears exhausted near the expected 1024 FLOPs/SM-cycle tier. A hypothetical increase from 170 enabled SMs to the die's full 192 would add only 12.9% at the same clock; no such SM unlock is established. Using the quoted $30–40k B200 price solely for illustrative peak compute-per-dollar arithmetic gives an unlocked-5090 break-even price of about $5.6–7.4k, before memory capacity, interconnect, system costs, or application utilization.

Raw data, source, telemetry, and calculated summaries are in `bf16-comparison/`.

## Mechanism

Blackwell's PMU firmware still supports the legacy VFE `SINGLE_SENSED_FUSE` variable type (7). Its indexed-register descriptor writes an index value to a supplied index register before reading a data register. The current BIOS normally uses the newer fuse-by-ID type (13).

The bootstrap watches the shared PMU performance table during a normal driver reload. After observing a freshly zeroed buffer and an exact match for the complete original variable, it substitutes a scratch-only type-7 descriptor for variable zero. That variable has no dependent equations or other dependent variables. Once initialized, its descriptor can be updated through the ordinary PMU board-object group command. This provides a PMU-issued write to the volatile tensor speed selectors.

The working values are SS0 `0x88888088` at `0x82381c` and SS1 `0x8` at `0x823820`. Requesting SS0 `0x88888888` reads back `0x88888088` on this card. The original values are `0x73776045` and `0x5007`. The access mask at `0x823804` remains `0x80842bcf`: no mask change was needed. Installed driver and firmware files were not patched, and no ROM or OTP programming was performed.

## Tested commands on the existing VM

The source and controls are installed at `/root/tensor-unlock/pmu-unlock`.

```sh
bash /root/tensor-unlock/pmu-unlock/control.sh status
bash /root/tensor-unlock/pmu-unlock/control.sh restore
bash /root/tensor-unlock/pmu-unlock/control.sh enable
```

`restore` restores the original selector values and stock throughput. `enable` reapplies the unlock while the initialized helper exists. Both were tested with the shipped scripts. They restore the variable's scratch-only descriptor after each selector operation; the helper remains in the current PMU session.

To initialize the helper after a normal driver start, with the GPU idle:

```sh
bash /root/tensor-unlock/pmu-unlock/control.sh bootstrap
bash /root/tensor-unlock/pmu-unlock/control.sh enable
```

Bootstrap unloads and reloads the stock driver and compiles its small monitor with GCC. It succeeded twice, including from the packaged directory. The utility is pinned to this card's UUID, driver, PCI location, original table bytes, and framebuffer layout. It is not yet a portable installer for arbitrary RTX 5090s. A physical host power cycle has not been tested.

## Validation included

- Original, restored, and reapplied selector readbacks and performance measurements.
- FP32 precision sentinel: 1025.00390625 exactly, while the FP16 control returns 1024.
- 22,282,240 native output values checked per main measurement phase across FP16, BF16, and TF32 modes.
- Forty full matrix comparisons against an independent scalar FP64 reference, covering 2,404,488 output values, all exact.
- 120.369 seconds of load: 248,000 GEMMs, with 248 complete final outputs compared, no errors. Intermediate outputs within each 1,000-GEMM batch were overwritten and were not individually checked.
- Full cuBLAS output hashes identical across unlocked, restored, and reapplied captures for all three matrix sizes.
- Final PMU heap query succeeds, PMU error status is zero, and the final selector state is unlocked.

Raw results are in `validation-pmu/`. CUDA validation sources and the working controller sources are in `pmu-unlock/`. The WMMA benchmark files are in `validation-pmu/wmma/`; its Python runner uses the existing VM's tinygrad environment. The independent CUDA benchmarks can be built with CUDA 12.8 and `nvcc -O3 -arch=sm_120`, linking cuBLAS for `tensor_probe.cu` and `validate.cu`.
