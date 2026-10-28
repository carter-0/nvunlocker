# GB202 device-info aperture lookup — offline source audit

The saved runtime table independently decodes to type `0x22`, instance 0, PRI base **`0x820000`**. This matches the legacy resolver base on the captured RTX 5090; the aperture-relocation hypothesis is not supported by this capture. Type `0x33`, instance 0, has base `0x1000`. Each type appears only once. The firmware trace separately connects the selected entry and instance to the OBJFUSE window.

## Independent decode of the saved runtime capture

Source: `work/rtx5090-unlock/gb202-device-info-1/raw-table.json`, acquired by the parent team's device agent through READ32 control `0x20800122`. Configuration is `0x098303c2`: version 2, 152 rows, maximum 3 rows/device and 60 devices. All 50 independently decoded entries match that agent's `result.json` on row index, raw rows, type, instance and PRI base. All 158 READ32 operation statuses and all three RM batch statuses are zero; the capture records zero hardware writes.

| Type / instance | Rows | Raw row DWORDs | Decoded PRI base |
|---|---:|---|---|
| `0x22` / 0 | 102–103 | `0xa2000000`, `0x008200ff` | `0x00820000` |
| `0x33` / 0 | 144–145 | `0xb3000000`, `0x000010ff` | `0x00001000` |

The same agent then read the five offsets relative to the verified type `0x22` base. Offsets `0x40`, `0x3f0`, `0x3804`, `0x381c`, `0x3820` returned `0`, `0`, `0x80842bcf`, `0x73776045`, `0x00005007`, respectively. Thus the selector addresses derived from the live table are `0x82381c` and `0x823820`, matching the earlier addresses. This determines the address mapping; it does not by itself determine whether a write is accepted or has a performance effect.

Capture identity is NVIDIA `10de:2b85`, ASUS subsystem `1043:89e3`, UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`. `device-info-capture-verification.json` records input hashes and the independent cross-check; `device-info-decoded.json` contains every decoded entry.

## Published GB202 register layout

The NVIDIA GPU tools' exact GB202 definitions are in `work/arch-source-audit/gpu-admin-tools/gpu/regs/gb202/top.py`, lines 27–237:

| Item | Layout |
|---|---|
| Configuration register | `0x224fc` |
| Version | bits `3:0`, expected `2` |
| Maximum devices | bits `15:4`, published initial value `60` |
| Maximum rows/device | bits `19:16`, published initial value `3` |
| Actual row count | bits `31:20`, published initial value `152` |
| Row address | `0x22800 + 4*i`, published array bound `152` |
| Continue entry | row bit `31=1`; last row has bit `31=0` |

`GpuTopHopper.device_info_instances`, `gpu/units/top.py:58–94`, is the actual decoder. It reads NUM_ROWS, accumulates each chained entry with `row << (32*row_index)`, and skips a zero row only outside a chain. Its field definitions give:

| Entry field | Bit range |
|---|---|
| Type | `30:24` |
| Instance | `23:16` |
| Group | `15:11` |
| Fault ID | `10:0` |
| Reset ID | `39:32` |
| Device PRI base encoding | `57:40` |
| Is engine | `62` |
| Runlist engine ID | `65:64` |
| Runlist PRI base encoding | `89:74` |

The official parser converts the PRI field to a byte address by shifting it by `lsb & 31`, hence `((entry >> 40) & 0x3ffff) << 8`. It returns type, instance, and base. Preserve all instances when selecting types `0x22` and `0x33`. The table does not carry the `0x6000` or `0x1000` span; those are separate constructor evidence.

`decode_device_info.py` beside this report only parses a saved JSON capture. It does not import GPU tools or access hardware. It requires version 2, exact row count, the GB202 bound, valid chain lengths and no bad-register sentinel. Its self-test includes zero-row handling and chain termination.

All three GPU-tool source files used here match their corresponding members of the existing official archive byte for byte. `device-info-source-provenance.json` records their SHA-256 hashes and the archive path.

## Host API and its limit

In 580.95.05, `ctrl2080internal.h:742–770` defines `NV2080_CTRL_CMD_INTERNAL_GET_DEVICE_INFO_TABLE = 0x20800a40`. Parameters contain a DWORD count plus 512 entries of 12 DWORDs each (48 bytes/entry). `typeEnum` is entry offset 8, `instanceId` offset 4 and `devicePriBase` offset 16. The full parameter size is `0x6004` bytes. No span field is returned.

`gpu_gspclient.c:206–265` issues that control through the physical RM API and copies `devicePriBase` verbatim into the host cache. `g_gpu_nvoc.c:815–831` explicitly selects this FWCLIENT implementation for GB202 outside the VF case. Thus the host consumes the firmware-parsed table; this source is not a separate direct hardware parser.

The API is internal: its export has flags `0x1c4c0`, including `RMCTRL_FLAGS_INTERNAL` (`0x80`). The flag definition in `rmapi/control.h` permits calls only from RM itself. It is not a generally available userspace query. The raw PTOP layout above is the independent read-only observational route.

Current main source additionally provides `gpuIterDeviceInfo` and `gpuGetOneDeviceEntry` for cached lookups. A PBUS consumer uses the latter and its `devicePriBase`; `dev_top_zb.h` names type `0x33` as PBUS on GB100/GB20B. The inspected public GB202 headers do not name type `0x22`. Its OBJFUSE association remains firmware-trace evidence, not a name inferred from this host code.

This audit used source files and the other agent's saved capture. This agent performed no device access, hardware writes, firmware changes, or GSP re-tracing.
