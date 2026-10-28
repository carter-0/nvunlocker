# Independent verification of the saved SS0 trial

The saved trial shows no performance improvement after the accepted API request. SS0 readback remained `0x73776045`; the independent guard then explicitly requested that original value and verified it. This result does not identify where the requested test change was discarded.

All eight request/response descriptors were independently unpacked as `<BBBB7I`. Exactly one test WRITE32 requests `0x88888888` and one guard WRITE32 requests original `0x73776045`. Both target only `0x82381c`, use GLOBAL type, zero high fields, and low AND-NOT mask `0xffffffff`. The other six operations are READ32; each returns `0x73776045`. Every RM and per-operation status is zero. Returned write-descriptor values were not treated as hardware readbacks.

The main and guard identities match. Main verifies stock word and performance after the guard's original-value write. The guard records `force_original_write=true` and `trigger=main-finished`, with no exception. The saved active-unit properties are 95 seconds runtime and five seconds stop timeout; the journal records successful deactivation. Before/after module parameters are byte-identical.

Each of the three precision files has exactly one passing FP32 sentinel, observed and expected value `1025.00390625`, zero maximum error, and 12 direct samples: three for each mode. Independently recomputed median normalized rates match both the main report and analysis summary:

| Mode | Before | After request | After original restore | Request change |
|---|---:|---:|---:|---:|
| FP16 / FP16 | 841.081830 | 839.721605 | 839.620972 | -0.1617% |
| FP16 / FP32 | 478.590682 | 478.619870 | 478.620515 | +0.0061% |
| BF16 / FP32 | 481.905690 | 481.525554 | 481.525391 | -0.0789% |
| TF32 / FP32 | 239.948676 | 239.920205 | 239.920388 | -0.0119% |

The complete archive's independently computed SHA-256 is `690fcaa12944eda24ad4fb67fb32adb1f1a5ea1b0c3022a4d013bb37b5d7f59b`, matching the recorded summary. Individual input hashes, decoded events, precision records, and computations are in `ss0-trial-verification.json`.

This verification only read saved local files. No VM or device actions were performed.
