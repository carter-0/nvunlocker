# Offline RTX 4090 precision/throughput audit

The saved evidence supports approximately 1.887× (+88.7%) higher delivered dense FP16/BF16 MMA throughput with FP32 accumulation for `ss0` and `both`, while preserving the tested outputs. The FP16 accumulation control is unchanged. `ss1` alone leaves those modes unchanged and raises TF32 throughput instead. This is evidence for the tested short microbenchmark, not a general application or stability claim.

Warmup samples are excluded below. Each stock reference pools the before and restored samples from the same stage. Rates are mathematical FLOP per SM clock, counting each multiply-add as two operations.

| Stage | Mode | Stock median | Candidate median | Candidate/stock | Candidate dense TFLOP/s |
|---|---|---:|---:|---:|---:|
| ss1 | f16_f16 | 979.042 | 979.042 | 1.000000× | 311.547 |
| ss1 | f16_f32 | 500.047 | 500.027 | 0.999961× | 160.037 |
| ss1 | bf16_f32 | 499.942 | 499.867 | 0.999850× | 159.674 |
| ss1 | tf32_f32 | 249.951 | 471.902 | 1.887978× | 149.857 |
| ss0 | f16_f16 | 979.043 | 979.043 | 1.000000× | 312.315 |
| ss0 | f16_f32 | 500.032 | 943.799 | 1.887477× | 301.404 |
| ss0 | bf16_f32 | 499.955 | 943.797 | 1.887766× | 301.386 |
| ss0 | tf32_f32 | 249.969 | 250.038 | 1.000275× | 80.084 |
| both | f16_f16 | 979.044 | 979.044 | 0.999999× | 312.508 |
| both | f16_f32 | 500.077 | 943.805 | 1.887319× | 301.431 |
| both | bf16_f32 | 499.950 | 943.797 | 1.887785× | 301.364 |
| both | tf32_f32 | 249.942 | 471.900 | 1.888040× | 150.772 |

## What the checks establish

- The source uses dense `mma.sync` with 16×8×16 tiles for FP16/BF16 and 16×8×8 for TF32. 1,024 blocks × 4 warps × 4 chains × 8,191 iterations × 4,096 FLOP gives 549,688,705,024 FLOP per FP16/BF16 launch; TF32 has exactly half. Reported TFLOP/s agrees with these counts and event times. Saved SASS contains the corresponding HMMA formats and loop instructions; no sparse path is involved.
- All 156 launches report 2,097,152 exactly checked finite outputs each (327,155,712 checks total). Source compares every result to `iters × 2^chain / 256` (or `/512` for TF32), using exact equality. The chosen powers of two and 256-MMA reset cadence keep the exercised arithmetic exact and finite. The output arrays themselves were not saved.
- Every one of nine FP32 precision sentinel runs checked 512 outputs: FP32 produced exactly 1,025.00390625 while the FP16 accumulator produced 1,024. The 1.00390625 separation rules out accidental FP16 accumulation for that FP16-input test. BF16/TF32 do not have an equivalent dedicated sentinel in this probe.
- The first FP16 pair is warmup. Subsequent samples use ABBA groups (two groups in each stock phase, three candidate groups). Normalizing each group against the FP16 control gives the same uplift as the direct per-clock comparison. BF16/TF32 each have three samples per phase, collected afterward rather than ABBA-paired against the control.
- `ss1` paired FP16+FP32/control uplift: 0.999959×. Restored/before rates: f16_f16 0.999998×; f16_f32 1.000012×; bf16_f32 1.000173×; tf32_f32 1.000143×.
- `ss0` paired FP16+FP32/control uplift: 1.887461×. Restored/before rates: f16_f16 0.999999×; f16_f32 0.999997×; bf16_f32 0.999965×; tf32_f32 0.999992×.
- `both` paired FP16+FP32/control uplift: 1.887335×. Restored/before rates: f16_f16 1.000003×; f16_f32 0.999965×; bf16_f32 0.999791×; tf32_f32 0.999700×.
- Every launch used all 128 SMs with eight blocks each. Kernel resources are identical across all phases: FP16 accumulation uses 40 registers, other modes 46, all use 512 bytes shared memory. Reported occupancy maxima are 12/10 blocks per SM, above the requested eight.
- All three probe hashes match saved stock SHA-256 `cfb4b93175f3ef7f18ae145a98f9d908c04d0984779042ec9629808d9bd9f6c8`. All four on-disk NVIDIA module hashes match before/after in each stage. Device identities and driver/runtime records remain consistent.
- Each restored snapshot equals its before snapshot for all recorded registers, and all four throughput modes return to their corresponding baseline. Saved NVIDIA status reports the same driver (575.51.03), VBIOS (95.02.3C.00.4E), and GPU UUID. Recovery logs include intermediate cleanup attempts followed by explicit successful stock checks.

## Limits

- One physical GPU in a passthrough environment; one short before/candidate/restored sequence per stage, not independent replication.
- This is register-only repeated MMA throughput with periodic result consumption, not a GEMM/application benchmark or long duration stability test.
- Per-SM rate includes barrier/scheduling/loop/reset overhead. It measures delivered dense mathematical FLOPs per SM clock, not an isolated hardware peak.
- BF16 and TF32 use exact dyadic throughput checks but lack a dedicated precision-sensitive accumulation sentinel; FP32 accumulation is additionally evidenced by SASS.
- No raw per-block timings or output arrays are saved, so the auditor can verify source logic and summary consistency but cannot recompute every timing span or element result.
- Unchanged on-disk kernel module hashes do not prove that every runtime state, firmware byte, or loaded module memory was unchanged.
- Restoration demonstrates saved selector/readout equality and baseline throughput after restoration; it is not a power-cycle persistence test.
- The evidence does not establish the sole causal mechanism of the selector/readout relationship.
- Telemetry has only four samples per candidate stage, all at 2,520 MHz, with 37–44°C recorded. Power is sampled too coarsely to quantify energy efficiency or prove sustained behavior. The clock-derived throughput and unchanged FP16 control are stronger checks against a clock-only explanation.
- Final dmesg snapshots contain earlier initialization failures from prior experiments; no Xid line is present, but these are not clean, stage-delimited health logs.

The JSON summary records sample ranges, pairing, restoration/integrity checks, and SHA-256 of every input used. Reproduce with `python3 work/ada-volatile/audit/audit_precision.py` from the workspace.
