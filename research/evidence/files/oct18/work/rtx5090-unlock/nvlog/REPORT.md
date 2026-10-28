# RTX 5090: GSP consumption of the SM speed selector overrides

The stock 580.95.05 GSP firmware **does read and reach the consumers of both override values**. The values are not merely retained in `/proc/driver/nvidia/params`. The original two-key override still produces no Tensor throughput improvement.

## Runtime evidence

One guarded driver reload used:

```
NVreg_RegistryDwords=RMOverrideSmSpeedSelect=0x88888888;RMOverrideSmSpeedSelect1=0x00000008
```

Driver and firmware files were unchanged. Raw GSP logs were captured through the official `NV0000_CTRL_CMD_NVD_GET_NVLOG_INFO`, `GET_NVLOG_BUFFER_INFO`, and `GET_NVLOG` controls (0x604, 0x605, 0x606). The capture pauses/resumes the host NVLOG buffer through its documented interface; it does not send FSP commands, patch a module, or write raw MMIO. The stock default `EnableGpuFirmwareLogs=2` already retains these raw records. No extra verbosity parameter was needed.

| Snapshot | RM records / words | Selector 0 record | Selector 1 record |
|---|---:|---|---|
| Before, default parameters | 60 / 207 | Absent | Absent |
| Overrides, after initialization | 62 / 213 | `0x88888888` | `0x8` |
| Overrides, after CUDA probe | 62 / 213 | `0x88888888` | `0x8` |
| Restored default parameters | 61 / 213 | Absent | Absent |

Both nowrap and wrap copies agree on the parsed RM records. Every snapshot parses backward cleanly to counter zero; none has wrapped. All 48 raw-buffer hashes match their capture manifests.

The selector-0 record is exactly `[0x0000000088888888, 0x03030000002971f0, timestamp]`. The selector-1 record is `[0x0000000000000008, 0x0303000000297208, timestamp]`.

Static disassembly independently identifies these tokens as the logging calls immediately before the two HAL consumer calls: metadata VA `0x202971f0` with the DWORD at Graphics+`0xe60`, and `0x20297208` with Graphics+`0xe64`. The corresponding presence flags are Graphics+`0xdff` and `0xe00`. The emitter subtracts metadata base `0x20000000` and packs task ID 3 and total record size 3. See `work/gb202-policy-trace/nvlog-fingerprints.json` and its report.

This proves the override keys reached the GSP registry/cache, the values were stored, both presence flags were true, and execution reached both consumer callsites. The record is emitted **before** the HAL call, so it does not by itself prove a hardware write succeeded, persisted, or governed the tested instructions.

## Throughput and restoration

Short direct-instruction probes show no selector effect. Median block cycles (three samples per mode):

| Mode | Override | Restored stock |
|---|---:|---:|
| FP16 input / FP16 accumulation | 37,962 | 38,075 |
| FP16 input / FP32 accumulation | 69,588 | 69,588 |
| BF16 input / FP32 accumulation | 69,291 | 69,290 |
| TF32 input / FP32 accumulation | 69,446 | 69,446 |

The official instruction-rate query continues returning raw code 3 for FMLA32 and the same IMLA entries as before. The exact FP32 accumulation sentinel remains `1025.00390625`, versus FP16's `1024`, in both stages. These short probes establish the unchanged ratio; they are not a new peak-throughput benchmark.

Before/after default parameter files are byte-identical. The recovery timer is inactive/dead. There are no new Xid lines. All raw logs and health evidence were copied locally before the VM was released for the user's possible reboot.

## Why ordinary printed logging was not used

`EnableGpuFirmwareLogs=1` requests `gsp_log_ga10x.bin` in `RmFetchGspRmImages`. That decoder file is absent from the installed stock package and the official extracted 580.95.05 package. The open source emits a nonfatal missing-file error and cannot print firmware format strings without it. `ResmanDebugLevel` controls host print filtering; host registry debug statements are compiled out unless `DEBUG_REGISTRY` is enabled. `RmLogonRC` enables recovery/error logging, not per-key success logging. LibOS v2's packed metadata format lets us identify statically known callsites without pretending the stripped format strings are available.

## Artifacts and reproduction

- Immutable remote-capture archive: `nvlog-registry-trial-1.tar.gz`
- SHA256: `aede418884520ad76b6f9281cac00f885a25196474b95d54b90bbe82201f4433`
- Extracted raw and parsed evidence: `nvlog-registry-trial-1/`
- Machine-readable result: `nvlog-registry-trial-1/analysis-summary.json`
- Capture: `../capture_gsp_nvlog.py`
- Parser: `../parse_gsp_nvlog.py`
- Guarded trial script: `../nvlog_registry_trial.sh`
- Parser verification: `python3 -m unittest discover -s work/rtx5090-unlock -p test_parse_gsp_nvlog.py` (three controls pass: known tokens/values, wrapped partial oldest record, malformed token rejection).

The next useful static question is downstream of the now-proven consumer entry: which GB202 HAL implementation it calls, what writes/readbacks it performs, and which later stage or independent policy can override or ignore those writes. Repeating registry-forwarding or cache-disable experiments is not justified by this evidence.

## Independent check and downstream negative evidence

The policy-trace worker independently confirmed the two raw records at file offsets 1744 and 1768 (metadata counters 208 and 211), with the expected preceding values and PUT=213. Its receipt is `work/gb202-policy-trace/independent-consumer-record-check.json`.

The selected downstream writer `0x1400500` has two identified ordinary logging sites: metadata `0x2023ae30` for an invalid window index, and `0x20282320` for a nonzero conditional predicate. Their packed tokens are `0x030200000023ae30` and `0x0302000000282320`; neither appears in any of the four snapshots. The search is preserved in `nvlog-registry-trial-1/downstream-known-token-search.json`.

This negative evidence does not prove a direct MMIO write: the resolver may select a window object's virtual method at offset `0x40`, and the direct store itself has no success log or readback. The callback and resolver also lack ordinary success/error logging. The mapping route and any later overwrite therefore remain open.
