# Final RTX 4090 reapplication and application-timing audit

The saved final reapplication passes the repeated native-probe, full-correctness, format, integrity, and final-state checks. The journal records `COMMIT_PASS` followed by successful service deactivation at 16:15:10 UTC on 2026-10-18. The later 16:15:52 snapshot retains both candidate words with NVIDIA driver 575.51.03 and persistence enabled.

## CUDA-event cuBLAS application results

These are dense square GEMMs with FP16 inputs, FP32 accumulation and output, alpha 1, beta 0, no transpose, and reduced-precision reduction disabled. Each program run uses five warmups and reports the median of 15 individual CUDA-event timings per shape. The table takes the median of three program-run medians per state. Rates are independently recomputed as `2 × N³ / event time`.

| N | Stock median ms | Unlocked median ms | Stock TFLOP/s | Unlocked TFLOP/s | Gain |
|---:|---:|---:|---:|---:|---:|
| 2048 | 0.109568 | 0.097280 | 156.80 | 176.60 | 12.63% |
| 4096 | 0.903168 | 0.625696 | 152.17 | 219.66 | 44.35% |
| 8192 | 6.371328 | 6.001664 | 172.57 | 183.20 | 6.16% |

The FLOP counts are 17,179,869,184; 137,438,953,472; and 1,099,511,627,776 for N=2048, 4096, and 8192. Every printed application rate agrees with the independently recomputed count/time within rounding. Stock and candidate run ranges do not overlap for these three FP32-output cases.

All six FP32-output hashes agree per shape (three stock and three candidate). The hashes are `18052dc964ab6edc`, `49def64b57a40161`, and `ea41171b48509eb3` respectively. Every byte of the final output of each case contributes to its hash. The 128 CPU double-reference samples per case all have exactly zero observed error. Output arrays and the individual 15 timings are not retained.

The sample fractions are 128 of 4,194,304; 16,777,216; and 67,108,864 entries. A matching 64-bit full-output hash is strong evidence of identical stock/candidate bytes, but it is not an independent full-array numerical reference or a cryptographic identity guarantee. The hash is an FNV-style function with a probe-specific initial seed. Only the final output after the timed repetitions is copied and hashed.

These are measured application gains for these shapes and this cuBLAS version. The program ran all stock repetitions before all candidate repetitions, without matching clock state or application-level ABBA pairing. FP16-output controls also varied by shape/state, so do not generalize the table to fixed-clock or universal cuBLAS speedups.

## Independent native throughput and correctness

Legacy `direct_mma` rows in the application benchmark are excluded from all throughput conclusions. Only the unchanged, correctly counted native precision probe supplies the following per-clock ratios.

| Native mode | Final full-candidate / immediate stock |
|---|---:|
| f16_f16 | 0.999999× |
| f16_f32 | 1.887187× |
| bf16_f32 | 1.888113× |
| tf32_f32 | 1.888163× |

The short candidate run and the full-validation native run independently repeat the same rate pattern and pass the FP32 precision sentinel. The FP16 accumulation control remains unchanged per clock.

The final full suite again matches all 60 stock output-manifest fields. Its 40 varied scalar-reference cases check 2,404,488 outputs with zero error. The 4,096-square stress loop executes 135,700 GEMMs in 120.058404 seconds with zero reported errors. It numerically checks 1,357 complete final batch outputs, exactly 1%; the other 99 outputs in each batch are overwritten. The checked 64 MiB output hashes match the stock baseline. This wall duration includes copies and CPU verification and is not used for the CUDA-event table.

All eight supplemental FP16/BF16/TF32 precision, mantissa, and range cases pass before and during the final candidate state. The earlier completed v3 run independently demonstrated the restored stock state. The final run intentionally leaves the candidate state enabled.

## Integrity and final-state evidence

- Archive SHA-256 is `1a7b9ffac65d1cfd1c35883308102bcd0df0f59cb788308f6b8c462105f7d28a`; all 365 archived regular files match the extracted copies. All locally supplied files referenced by the audited manifests match their hashes.
- Native probe sources are now included, and both match the build source-hash manifest. Native executables, SASS/resources, full runtime/invariant fingerprints, and baseline data retain their recorded identities. The application benchmark binary matches `387337c1e662b1219069bed9a3e960a82521c1f2b621f25a31f6e6572a669fdc`; its wrapper and included source are in the archive. This audit does not independently rebuild that binary or disassemble cuBLAS library kernels.
- Module hash records match before/after; the installed module/library bytes remain external to the bundle. Their recorded identities agree with stock, but this audit cannot rehash absent external binaries.
- The candidate, committed, post-hook, final post-startup, and later final-live snapshots have identical recorded registers. SS0 is `0x88888888`, SS1 is `0x00000008`, and feature readout is zero. The existing open access mask remains a precondition, not a security state restored by this work.
- The same invocation passes full validation at 16:14:47.040530 UTC, reports `COMMIT_PASS` at 16:15:10.981813, and deactivates successfully at 16:15:10.983215. The final post-startup snapshot precedes success, and the later 16:15:52.021089 snapshot confirms the candidate state with normal driver/persistence enabled and no recovery action requested.
- The saved kernel journal has 13 messages from 16:12:18.201258 through 16:15:10.492842 UTC and contains no Xid. This is a bounded observation, not a long-term reliability guarantee. Later transient-unit not-found messages are after successful deactivation.

All work in this audit was local and read-only apart from audit artifacts. The JSON records every application row, recomputed rate, hash match, manifest check, source pin, and final-state event. Reproduce with `python3 work/ada-volatile/audit/audit_reapplied_validation.py`.
