# Actual GB202 FUSE aperture: runtime enumeration

The actual device-info table confirms that the tested RTX 5090 uses **FUSE base `0x820000`**, instance 0. The earlier `0x82381c` / `0x823820` selector reads therefore targeted the correct aperture on this card. There is no evidence here of a relocated FUSE aperture.

## Read-only acquisition

The internal `0x20800a40` interface was not invoked from userspace because it is marked RM-internal. Instead, the ordinary exported GSP register-read interface (`0x20800122`) read the source-defined PTOP table:

1. CFG `0x224fc` returned `0x098303c2`: version 2, 152 rows, maximum 3 rows per device.
2. Exactly 152 aligned DWORDs were read from `0x22800` through `0x22a5c`.
3. The official Hopper/Blackwell parser's chaining and field extraction decoded 50 device entries. All entries and original row words are preserved.
4. The lowest populated type-`0x22` instance was selected. Its base plus the five already-authorized offsets was checked against the 64 MiB BAR extent and read once.

All 158 register operations returned success. The input descriptors are saved and independently checked to be READ32/global with zero write masks. No driver setting, module, firmware, permission, or raw MMIO/FSP message was changed.

## Relevant table entries

| Type | Instance | Raw rows | Decoded PRI base |
|---|---:|---|---|
| `0x22` (FUSE, bound by GSP static analysis) | 0 | row102 `0xa2000000`, row103 `0x008200ff` | `0x820000` |
| `0x33` | 0 | row144 `0xb3000000`, row145 `0x000010ff` | `0x001000` |

Neither type has another populated instance. The decode uses `type=(entry>>24)&0x7f`, `instance=(entry>>16)&0xff`, and `base=((entry>>40)&0x3ffff)<<8`, with chained rows concatenated little-endian.

## Reads at the confirmed FUSE base

| Relative offset | Absolute address | Value |
|---|---|---|
| `+0x40` | `0x820040` | `0x00000000` |
| `+0x3f0` | `0x8203f0` | `0x00000000` |
| `+0x3804` | `0x823804` | `0x80842bcf` |
| `+0x381c` | `0x82381c` | `0x73776045` |
| `+0x3820` | `0x823820` | `0x00005007` |

These match the earlier stock reads through the same GSP interface. The exact meaning of the enable/disable words is a separate policy question; this acquisition only establishes the physical aperture and observed values.

Default parameters remain byte-identical before/after. The FP32 accumulation sentinel is exactly `1025.00390625`; no new Xid appears.

## Artifacts

- `result.json`: complete 50-entry decode, original per-batch request/response bytes, all 158 statuses, derived address reads.
- `raw-table.json`: CFG plus all 152 rows, suitable for an independent decoder.
- `../read_gb202_device_info.py`: capture and bounded parser.
- Immutable archive SHA256: `974629249faa368fd8096eb7ed650ad6ef5a531ca7a06e892e191283e4f723ed` (`../gb202-device-info-1.tar.gz`).

Official parser/layout sources: `work/root-analysis/gpu-admin-tools/gpu/units/top.py` and `gpu/regs/gb202/{top.py,top_int.py}`. The independent firmware auditor verified these files against the existing official source archive.

The independent decoder also matched all 50 entries on starting row, raw words, type, instance and base, and verified all 158 operation statuses and three RM batch statuses. Its separate receipts are `work/firmware-config-audit/fsp-state-report/device-info.md`, `device-info-decoded.json`, and `device-info-capture-verification.json`.
