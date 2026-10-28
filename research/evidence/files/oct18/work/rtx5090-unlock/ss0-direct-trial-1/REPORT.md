# Direct SS0 experiment: no readback or native throughput change

The actual FP16/BF16 target was tested directly: one ordinary-API WRITE32 of `0x88888888` to selector 0 at `0x82381c`. The request and per-operation status were successful, but GSP readback stayed at the original `0x73776045`, and native FP16/BF16-input FP32-accumulation throughput stayed unchanged. The independent guardian then explicitly wrote the original `0x73776045`, even though the readback had not changed, and post-restoration precision and rates remained stock.

This is a negative result for this ordinary API route on the tested card. It does not establish that the silicon lacks the higher throughput or distinguish a software no-op, hardware rejection, or immediate overwrite.

## Controlled transaction

The card and driver gates matched RTX5090 UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, PCI `10de:2b85`, subsystem `1043:89e3`, 32607 MiB, stock 580.95.05. The FUSE base had already been independently established from its live device-info table as `0x820000`; selector 0 is `+0x381c`.

Across the main process and independent guard there were eight register operations:

- Six READ32 operations, all returning `0x73776045`.
- One test WRITE32 of `0x88888888`.
- One explicit guardian WRITE32 of the original `0x73776045`.

Every operation used global type, and both writes used low AND-not mask `0xffffffff`, zero high value/mask, and only address `0x82381c`. All eight operation statuses and their RM requests returned success. The exact request and response bytes are retained in `trial-result.json` and `guard-result.json`.

No selector 1, other register, raw MMIO, plugin/internal interface, FSP command, allowlist change, NVreg change, driver/module change, or firmware change was used.

## Native functional measurement

The main RM client stayed open across the baseline, test request, post-request measurement, guardian restore, and post-restoration measurement. The canonical native probe was separately pinned to SHA256 `e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0`.

Median observed SM-span FLOPs per cycle:

| Mode | Before | After test request | After explicit original write |
|---|---:|---:|---:|
| FP16 / FP16 accumulation | 841.081830 | 839.721605 | 839.620972 |
| FP16 / FP32 accumulation | 478.590682 | 478.619870 | 478.620515 |
| BF16 / FP32 accumulation | 481.905690 | 481.525554 | 481.525391 |
| TF32 / FP32 accumulation | 239.948676 | 239.920205 | 239.920388 |

All three phases passed the exact FP32 accumulation sentinel (`1025.00390625`, zero maximum error) and all twelve native-format samples. The FP16/FP32 rate changed by approximately +0.006% after the request, and BF16/FP32 by −0.079%, with no gain resembling the target 2× rate. This functional measurement also covers a possible write-only effect that unchanged raw readback alone would miss.

## Guardian and final state

The independent systemd guard held its own normal RM client, verified the original value before readiness, and restored the exact original after the main process finished its measurement. Its write-intent marker was persisted before the test request, so a crash would also trigger an explicit original-value write even if the raw read view remained stock. Normal completion was exercised; the deadline-triggered recovery path was not needed.

Active properties were captured **before the test write**: `RuntimeMaxUSec=1min 35s`, `TimeoutStopUSec=5s`, `ActiveState=active`. The internal restoration deadline was 60 seconds and the main process had a 45-second hard timeout. The main required at least 30 seconds of guardian time before issuing its write. The guard journal shows start at 16:35:46 UTC and successful exit at 16:35:49 UTC.

The guard and main independently confirmed the original word; the main additionally checked restored native performance against its baseline. Before/after driver parameter files are byte-identical. No new Xid appears. The guard service finished inactive/dead with Result=success.

## Evidence

- Full archive including executed sources, guard journal and hashes: `../ss0-direct-trial-1-complete.tar.gz`
- SHA256: `690fcaa12944eda24ad4fb67fb32adb1f1a5ea1b0c3022a4d013bb37b5d7f59b`
- Original first capture archive SHA256: `5c4d16c2864341807d45adc4cc0e7e78bd6cab9eccf238cadce179ee4995a9fd`.
- `analysis-summary.json`: independently unpacked operation count, exact precision and all three rates.
- `executed-source/`: the four exact SS0 scripts used, preserving the separate SS1 scripts and artifacts.
- `guard-active.txt`, `guard-result.json`, `guard-journal-after.txt`, `guard-final.txt`: guardian configuration and execution evidence.

The independent source review covered wire layout, fixed address/two values, forced original restoration, deadlines, atomic result publication, and fallback cleanup. Six local restoration controls passed, including forced original write with an unchanged read view and the read-error recovery case.

An independent evidence audit unpacked all eight transactions, verified the explicit original write, matched all three phases' exact precision and median rates, and checked the complete archive hash. Receipt: `work/firmware-config-audit/fsp-state-report/ss0-trial-verification.json`.
