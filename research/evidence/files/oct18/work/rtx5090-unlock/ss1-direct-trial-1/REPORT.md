# SS1 ordinary register-write experiment: unchanged readback

The single authorized test WRITE32 was accepted by the ordinary RM API, but the immediate GSP readback remained **`0x5007`**, its exact stock preimage, and the subsequent native Tensor measurements remained at stock rates. The experiment produced neither changed readback nor a measurable throughput improvement. Both the main process and independent guard confirmed the original readback state.

## Exact transaction

- GPU: RTX5090 UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, stock driver 580.95.05.
- Actual FUSE aperture previously enumerated as `0x820000`; only SS1 address `0x823820` was targeted.
- Before-write read: `0x00005007`, RM status 0, operation status 0.
- Exactly one test WRITE32: global type, value `0x00000008`, AND-not mask `0xffffffff`, high value/mask zero. RM status 0, operation status 0.
- Immediate readback: `0x00005007`, RM status 0, operation status 0.
- Main final read and independent guard final read: both `0x00005007`.

There was no restore write because the register was already stock. There was no SS0, other FUSE/register, raw MMIO, plugin/internal API, FSP, permission/allowlist, firmware, driver/module, or NVreg modification. API request success is not treated as evidence that hardware accepted the value.

`trial-result.json` preserves every main request/response descriptor. Independent unpacking confirms exactly one WRITE32 across the main and guard events, with the full-word mask in its proper field. All other operations are READ32.

## Guards and probe

A separately managed systemd service held its own normal RM client, verified the stock preimage before exposing readiness, and was prepared to restore exactly `0x5007` after 60 seconds or main completion. The executed wrapper requested a 95-second service runtime limit and 5-second stop timeout. It completed normally on main completion and independently verified stock. The normal-completion path was exercised; an actual deadline-triggered hardware restoration was not needed because the test write did not change readback.

The main process held a separate normal RM client, verified the exact preimage immediately before the write, and checked the guard was active. The wrapper requires a successful guard report, unchanged driver parameters, and bounded final GPU health query before returning success.

The existing generic remote precision binary had an unexpected hash during staging, so it was preserved and not used. The known native probe was copied to separate `ss1_probe_canonical`, SHA256 `e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0`, and its hash was checked before the experiment. The stock NVIDIA module hash was also checked.

Because the test readback did not become 8, no benchmark under value 8 was attempted. Before/after probes confirm stock behavior and exact FP32 accumulation (`1025.00390625`, zero maximum error):

| Mode | Before median block cycles | After stock confirmation |
|---|---:|---:|
| FP16 / FP16 accumulation | 37,974 | 38,266 |
| FP16 / FP32 accumulation | 69,592 | 69,397 |
| BF16 / FP32 accumulation | 69,290 | 69,283 |
| TF32 / FP32 accumulation | 69,446 | 69,203 |

The post-test measurement occurred while the main RM client was still held open, before teardown. This also checks for a performance change that a read-only mirror or write-only latch might conceal. Median observed SM-span FLOPs/cycle were TF32 `239.948959 → 239.920813` (−0.012%), FP16/FP32 `478.588223 → 478.620797`, and BF16/FP32 `481.906507 → 481.526329`. These remain at stock rates. The unchanged readback is therefore accompanied by a negative functional measurement, not used alone to infer the result.

Full driver parameter files are byte-identical. No new Xid appeared. The guard service is inactive/dead with Result=success.

## Evidence

- Immutable capture archive: `../ss1-direct-trial-1.tar.gz`
- SHA256: `bd616fbb771dbaa528ed863d899014dea369230bd2b0009fd6c85753a2d098f4`
- `trial-result.json`, `guard-result.json`: exact descriptors, statuses and stock confirmations.
- `precision-before.jsonl`, `precision-restored.jsonl`: native canonical probes.
- `analysis-summary.json`: independently unpacked descriptor count, health and cycle summary.
- `service-and-source-verification.txt`: supplemental post-exit service query and exact script/probe hashes. The transient unit had already been unloaded (`LoadState=not-found`), so displayed timeout defaults do not describe the running unit. Active timeout properties were not separately captured. Journal records show the service started at 16:31:10 UTC and deactivated successfully at 16:31:13 UTC.
- Prepared/reviewed source: `../ss1_api.py`, `../ss1_restore_guard.py`, `../ss1_direct_trial.py`, `../run_ss1_direct_trial.sh`; review plan `../SS1_TRIAL_PLAN.md`.

This narrows the result to unchanged final register state under both the boot-key path and the normal register-write API. It does not distinguish an internal software no-op, an unlogged routed write, hardware rejection, or an immediate overwrite.

Independent audit unpacked all six request/response operations, confirmed exactly one WRITE32 and five READ32s, verified both stock confirmations and byte-identical parameters, and checked the canonical probe path/hash. Its receipt is `work/firmware-config-audit/fsp-state-report/ss1-trial-verification.json`.
