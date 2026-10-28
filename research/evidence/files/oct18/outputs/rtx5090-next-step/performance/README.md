# Extra performance on the unlocked RTX 5090

These clock profiles add measured gains on top of the existing tensor unlock. They do not enable additional compute units. The stock 600 W limit and voltage offsets are unchanged.

| Workload | Unlocked, stock clocks | `fast` profile | Gain |
|---|---:|---:|---:|
| Large device copy, 256 MiB per buffer, reads + writes | 1.50 TB/s | 1.77 TB/s | 17.6% |
| BF16 inputs, FP32 accumulation/output, 2048² GEMM | 300.6 TFLOP/s | 328.5 TFLOP/s | 9.3% |
| Same, 4096² | 347.3 TFLOP/s | 378.8 TFLOP/s | 9.1% |
| Same, 8192² | 390.2 TFLOP/s | 419.9 TFLOP/s | 7.6% |
| Same, 16384² | 377.1 TFLOP/s | 377.8 TFLOP/s | Essentially unchanged |

GEMM baselines average the captures before and after the profile. Copy baseline is the restoration capture. Automatic clocks vary with workload; these are application measurements, not a higher per-cycle tensor limit.

The scripts are installed on the current VM:

```sh
cd /root/tensor-unlock/extra-controls
python3 clock_profile.py status
python3 clock_profile.py fast
python3 clock_profile.py default
```

`default` resets the three frequency offsets while retaining the tensor unlock. `balanced` uses +300 MHz core / +1500 MHz memory; `memory` uses only +3000 MHz memory. `fast` uses +300 MHz core / +150 MHz XBAR / +3000 MHz memory. Offsets are volatile and the controller is pinned to this card and driver 580.95.05. It requires the prior helper package at `/root/tensor-unlock/pmu-unlock`, but does not require the temporary PMU helper to be active.

The fast profile passed independent BF16 references and identical before/after output hashes, plus changing VRAM patterns over 32,063,356,928 bytes with 32 full read passes and scattered CPU checks. This was short correctness testing, not long-term stability qualification. A +450 MHz core trial faulted the PMU and was rejected; that does not establish the silicon's absolute frequency limit.

The clock-control layout was adapted from the [LACT implementation](https://github.com/ilya-zlobintsev/LACT/pull/1158) and [original Blackwell clock research](https://www.loong0x00.com/notes/blackwell-independent-clock-domains/), then checked against this R580 firmware's actual dispatch sizes and live readbacks. R610 parameter sizes cannot be used unchanged here.
