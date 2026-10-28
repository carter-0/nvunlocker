# Independent CEC0 context-trial evidence audit

**All 256 full-trial raw buffers pass independent reconstruction. The value-one arm has a clear scalar FFMA slowdown, while the tested FP32-accumulating Tensor modes retain approximately the original half-rate behavior.** Value zero matches the no-method baseline, and a fresh no-method run after the value-one arm restores the scalar result.

The measured scalar response is positive evidence that distinguishes this experiment from an unchanged/no-fault submission. It is not direct readback of the method bit, and it does not establish the behavior of untested opcodes.

## Scope and identity

The evidence is context-evidence-all.tar.gz (source: `oct18/work/rtx5090-unlock/cec0-context-throttle/context-evidence-all.tar.gz`; not bundled here), SHA-256 `82b65da42b3a840202b66c7f665844036f33ed135a3ba9ed93b164d059ce6ee0`, and its extracted tree. All work for this audit was local and read-only with respect to the worker's files. No GPU or VM was accessed by the audit.

The four full arms, in order, are `stock-full-1`, `throttle0-full-1`, `throttle1-full-1`, and `stock-full-2`. Their recorded GPU, PCI identity, driver, and interface agree: RTX 5090, `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, `00000000:00:07.0`, driver 580.95.05, `sm_120`, `NVKIface`, class `0xcec0`.

All use the same audited v3 cubins and runner sources, 680 CTAs, 128 threads per CTA, 8191 source iterations, two warmups, and five measured samples per mode. The source/ABI review is accepted from [PROBE_AUDIT.md](../../nv-launch-route/PROBE_AUDIT.md); this audit did not repeat it. Exact manifest, archive, environment, and process/health findings are in [identity-health.md](identity-health.md).

The archived common wrapper supplies the same device/compiler/backend environment and tinygrad pin. A complete per-process environment and imported-module hash capture is not present. Measurement telemetry reports the same 2580 MHz SM clock and 14001 MHz memory clock, but startup clocks differ and no clock-locking step is recorded; these runs should not be described as fixed-clock trials.

Recorded packets are absent for both stock arms, `[0x200121ff, 0]` for value zero, and `[0x200121ff, 1]` for value one. Packet values were parsed numerically and checked against the requested arm. Their timestamps fall after the eight prepared-program load launches and before every warmup and measurement in the explicit arms.

## Raw reconstruction

The independent [auditor](audit_raw.py) imports no worker code. It reads the binary outputs and independently checks:

- Exact file lengths and SHA-256 hashes, plus the numerical-payload hash.
- Every numerical result against the documented per-mode formula, including FFMA lane parity and all three precision sentinels; every value must be finite.
- All 64 canary bytes, each timing marker, and each strictly positive CTA clock interval.
- Every recorded timing tuple and the worker's SM grouping, span totals, work counts, and summary values.
- Complete measured sample indices/counts, expected CEC0 packet values, and device/interface identity.

Across the four full arms, **222,871,552 scalar output values** pass exact comparison. All **108,800 CTA timing records** pass. There are **no invalid raw samples accepted into the recomputed medians**. Each arm contains 64 raw buffers: eight load launches, sixteen warmups, and forty measured launches, including precision sentinels.

Every one of the 160 full bench launches uses the same 170 SM IDs, 0–169, with exactly four CTAs on each SM. The auditor groups the observed IDs directly; it does not rely on them being dense. Numerical equality, marker/canary integrity, and coverage therefore hold for the value-one slowdown as well as the baseline and value-zero arms.

For each sample and each SM, the audit recomputes `max(end) - min(start)`, then sums those spans across SMs. Work divided by that sum gives the observed FLOPs per participating SM cycle. It never subtracts timestamps from different SMs. Independent full outputs are in [raw-audit.json](raw-audit.json); the derived comparisons and ranges are in [comparison-recomputed.json](comparison-recomputed.json).

## Independently recomputed medians

All medians below use the five measured samples for that arm and mode, excluding load launches, warmups, and precision sentinels. They reproduce the worker's reported medians.

| Mode | Baseline 1, TFLOP/s | Value 0, TFLOP/s | Value 1, TFLOP/s | Baseline 2, TFLOP/s |
|---|---:|---:|---:|---:|
| H16, FP16 accumulation | 470.629 | 470.513 | 470.183 | 470.222 |
| H32, FP32 accumulation | 241.579 | 241.763 | 243.144 | 241.722 |
| B32, BF16 input / FP32 accumulation | 241.804 | 241.487 | 242.772 | 241.656 |
| T32, TF32 input / FP32 accumulation | 120.856 | 120.948 | 121.627 | 120.982 |
| Scalar FFMA | 72.876 | 72.616 | 44.244 | 72.439 |

| Mode | Baseline 1, FLOPs/SM-cycle | Value 0 | Value 1 | Baseline 2 | Value 1 change vs baseline 1 |
|---|---:|---:|---:|---:|---:|
| H16 | 958.463 | 958.465 | 958.508 | 958.474 | +0.0047% |
| H32 | 487.956 | 487.972 | 491.727 | 487.997 | +0.7730% |
| B32 | 488.007 | 487.959 | 491.653 | 487.889 | +0.7472% |
| T32 | 244.007 | 243.977 | 245.781 | 244.004 | +0.7269% |
| Scalar FFMA | 151.804 | 151.814 | 90.574 | 151.812 | **−40.3349%** |

Value-one FFMA elapsed time increases from 0.313056 ms to 0.515648 ms, while its summed SM span rises from 150,287,057 to 251,884,329 cycles. Its median-of-sample-median CTA interval rises from 674,095 to 1,199,817 cycles. Both whole-grid timing and cycle accounting therefore show the scalar slowdown with identical coverage. The whole-grid TFLOP/s reduction is 39.2888%.

The same value-one process provides an additional control: its pre-method FFMA load launch measures **151.8167 FLOPs/SM-cycle**; both post-method warmups measure approximately **90.574** and all five measurements stay there. The subsequent fresh stock arm returns to **151.8122**. This is stronger evidence of a setting-dependent scalar response than the absence of an error alone.

The small Tensor changes should not be described as an unlock or as an exact zero effect. H32/H16 in the cycle metric changes from 0.5091 to 0.5130, far from doubling. H32, B32 and T32 move by less than 0.8% in the cycle metric; the data do not establish why those small shifts occur. The timing span includes bookkeeping and scheduling gaps, so it is not a pure hardware instruction-issue counter.

## Teardown, health, and inference limits

The archived wrapper invokes a fresh Python process for each full arm; all four recorded exits are zero, before/after GPU application lists are empty, and the second stock arm recovers the scalar baseline. The module parameter snapshots match; archived dmesg continuity and health checks contain no new GPU error/fault/timeout evidence. This supports normal teardown and the absence of a persistent performance change in these runs. The archive does not provide a distinct PID/context-ID trace or direct method-state readback; those should not be claimed.

This audit supports the measured result: **the tested CEC0 value-one submission reduces scalar FFMA throughput, while value zero does not remove the tested FP32 Tensor half-rate restriction.** It does not prove that the proprietary default bit is zero, that all Tensor opcodes ignore the method, or that the measured cycle ratio is an intrinsic issue-divider value.
