# Independent verification of the final SS0 NVLOG replication

The returned RM log buffer is byte-identical before the test, immediately after it, and after original-value restoration. The replication produced no new returned RM log record and no measured throughput improvement. This does not identify where the requested change was discarded.

## Raw log evidence

Each phase's `0007-50534735.bin` is 65,608 bytes, SHA-256 `3bd276b682572b428746f61c714e6d0d772658be5e7499419b6d97debfbd31e3`. Its paired `0008-50534736.bin` is identical as well. Every saved buffer's actual size and hash agrees with its capture metadata.

Independent parsing of the raw RM ring gives architecture 27, implementation 2, format 2, 8,191 ring words, put counter 213, and 61 complete records. There is no wrap or partial oldest record. All three snapshots contain exactly the same bytes, hence the same records. The existing `0x137200` record at word counter 183 is unchanged, including timestamp and arguments; no new `0x82381c` record is present in the returned data.

## Hook timing and experiment scope

The three capture durations, computed from the recorded monotonic timestamps, are 64.008 ms, 64.113 ms and 64.231 ms. The immediate capture hook starts 0.580 microseconds after the recorded API-return timestamp; this is hook entry, not the instant of the later raw-buffer read. The API interval is 284.560 microseconds. Baseline capture ends before request submission. The executed source hashes match the reviewed snapshot, whose ordering places the immediate capture before test readback or post-request CUDA work and keeps the final capture inside the held main RM-client lifetime.

All eight wire descriptors were independently unpacked. There is one test WRITE32 of `0x88888888` and one original-value WRITE32 of `0x73776045`, both at `0x82381c` with full low mask and zero high fields. Six READ32 operations all return original `0x73776045`. Every RM and operation status is zero. Main and guard both report verified original state; the guard uses forced original restoration and completes normally.

## Precision and throughput

Each phase has exactly one FP32 precision sentinel with expected and observed value `1025.00390625`, zero maximum error, and 12 direct samples, three per native mode. Independently recomputed medians match the main report:

| Mode | Before | After request | After original restore |
|---|---:|---:|---:|
| FP16 / FP16 | 841.199128 | 839.516145 | 839.360629 |
| FP16 / FP32 | 478.588385 | 478.620515 | 478.620152 |
| BF16 / FP32 | 481.906752 | 481.527472 | 481.526370 |
| TF32 / FP32 | 239.948351 | 239.919942 | 239.920246 |

After-request changes range from -0.2001% to +0.0067%. Before/after module parameters match byte for byte. The active guard properties are 95 seconds runtime and five seconds stop timeout, and the journal records successful deactivation.

The full archive SHA-256 independently matches `4eebae3dd6ba46b34e491acedd4175dfcc0fade960adfe182b21aada54387964`. Decoded operation records, RM-buffer summaries, the unchanged prior error record, and calculations are in `ss0-nvlog-trial-verification.json`. This verification only read local saved files; no VM or device actions were performed.
