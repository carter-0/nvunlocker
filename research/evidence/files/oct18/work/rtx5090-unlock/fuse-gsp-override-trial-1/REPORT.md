# Same-initialization GSP readback with both SM override keys

Both SM override values reached their firmware consumers, but the **GSP itself still read the stock selector values**, immediately after initialization and after CUDA, while one normal RM device client remained open throughout. This closes the remaining CPU-view and client-teardown gaps in the earlier registry experiment. It does not prove whether the internal write was suppressed, rejected, or overwritten before the first read.

The actual FUSE base `0x820000` was established independently by runtime PTOP enumeration before this experiment. The driver remained the unmodified stock 580.95.05 module. The only configuration change was the previously tested pair:

```
RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=0x00000008
```

A normal RM root/device/subdevice client was held open through early GSP READ32, raw NVLOG capture, CUDA precision tests, late GSP READ32, and the second raw NVLOG capture. No persistence-mode setting was changed. Both read batches used ordinary `0x20800122`, READ32/global, with zero write masks. The 120-second recovery guard was installed before the driver reload and removed after successful stock restoration.

## Readback

| Actual FUSE-relative offset | Early GSP read | Post-CUDA GSP read | Prior stock GSP read |
|---|---|---|---|
| `+0x40` | `0x00000000` | `0x00000000` | `0x00000000` |
| `+0x3f0` | `0x00000000` | `0x00000000` | `0x00000000` |
| `+0x3804` | `0x80842bcf` | `0x80842bcf` | `0x80842bcf` |
| `+0x381c` (selector 0) | `0x73776045` | `0x73776045` | `0x73776045` |
| `+0x3820` (selector 1) | `0x00005007` | `0x00005007` | `0x00005007` |

All ten operations and both control requests returned success. The meanings of `+0x40`, `+0x3f0`, and `+0x3804` remain unverified on GB202; do not infer an enable/disable action from their inherited candidate names. The selector offsets are positively bound to the GSP callbacks.

## Same-initialization firmware evidence

Both early and late raw RM logs contain:

- Token `0x03030000002971f0`, preceding value `0x0000000088888888`, timestamp `1912455202737760`.
- Token `0x0303000000297208`, preceding value `0x0000000000000008`, timestamp `1912455202750304`.

The entire RM record sequence is identical in the two captures, including the first initialization record and both consumer timestamps. Each contains 62 records / 213 words and parses back to counter zero. This supports the intended single-initialization comparison. Neither token is present after restoring stock settings (60 records / 207 words).

None of the six identified ordinary downstream error/assert tokens appears in these logs: `0x2023ae30`, `0x20282320`, `0x202169b8`, `0x20346f70`, `0x20287a28`, `0x20213508`. The window/filter path still contains unlogged alternatives, so their absence is not evidence that the final store succeeded.

## Precision and restoration

| Mode | Override median block cycles | Restored stock |
|---|---:|---:|
| FP16 / FP16 accumulation | 38,011 | 38,036 |
| FP16 / FP32 accumulation | 69,588 | 69,593 |
| BF16 / FP32 accumulation | 69,290 | 69,291 |
| TF32 / FP32 accumulation | 69,446 | 69,446 |

The exact FP32 sentinel remains `1025.00390625`, versus `1024` for FP16, in both phases. Full default parameter files are byte-identical before/after. The guard is inactive/dead and no new Xid appears.

## Artifacts

- Immutable capture archive: `../fuse-gsp-override-trial-1.tar.gz`
- SHA256: `f2955859871404c5dcf84c2e7133ac2d70234f039e0a124a72a580714acd2688`
- `overrides/result.json`: exact ten read-only descriptors, returned values/statuses, held RM client handles and clean release statuses.
- `overrides/raw-{early,postcompute}/`: original raw buffers, capture manifests, parsed records.
- `raw-restored/`: restored stock log control.
- `analysis-summary.json`: consolidated checks; all 36 raw-buffer hashes verified.
- Sources: `../fuse_override_trial.sh`, `../fuse_override_sequence.py`.

An independent worker directly parsed the raw buffers and unpacked all ten request/response operations. It confirmed identical complete RM buffer hashes early/postcompute (`dbec461d73d968f9c6aae5b25801e411df87e6915e9f0da281aac900d488e828`), the two exact consumer values/timestamps, and all successful unchanged readbacks. Its receipt is `work/gb202-policy-trace/held-client-trial-independent-check.json`.
