# Independent audit of completed RTX 4090 full validation

The completed stock, unlocked, and restored captures pass the saved numerical, integrity, identity, and restoration checks. The native dense MMA probe again supports about 1.888× FP16/BF16/TF32 throughput with FP32 accumulation, while the FP16 accumulation control stays unchanged. The 120-second cuBLAS stress test preserves the checked outputs and returns to stock behavior after restoration.

This audit covers the completed `stock-current` and `both-validation-v3` captures, not the subsequent final reapplication run. All actions were offline reads and local audit output; no GPU, driver, VM, or service commands were run.

## Numerical checks

- Each phase has 40 complete output comparisons against an independent scalar FP64 GPU reference: five shapes, all four A/B transpose combinations, before and after the stress loop. All errors are exactly zero. That is 2,404,488 checked values per phase, or 7,213,464 across the three phases. There are 20 distinct input/shape combinations repeated before and after stress.
- All 60 baseline-manifest entries reconstruct exactly from each phase’s JSON output. All baseline copies agree byte for byte. The entries include device/runtime identity, all 40 small-case FNV hashes, case/element counts, stress parameters, and the stress expected-output hash. Hashes identify float32 output bytes; the full arrays are not retained for independent rehashing.
- Each phase runs a 4,096×4,096 FP16-input/FP32-accumulation cuBLAS stress loop for at least 120 seconds. Every API return and batch synchronization is checked. Exactly 1% of GEMM outputs are numerically checked: the final entire 16,777,216-element output from each 100-GEMM batch. The preceding 99 outputs are overwritten and are not numerically checked.

| Phase | Observed seconds | GEMMs executed | Entire outputs checked | Unchecked intermediate outputs |
|---|---:|---:|---:|---:|
| stock | 120.040679 | 109,500 | 1,095 | 108,405 |
| candidate | 120.020907 | 135,000 | 1,350 | 133,650 |
| restored | 120.100372 | 110,100 | 1,101 | 108,999 |

All three stress runs report zero errors and the same expected-output hash, `fnv1a64:2924f9d2c347e057:67108864`. The large stress baseline is produced by cuBLAS and matched against stock; it is not independently recomputed by the scalar reference kernel. The scalar reference tests are separate.

All eight supplemental FP16/BF16/TF32 format cases pass before, during, and after the candidate state: small increments, mantissa-sensitive inputs, and BF16/TF32 range tests beyond finite FP16. Each case checks 512 outputs, giving 12,288 exact supplemental checks. These close the earlier missing BF16/TF32 precision-sentinel coverage for the tested cases. They do not establish exhaustive correctness for all inputs.

## Throughput, with timing scopes kept separate

The adjudicated tensor throughput ratios use only the unchanged native precision probe, after excluding the initial warmup pair. Rates are dense mathematical FLOP per SM clock.

| Mode | Stock median | Candidate median | Restored median | Candidate / stock |
|---|---:|---:|---:|---:|
| f16_f16 | 979.042 | 979.046 | 979.043 | 1.000004× |
| f16_f32 | 499.971 | 943.795 | 500.026 | 1.887698× |
| bf16_f32 | 499.872 | 943.791 | 499.787 | 1.888066× |
| tf32_f32 | 249.927 | 471.901 | 249.897 | 1.888152× |

The stress loop also completes more work per wall second. These figures include cuBLAS submission, synchronization, a 64 MiB output copy, and a CPU scan of the entire output after every batch. They are not isolated CUDA-event timings of GEMM. The conventional effective TFLOP/s column uses `2 × n³` per GEMM.

| Phase | Whole-loop GEMMs/s | Whole-loop effective dense TFLOP/s |
|---|---:|---:|
| stock | 912.191 | 125.371 |
| candidate | 1124.804 | 154.592 |
| restored | 916.733 | 125.995 |

Candidate/stock whole-loop throughput is 1.233080×; candidate/restored is 1.226970×. These ratios must not be presented as isolated GEMM speedups. Actual cuBLAS CUDA-event measurements are outside this completed bundle.

## Integrity and restoration

- The archive SHA-256 matches `d68055220b76bb297547c1e98ca6813841bf11770131c2d0a2931c066b2e08b1`. All 288 archived regular files match their extracted copies. The later journal supplement is the only local file outside the original archive; its hash is recorded separately.
- All 117 checksum entries whose file bytes are supplied verify. This includes every entry of the three 34-entry evidence manifests, all binary manifests, both source hashes, the supplemental source/binary hashes, and the baseline hashes. The eight before/after module entries name external installed modules; their recorded values agree, but those module files are absent and cannot be independently rehashed here.
- Full runtime fingerprints and invariant fingerprints are byte-identical across all three phases, including executable hashes, ten linked-library hash records, GPU UUID, driver version 575.51.03, VBIOS 95.02.3C.00.4E, kernel, parameters, and NVIDIA module hash record. The externally referenced library bytes are not included; the equality is of captured fingerprint records.
- The two supplied executables hash to the recorded native build. Precision-probe SASS and resource reports are byte-identical across phases and to the build copy. Local probe sources match the build source hashes. The archive itself omits `precision_cycles_probe.cu` and `correctness_sustained.cu`, so it needs those matching workspace sources for a standalone rebuild.
- All recorded before/restored register fields agree, and all four on-disk module hash records agree before/after. Native rates return within 0.017% of stock. This verifies restoration of the recorded performance state; the pre-existing open access mask remains a precondition, not a restored security property.

## Time-bounded telemetry and completion

Each phase contains 476 telemetry samples, approximately 250 ms apart, with matching GPU identity. All samples fall within the recorded phase interval. The windows include setup/reference work as well as stress; the JSON does not log the exact stress-loop start/end UTC.

| Phase | Telemetry UTC window | GPU temperature min/median/max °C | SM clock min/median/max MHz | Power min/median/max W |
|---|---|---|---|---|
| stock | 16:03:50.595–16:05:52.110 | 34/61/67 | 210/2700/2775 | 12.08/342.49/348.18 |
| candidate | 16:06:55.223–16:08:56.590 | 41/62/68 | 1733/2325/2745 | 53.48/334.92/354.27 |
| restored | 16:09:13.115–16:11:14.517 | 50/66/68 | 2520/2685/2760 | 62.58/348.53/352.38 |

Clock, temperature, and power vary during sustained work. These samples support the observed operating envelope; they do not by themselves establish energy efficiency or a fixed-clock application comparison.

The supplied journal records candidate validation passing at 16:09:01.835628 UTC, restored validation passing at 16:11:15.226034 UTC, and successful service deactivation at 16:11:15.777062 UTC on 2026-10-18, all for the same invocation. The later `systemd-final.txt` is a not-found transient-unit snapshot; its default success field is not used as the completion proof.

The dmesg buffer contains no Xid records. Mapping its boot-relative times using the journal’s matching monotonic/realtime timestamps places the historical initialization failures before the v3 run. The v3 window is 16:06:30.629850–16:11:15.777062 UTC, with 17 captured kernel messages, and no Xid. The latest kernel event is at 16:09:05.972384 UTC; the preserved cleanup script captures dmesg after restored validation. Absence of a logged Xid is not proof against every possible hardware failure.

Reproduce the file/manifest/statistical checks with `python3 work/ada-volatile/audit/audit_full_validation.py`. The machine-readable audit includes every checked manifest entry, raw summary counts, source hashes, time windows, and comparison limits.
