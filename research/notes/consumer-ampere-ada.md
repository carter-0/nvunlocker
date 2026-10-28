# RTX 3090 and RTX 4090

## RTX 3090: completed tensor experiment

Tested identity: GA102 RTX 3090, 82 SMs, 24 GiB, PCI `10de:2204/10de:1454`, VBIOS `94.02.59.00.DD`; Ubuntu 22.04.5, kernel `6.8.0-59-generic`. The installed open driver was `580.95.05`; the temporary Booter module was built from `580.159.03`. CUDA 12.8 / cuBLAS 12.8.4.1 supplied the independent benchmarks.

The port of bendy2's CMP90HX Booter work opened the protected feature-register gate. The experiment then wrote the volatile speed selectors to `0x88888888` / `0x8`, unloaded the bootstrap, performed FLR and returned to the original driver. This changed affected tensor issue rates without ROM flashing or OTP programming.

| Dense workload | Stock | Enabled |
|---|---:|---:|
| Native FP16→FP32 accumulation | 72.24 TFLOP/s | 139.32 TFLOP/s |
| Native FP16 accumulation control | 144.23 TFLOP/s | 143.75 TFLOP/s |
| cuBLAS 2048³, FP16→FP32 | 59.30 TFLOP/s | 89.24 TFLOP/s |
| cuBLAS 4096³, FP16→FP32 | 62.89 TFLOP/s | 119.84 TFLOP/s |
| cuBLAS 8192³, FP16→FP32 | 77.49 TFLOP/s | 119.33 TFLOP/s |

Final reapplication reproduced 139.55 native and 119.84 4096³ cuBLAS TFLOP/s. Restoration returned native FP32 accumulation to 72.24. Clocks varied; a requested clock lock was not honored. The unchanged FP16 control, reversible measurements, instruction inspection and RM rate queries are the supporting controls.

Validation covered 40 complete matrix comparisons / 2,404,488 values against an independent scalar FP64 reference. A 120.937-second run executed 102,000 GEMMs, checking 102 full final outputs; it did not check every intermediate result. Recorded maximums were 81°C and 350.36 W, with a pre-existing 370 W limit. Full cuBLAS output hashes matched, and CPU reference samples passed.

Two complete bootstrap runs succeeded, one after a gate-relock probe. The open gate survived the tested FLR. Writing its old mask back did not reproduce the original security state; restoration therefore means original selectors/throughput and driver, not guaranteed restoration of every permission bit. Physical power-cycle persistence and other boards/drivers were not tested.

Source and evidence: [original record](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/README.txt), [bootstrap patch](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/rtx3090-58015903-experiment.patch), [controller](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/unlock.sh), [CUDA benchmark](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/tensor_probe.cu), [validation source](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/validate.cu), [results](../evidence/files/oct18/outputs/rtx3090-tensor-unlock/evidence/), [recovered VM files](../evidence/vm-backups/rtx3090/).

## RTX 4090: validated tensor result

Tested identity: AD102 RTX 4090, 128 SMs, driver `575.51.03`, VBIOS `95.02.3C.00.4E`. A later AD102 Booter/source investigation used other driver trees; do not merge those identities into this measurement record.

Native FP16/BF16 inputs with FP32 accumulation, and TF32, gained about 1.888× per clock. FP16 accumulation stayed unchanged. Selectors `0x82381c/0x823820` changed from `0x41102053/0x4` to `0x88888888/0x8`.

| cuBLAS square GEMM | Stock TFLOP/s | Enabled TFLOP/s | Gain |
|---|---:|---:|---:|
| 2048³ | 156.80 | 176.60 | 12.63% |
| 4096³ | 152.17 | 219.66 | 44.35% |
| 8192³ | 172.57 | 183.20 | 6.16% |

Each is a median of three run medians, with 15 CUDA-event timings per run. Clocks were not fixed. Stock/enabled/restored/reapplied captures passed, hashes matched and 128 CPU reference entries per case had zero error. Each full phase checked 40 matrices / 2,404,488 values against a scalar FP64 GPU reference and at least 120 seconds of load. The final reapplied run checked 1,357 complete outputs from 135,700 GEMMs: 1%, not all outputs. Eight additional format/precision tests closed weaknesses identified in the earlier audit.

The curated selector package assumes this card's access mask is already open. Its scripts do not open the mask and do not constitute a cold-start installer for arbitrary 4090s. The larger archive separately preserves the AD102 bootstrap candidate, source patches, static ROP checks and first-fire records. Keep that distinction when presenting the implementation.

The guarded runner arms recovery and only commits an enabled state after validation. Seventeen inert recovery-control tests covered success/failure paths. The last recorded tensor result left the normal driver and persistence service active. Full topology experiments later failed and are documented [separately](other-attempts.md).

Source and evidence: [package](../evidence/files/oct18/outputs/rtx4090-tensor-unlock/README.md), [independent audits](../evidence/files/oct18/outputs/rtx4090-tensor-unlock/audit/), [volatile-selector working tree](../evidence/files/oct18/work/ada-volatile/), [recovered VM files](../evidence/vm-backups/rtx4090/).

## Attribution

The GA102 bootstrap derives from [bendy2/cmp90hx](https://github.com/bendy2/cmp90hx), examined at `ca62a90451b2166f87b1c833f19ec8da4703bed5`. The research also examined [WildFlash1st/cmp90hx-unlock](https://github.com/WildFlash1st/cmp90hx-unlock) at `76940ae583281daa2b883518a2e89b56c11d3a46`, the related register comparison linked in the original 3090 record, and NVIDIA's matching open-module tags. The local ports, orchestration, validation and recovery code are retained with their original headers and provenance.
