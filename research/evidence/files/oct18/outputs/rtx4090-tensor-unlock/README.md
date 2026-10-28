# RTX 4090 Tensor throughput result

Validated on the authorized VM at `gpu-host-006.invalid:44523`, GPU UUID
`GPU-147ee936-c7a6-9291-e31b-a100c9b275e5`, AD102/128 SMs,
driver 575.51.03 and VBIOS 95.02.3C.00.4E. The faster state was left enabled
with the normal driver and persistence service on 2026-10-18 at 16:15 UTC.

Dense FP16/BF16 inputs with FP32 accumulation deliver approximately **1.888x**
the stock native per-clock throughput. TF32 also improves approximately 1.888x.
FP16 accumulation is unchanged. The same native executable is used in every
phase, with its precision-sensitive sentinel and all outputs checked.

Real cuBLAS improvements are smaller and depend on matrix size:

| Square GEMM M=N=K | Stock TFLOP/s | Enabled TFLOP/s | Gain |
|---|---:|---:|---:|
| 2048 | 156.80 | 176.60 | 12.63% |
| 4096 | 152.17 | 219.66 | 44.35% |
| 8192 | 172.57 | 183.20 | 6.16% |

These are CUDA-event timings, medians of three run medians with fifteen timings
per run. Clocks were not fixed. Every final full-output hash matches stock;
128 CPU reference entries per case have exactly zero error. This is not a
universal 1.888x application-speed claim.

## Validation and recovery

Stock, enabled, restored, and reapplied full captures pass. Each phase checks
40 complete matrices against an independent scalar FP64 GPU reference
(2,404,488 values) and at least 120 seconds of GEMM load. The final reapplied
run executed 135,700 GEMMs, checking 1,357 entire outputs: **1%** of outputs.
Earlier intermediate outputs in each batch are overwritten, not numerically
checked. Eight additional format tests check precision, mantissa bits, and
BF16/TF32 range in stock, enabled, and restored states.

Independent audits, raw logs, SASS, hashes, sources, and exact tested binaries
are included. Recorded runtime/library fingerprints match. Installed external
module/library bytes are not distributed; their captured hash records agree.

Original selector words and stock throughput were restored and verified before
successful reapplication. The guarded reapplication only leaves the card
enabled after a clean full-validation exit, then verifies again after normal
module and persistence startup. Failed or timed-out owned invocations restore.
Seventeen inert recovery-control tests cover clean success and failure paths.

## Scope and current VM controls

This is a demonstrated result for this physical card with an **already-open
access mask**. The scripts do not open that mask. They change volatile SS0/SS1
at `0x82381c`/`0x823820` from `0x41102053`/`4` to `0x88888888`/`8`, after
unloading the driver, then reset/reload and verify. They do not flash firmware
or program OTP fuses. Performance restoration does not close the pre-existing
mask. Behavior across a physical power cycle is untested. This package is not
a general cold-boot unlock for other RTX 4090 cards.

On the existing VM, restore the original performance settings with:

```sh
bash /root/rtx4090-unlock/volatile-selectors/restore.sh
```

To reapply after restoration, use a unique evidence/unit name and the existing
guarded scripts. Run on the VM with no other GPU clients:

```sh
stamp=$(date -u +%Y%m%d-%H%M%S)
systemd-run --unit="ada-enable-$stamp" \
  --setenv="RUN_TAG=manual-$stamp" --setenv=FULL_VALIDATE=1 \
  --setenv=LEAVE_ENABLED=1 --setenv=GEMM_TIMING=1 \
  --property=RuntimeMaxSec=420s --property=TimeoutStopSec=600s \
  --property=KillMode=control-group \
  --property="ExecStopPost=/bin/bash /root/rtx4090-unlock/volatile-selectors/restore_unless_committed.sh" \
  /bin/bash /root/rtx4090-unlock/volatile-selectors/run_stage.sh both
journalctl -fu "ada-enable-$stamp"
```

The reapplication script expects original selector words at entry. If the
existing access mask is unavailable it refuses to proceed. There is no
automatic boot-time modification.

The RTX 5090 FP16/BF16 goal remains unresolved; its separate FP8 result does
not satisfy that target. The completed RTX 3090 artifacts were preserved.
