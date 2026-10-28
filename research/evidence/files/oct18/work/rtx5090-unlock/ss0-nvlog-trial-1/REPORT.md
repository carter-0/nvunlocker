# Final SS0/NVLOG replication: no new PrivRing record

The final bounded SS0 replication again produced unchanged readback and native throughput. The added diagnostic captures showed **byte-identical RM log buffers before the write, immediately after it, and after the explicit original-value restoration**. No new address-bearing PrivRing record identifies `0x82381c` in this observation window.

This yields no positive evidence of a logged bus rejection. It does not prove that the underlying write succeeded, nor exclude a silent software path or an unlogged hardware rejection. No further same-route write was attempted.

## Precise ordering and scope

The main process retained the same normal RM device client throughout:

1. Pinned native baseline probe and exact selector-0 preimage READ32 (`0x73776045`).
2. Raw NVLOG baseline capture.
3. One exported ordinary-API WRITE32 of `0x88888888` at `0x82381c`, full low AND-not mask `0xffffffff`; RM and per-op status zero.
4. Raw NVLOG capture immediately after the API returned, before readback or CUDA.
5. READ32 returning `0x73776045`, then the native post-request probe.
6. Independent guardian's explicit WRITE32 of original `0x73776045` and verification.
7. Main verification, post-restoration raw NVLOG, and post-restoration native probe.

The post-request capture hook was invoked about 0.58 microseconds after the API returned; that timestamp marks the hook invocation, not the later firmware-buffer read inside the helper. Each helper completed in approximately 64 milliseconds. The three capture subprocess groups had independent GNU timeout deadlines (4 seconds plus 1-second kill escalation), within the reviewed 45-second main / 60-second guardian budget. Active guardian properties were captured before the write; the normal-completion path finished successfully.

All register operations were restricted to selector 0. No selector 1, other register, raw MMIO, FSP traffic, assertion setting, privilege/allowlist setting, firmware, driver/module, or NVreg parameter was changed.

## Log comparison

Both RM copies in every capture match SHA256:

`3bd276b682572b428746f61c714e6d0d772658be5e7499419b6d97debfbd31e3`

Each contains 61 records / 213 words and parses cleanly back to counter zero. The entire buffers and initialization timestamps match, confirming the intended same-initialization comparison. All 36 raw-buffer hashes match their capture manifests.

The pre-existing PrivRing record remains unchanged in all captures:

- Metadata `0x202b4788`: arguments `[0, 0x137200, 0, 0x11252215, 0xbadf5128]`.
- Metadata `0x202b47a0`: arguments `[0, 0x11, 2, 0x15]`.

These were already present in the baseline. They cannot be attributed to the test write. There are no appended RM records after either the test or original-value write, and no record argument equals the target address `0x82381c`.

## Functional and final-state checks

Median observed SM-span FLOPs per cycle:

| Mode | Before | After request | After original-value write |
|---|---:|---:|---:|
| FP16 / FP16 | 841.199128 | 839.516145 | 839.360629 |
| FP16 / FP32 | 478.588385 | 478.620515 | 478.620152 |
| BF16 / FP32 | 481.906752 | 481.527472 | 481.526370 |
| TF32 / FP32 | 239.948351 | 239.919942 | 239.920246 |

All three phases preserve exact FP32 accumulation (`1025.00390625`, zero maximum error) and pass the twelve native-format samples. Main and independent guard confirm the original word; restored performance matches the baseline. Driver parameters are byte-identical and no new Xid appears.

## Artifacts

- Immutable archive: `../ss0-nvlog-trial-1.tar.gz`
- SHA256: `4eebae3dd6ba46b34e491acedd4175dfcc0fade960adfe182b21aada54387964`
- `raw-before-request/`, `raw-immediately-after-request/`, `raw-after-restore/`: raw buffers, manifests and parsed records.
- `rm-comparison.json`, `analysis-summary.json`: comparison and validation results.
- `trial-result.json`, `guard-result.json`: exact transaction descriptors, statuses and hook times.
- `executed-source/`, `executed-sha256.txt`: exact reviewed hooks, guardian and capture code; canonical probe SHA256 remains `e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0`.
- `guard-active.txt`, `guard-journal-after.txt`, `guard-final.txt`: live timeout settings and completed service evidence.

The prior SS0 and SS1 experiment artifacts were preserved separately.

An independent verifier matched all six RM raw buffers, independently parsed 61 records / 213 words without wrapping, confirmed the unchanged pre-existing `0x137200` record and absence of any appended record, unpacked all eight transactions, and recomputed the exact precision results and all median rates. Receipt: `work/firmware-config-audit/fsp-state-report/ss0-nvlog-trial-verification.json`. The unchanged log still does not identify where the write was discarded.
