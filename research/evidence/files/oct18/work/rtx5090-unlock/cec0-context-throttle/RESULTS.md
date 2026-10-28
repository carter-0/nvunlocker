# CEC0 THROTTLE_SM on RTX 5090

The published per-context `THROTTLE_SM.MULTIPLY_ADD` method has a clear scalar-FFMA effect on this RTX5090, but did not unlock FP16/BF16 input Tensor instructions with FP32 accumulation. Setting the field to1 reduced scalar throughput by about40%; a subsequent fresh context recovered the original scalar rate. Setting it to0 matched the omitted-method baseline.

These are native SM120 cubins launched through tinygrad's ordinary NVIDIA kernel-driver/RM interface, in a fresh process/context per arm. No firmware, NVIDIA module, global register, driver parameter or system library was changed in this experiment.

| Mode | Omitted method | Value0 | Value1 | Fresh omitted after1 |
|---|---:|---:|---:|---:|
| FP16→FP16 Tensor |470.63|470.51|470.18|470.22|
| FP16→FP32 Tensor |241.58|241.76|243.14|241.72|
| BF16→FP32 Tensor |241.80|241.49|242.77|241.66|
| TF32→FP32 Tensor |120.86|120.95|121.63|120.98|
| Scalar FFMA |72.88|72.62|44.24|72.44|

Values are median source/logical TFLOP/s over five timed samples, same binary per mode,680 CTAs of128threads,8191iterations. GPU timestamp intervals include full-kernel execution and output stores. These are measurements of this harness, not an intrinsic issue-rate claim. The scalar prologue has compiler-shared work; comparisons use identical cubins.

Per-SM clock intervals corroborate the scalar effect: median summed-span scalar metric was151.804 before,151.814 at0,90.574 at1,151.812 in the fresh omitted context. This metric uses each participating SM's first CTA start to last CTA end, then sums those spans; it is not an assumption of synchronized clocks across SMs. Sparse virtual SM IDs are allowed. The small (<1%) Tensor changes do not approach the target twofold FP32-accumulation improvement.

## Validation and scope

Every launch refills output with an A5 pattern, then checks every numerical output against an exact independent expression, all CTA timing markers and positive intervals, and an untouched64-byte trailing canary. Three separate numerical sentinels distinguish FP32 accumulation (1025.00390625) from FP16 accumulation (1024). Raw output files and timings are retained for all successful launches, including load and warmup.

Each full arm has64 launches: eight kernels (five throughput modes and three sentinels), each loaded once, warmed twice and measured five times. The ordinary method packet is `[0x200121ff,0 or1]` on the same CEC0 compute FIFO. Method submission completes before measured work. The backend requests its ordinary CUDA performance boost at context construction in every arm; clocks were not fixed. No bit readback is available; the scalar behavior is positive functional evidence, and does not establish an undocumented Tensor policy mapping.

Driver parameters, GPU identity, process lists, dmesg and driver status are recorded before/after each arm. The runner uses an independent shell timeout with process-group termination. The final phase runs the previously pinned canonical CUDA precision probe and records stock driver/idle-process health. Independent evidence audit is recorded separately when complete.

## Reproducibility and early controls

The final source is `native_probe.cu`, final build metadata is `build/audit.json`, runner is `run_context.py`, wrapper is `trial_one.sh`. `EXECUTED_SHA256SUMS` and `EVIDENCE_SHA256SUMS` preserve actual remote files.

Tinygrad is pinned to`ae0d6439cd82fbfd7b6e67a915d134f6b0869b73`. Runtime selection is `DEV=NVK+NV:CC`, `HCQ_RUNTIME_DEV=CPU:CLANG`, with Clang15 packages extracted only under the experiment directory. Python3.12 also resides only in that directory. No package was installed into the system.

Initial controls identified and fixed three harness issues before method submission:

1. Uniform scalar operands compiled to UFFMA. The corrected operand depends on lane parity; final SASS contains112 scalar FFMA instructions and no UFFMA. The original build is preserved.
2. The renderer selector is`CC` for NVCCRenderer, not`NVCC`. LLVM15 also rejected a generated CPU queue-stub pointer conversion, so the existing supported Clang C path was used. Both failed startup controls are retained.
3. Tinygrad does not populate nvcc's implicit`gridDim.x` slot at cbuf0+0x370. A first no-method launch passed all three precision sentinels but failed the timing trailer check. The final kernel takes an explicit third int32 block-count parameter; its ABI is pointer@0, iterations@8, block count@12 after the0x380 driver area. The final SASS has no0x370 access. The failed numerical/control logs and previous source/build are preserved. The failed raw bench buffer was not saved by that earlier runner; its exception records the untouched A5 trailer.

The final eight cubins have one entry apiece, the intended HMMA/FFMA forms, no local-memory spills, and audited parameter banks. Tinygrad over-reserves shared memory by1024bytes relative to the cubin metadata; this is common to all arms, and parity with the CUDA runtime's exact occupancy is not asserted.

## Evidence bundle and interpretation boundary

The complete raw evidence archive is`context-evidence-all.tar.gz`, SHA256:

```
82b65da42b3a840202b66c7f665844036f33ed135a3ba9ed93b164d059ce6ee0
```

The device was RTX5090/GB202, UUID`GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, driver580.95.05. The final ordinary CUDA probe also retained the exact FP32 sentinel. The VM was left idle with its original driver parameters. The archive contains successful-arm raw data, source snapshots, explicit packet values/timestamps, before/after health, build metadata and file manifests. It does not include the workspace-only Python/Clang runtimes, whose versions/package hashes are separately recorded. `RESULTS.md` and `comparison.json` are derived local reports, outside the archived original evidence.

This closes the specific hypothesis that clearing CEC0`THROTTLE_SM.MULTIPLY_ADD` exposes the missing Tensor FP32-accumulation rate on this card under these conditions. The scalar positive control makes this more informative than a submission that produces no measurable change anywhere. It does not prove that every per-context policy is exhausted, that the two boolean states were read back, or that a different signed firmware/driver/SKU combination cannot behave differently. No further method repetitions or global-selector writes were performed.

## What evidence would justify the next FP16/BF16 step

No new source-supported Tensor-rate setter emerged from this launch work. The adjacent named performance methods alone do not establish a Tensor effect and are not sufficient justification for speculative method values.

Two concrete evidence gaps remain worth resolving:

- **Identify the actual filter at the previously traced selector write.** The existing GB202 GSP analysis reaches the32-bit window writer and an unlogged register-filter path; its exact runtime callback/condition for selector offset0x381c is not positively established. Resolving that table/callback statically, or obtaining a supported diagnostic that names the condition, would distinguish a policy-suppressed write from another silently ineffective store. Successful RM status plus unchanged reads has not supplied that distinction.
- **Obtain a matched high-rate GB202 comparison.** The same exact cubins and driver on an RTXPRO6000, accompanied by ordinary read-only chip/selector observations, would establish the measured full-rate behavior and which exposed policy state differs. A difference would be a lead, not proof that the consumer card can change it; unchanged exposed state would redirect work away from those selectors. No such machine was accessed in this experiment.

A future candidate should explain both the exact FP16/BF16→FP32 rate change and unchanged numerical results. The already validated faster FP8 unit-scale path is a separate useful result; it does not satisfy the full FP16/BF16 accumulation target.
