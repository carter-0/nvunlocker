# Consolidated findings

These are the last recorded experimental outcomes available in the collected material. No fresh hardware validation was performed on 28 October. A result on one pinned card/driver is not a compatibility claim for every card with that name.

## Main results

| Hardware / experiment | Recorded outcome | Representative measurement | Evidence |
|---|---|---|---|
| RTX 3090, GA102 | Tensor restriction removed on the tested card | FP16 input/FP32 accumulation 72.24 → 139.32 TFLOP/s; 4096³ cuBLAS 62.89 → 119.84 | [Package](evidence/files/oct18/outputs/rtx3090-tensor-unlock/README.txt), [notes](notes/consumer-ampere-ada.md) |
| RTX 4090, AD102 | Tensor restriction removed with an open selector-access mask | About 1.888× native work per clock; 4096³ cuBLAS 152.17 → 219.66 TFLOP/s | [Package](evidence/files/oct18/outputs/rtx4090-tensor-unlock/README.md), [notes](notes/consumer-ampere-ada.md) |
| L40, first card | Tensor restrictions removed across several formats | FP16/BF16→FP32 175.8 → 331.0–331.1 TFLOP/s; TF32 87.9 → 165.5 | [Package](evidence/files/oct18/outputs/l40-tensor-unlock/README.md), [notes](notes/l40.md) |
| L40, replacement card | Tensor + 350 W + verified 2520 MHz | Sustained 4096³ FP16/BF16 ~136/137 → ~164/164 TFLOP/s from power; ~1% native gain from clock | [Package](evidence/files/oct18/outputs/l40-power-unlock/README.md) |
| RTX 5090, GB202 | Tensor restriction removed using PMU VFE | Matched FP16/FP32 WMMA 247.561 → 491.072 TFLOP/s; 511.378 → 1021.567 FLOPs/SM-cycle | [Tensor package](evidence/files/oct18/outputs/rtx5090-tensor-unlock/README.md) |
| RTX 5090 workstation flag | Actual CUDA DMA-BUF export and GDRCopy integrity passed | Real 2 MiB export; ordinary and virtual-memory GDRCopy allocations validated | [Extended package](evidence/files/oct18/outputs/rtx5090-next-step/README.md), [notes](notes/rtx5090.md) |
| RTX 5090 graphics field | Specialized smooth-line restriction removed | Width 1: 195.9 → 3.55 ms; width 4: 389.3 → 7.93 ms; images identical | [Graphics sources/data](evidence/files/oct18/outputs/rtx5090-next-step/graphics/) |
| RTX 5090 L2 retention | Quota above CUDA's advertised 60 MiB allowance | 80 MiB synthetic stage 0.614 → 0.330 ms; tuned attention stage +12–22% | [L2 report](evidence/files/oct18/outputs/rtx5090-next-step/l2/README.md) |
| A100, two SXM4 80 GB cards | No additional usable memory | Both stayed at 81920 MiB; different disabled HBM sites | [A100 notes](notes/a100.md), [second-run checkpoint](evidence/files/oct20/work/a100-second-checkpoint.md) |
| H100 PCIe 80 GB | No additional usable memory | Later healthy-state checks report 81559 MiB; excluded controllers stayed inaccessible | [H100 notes](notes/h100.md), [checkpoint](evidence/files/oct18/work/h100-hbm/checkpoint.json) |
| RTX 4090 / AD102 topology expansion | No usable extra SMs demonstrated | Some expanded masks read back; initialization watchdogs/hangs prevented validation | [Topology notes](notes/other-attempts.md) |
| RTX 4070 Ti SUPER / AD103 topology expansion | Access primitive ported; no validated expansion | AD103-275 / 66 SMs inventoried; protected writes and WPR tests wedged the VM | [Topology notes](notes/other-attempts.md) |

## Additional 5090 results

| Path | Result and scope |
|---|---|
| Ordinary FP8→FP32 | Existing tensor override raises instruction rate ~1010 → 2040 FLOPs/SM-cycle and tested CUTLASS 4096³ GEMM 412.8 → 684.6–684.7 TFLOP/s. Earlier unit-scale workaround becomes unnecessary on this path. |
| Sparse FP16/BF16→FP32 | ~1022 → 2035 dense-equivalent operations/SM-cycle; sparse BF16 4096³ GEMM 398.3 → 525.0–532.7 dense-equivalent TFLOP/s. |
| INT8 | Tested dense/sparse rates already full with the tensor override off. No additional gain. |
| Deep GL textures | Immutable allocation at depth 32768, with every texel checked; also imported into CUDA. Native CUDA already supported this depth. |
| Offscreen MSAA | 64-sample texture/framebuffer worked versus stock 32; this does not increase EGL surface sample limits. |
| Multiview shaders | Geometry and tessellation paths compiled and rendered both views after workstation enablement. |
| GLX buffer copy | Both copy entry points passed about 2 MiB of verified transfers between contexts within one process. |
| OpenCL kernel attributes | Workstation flag enables shared-memory/L1 preference control. A deliberately sensitive mixed kernel improved ~4.1 → 0.25–0.26 ms; CUDA already has comparable tuning. |
| Vulkan present barrier | Extension and feature/device creation enabled; actual synchronized presentation unverified on the headless surface. |
| GPCMMU parity/ECC | Progress toward initialization and helper-free operation, but protection not established by error injection; no VRAM ECC success. |

The extended [5090 package](evidence/files/oct18/outputs/rtx5090-next-step/README.md) contains the sources, captures and detailed validation behind this table.

## Gains that also work stock

These belong in the dump, but should not be described as newly unlocked hardware:

- FP8 unit-scale instruction workaround: a software/instruction choice, distinct from the later selector change.
- 64/128-byte fetch promotion: selected traversal gains were matched by ordinary CUDA hints and an existing per-context driver API.
- Cacheable pinned host memory: roughly 4× small dependent-read improvement with explicit ownership/cache maintenance; separate ~256 KiB SysL2 behavior, not added VRAM L2.
- Hardware access-counter placement: 320.8 → 113.4 ms on the changing-hot-region example, including movement/event handling. It works with the three main overrides restored to stock.
- OpenCL/GL event interoperation: the failure was a loader-name installation issue; it also works with the workstation flag off.
- Exclusive-process mode and several native shared-memory transfers: already function on stock settings.
- Clock offsets and V/F curves: ordinary tuning, retained separately from restriction removal.

## Claims the evidence does not support

There is no demonstrated A100 96 GiB or H100 sixth-stack unlock; no usable full AD102/AD103 topology; no added physical 5090 L2 capacity; no verified 5090 VRAM ECC; and no NIC-to-GPU RDMA or GPU-to-GPU transfer test. No physical L40S, B200 or GB200 was benchmarked. Comparisons to their advertised specifications in older reports are historical reference calculations.

The near-2× tensor instruction-rate change is not a blanket 2× AI application result. Clocks, power, library kernel choice, output precision, matrix shape and memory movement materially affected the actual GEMM gains. Sparse rates and dense rates must remain labeled separately.
