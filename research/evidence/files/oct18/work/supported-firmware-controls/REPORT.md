# Supported firmware-control audit for GB202 issue-rate selectors

Date: 2026-10-18. Static source/document review only. No VM commands, GPU access, hardware reads/writes, or firmware messages were performed.

## Result

**No ordinary documented NVIDIA admin interface found in this review explicitly sets the SM/tensor issue-rate selectors at `0x82381c` / `0x823820`, or an equivalent named FSP PRC object.**

There is one materially different public route worth distinguishing from the already-tested GSP register-control path: **NVIDIA GPU Admin Tools sends firmware-defined PRC operations directly to FSP**. Its published operations include a generic indexed PRC setter. The objects with published semantics concern security mode, BAR0 filtering, or reset coupling; the named CECA pair lacks public semantic documentation here. The other enum entries are anonymous numeric placeholders. Neither an anonymous ID nor a successful transport response establishes that a performance-selector object exists.

The public FSP clock-boost interface is also real, but it accelerates GSP startup, is already enabled by default, and is disabled as boot state is cleaned up. It is not evidence of an instruction issue-rate override.

Thus the useful supported-control question for NVIDIA is precise: **Does this exact production GB202 firmware expose a documented PRC or other management object for SM issue-rate overrides, and if so what object, access policy, and product support apply?** Public source does not supply those answers. This review does not propose trying unidentified object IDs or changing security/debug modes as a performance experiment.

## Sources and provenance

Reviewed local sources:

- `work/root-analysis/gpu-admin-tools`, a source snapshot without `.git` metadata. Its functionality is corroborated by the official [NVIDIA repository](https://github.com/NVIDIA/gpu-admin-tools) and [release notes](https://github.com/NVIDIA/gpu-admin-tools/releases). The official `v2026.05.07` notes explicitly list addition of `--set-prc-knob INDEX VALUE`.
- `work/arch-source-audit/open-gpu-main`, HEAD `ca2d03e6fafd4d4b56b383497d931c25b283bfcf`, clean when inspected; existing architecture report identifies this as the 615.78.08 baseline.
- `work/arch-source-audit/open-gpu-580.95.05`, HEAD `2b436058a616676ec888ef3814d1db6b2220f2eb`. Its working-tree `kern_fsp_gb100.c` contains a local PRC survey patch and is **not** treated as original NVIDIA source. The unmodified version of that file was checked using `git show HEAD:...` where needed.
- `work/arch-source-audit/report.md` was accepted for the general boot architecture and cached issue-rate-query behavior. The newer confirmed selector-address evidence in the task supersedes that report's earlier address uncertainty; no address rediscovery was attempted here.

Snapshot hashes (SHA-256) for reproducible source references:

| GPU Admin Tools file | SHA-256 |
| --- | --- |
| `nvidia_gpu_tools.py` | `b50943880a841e6b8880d683ee090c2661c62f5c4d484eb259ebe774ebb73868` |
| `gpu/prc.py` | `e2a342be52c6c6f5dc1125251e12c6d579c208bea8e066a03e70eb5cdd64cc4e` |
| `cli/main.py` | `751a6b9ace6ce9e18e2094289c392d5a411d7e6c1b97f2ff0dd7c4db78349f8e` |

## Public FSP PRC interface

The official tool advertises `--query-prc-knobs` and `--set-prc-knob INDEX VALUE` (`cli/main.py:163–167`). The implementation at `nvidia_gpu_tools.py:1820–1849`:

1. Requires a device with FSP and initializes its FSP transport.
2. Queries the IDs in the published `PrcKnob` enum; invalid IDs are reported as invalid, with no inferred meaning.
3. For the generic setter, sends the selected object update and then reads the object back.

The transport is separate from RM `GPU_EXEC_REG_OPS`: `nvidia_gpu_tools.py:1192–1215` selects the FSP MNOC transport on Blackwell GPUs, versus FSP EMEM on Hopper. `FspRpc.prc_cmd` uses NVDM PRC type `0x13` (`:2830–2831`). The object methods are `prc_knob_read` and `prc_knob_write` (`:2895–2932`); public protocol subcommands are read `0x0c` and write `0x0d`, and object values are read as 16 bits. This is an object API, not a generic register-write API.

The public RM source independently uses this same PRC type to read the documented PPCIE object `0x2d` (45). See `open-gpu-main/src/nvidia/src/kernel/gpu/arch/hopper/kern_gpu_gh100.c:596–657`. Its existence proves a legitimate firmware configuration channel, not a link to the selectors under investigation.

### Published named IDs

The complete semantically named portion of `gpu/prc.py:26–112` is:

| Name | Decimal / hex | Publicly visible purpose |
| --- | --- | --- |
| `PRC_KNOB_ID_CCD_ALLOW_INB` | 5 / `0x05` | Allow in-band control of CC DevTools |
| `PRC_KNOB_ID_CCD` | 6 / `0x06` | CC DevTools enable |
| `PRC_KNOB_ID_CCM_ALLOW_INB` | 7 / `0x07` | Allow in-band control of CC mode |
| `PRC_KNOB_ID_CCM` | 8 / `0x08` | CC mode enable |
| `PRC_KNOB_ID_BAR0_DECOUPLER_ALLOW_INB` | 9 / `0x09` | Allow in-band control of BAR0 filter |
| `PRC_KNOB_ID_BAR0_DECOUPLER` | 10 / `0x0a` | BAR0 filter/decoupler |
| `PRC_KNOB_ID_FORCE_RESET_COUPLING_ALLOW_INB` | 35 / `0x23` | Allow in-band control of reset coupling |
| `PRC_KNOB_ID_FORCE_RESET_COUPLING` | 36 / `0x24` | Reset coupling |
| `PRC_KNOB_ID_PPCIE_ALLOW_INB` | 44 / `0x2c` | Allow in-band control of Protected PCIe |
| `PRC_KNOB_ID_PPCIE` | 45 / `0x2d` | Protected PCIe enable |
| `PRC_KNOB_ID_CECA_ALLOW_INB` | 46 / `0x2e` | CECA in-band-control permission; acronym not expanded here |
| `PRC_KNOB_ID_CECA` | 47 / `0x2f` | CECA; semantics not documented in the reviewed tool |

The enum also contains `PRC_KNOB_ID_1`–`_4`, `_11`–`_34`, and `_37`–`_43`. **Those are placeholders, not published performance-control names.** No selector, tensor-rate, SM-rate, feature-override, or relevant register-address name occurs in the tool's Python sources.

`query_cc_settings` maps the first six names to human-readable enable/allow-inband controls (`nvidia_gpu_tools.py:4005–4024`), and `query_ppcie_settings` similarly identifies the PPCIE pair (`:1902–1920`). This is stronger evidence than inferring meaning from numbers alone.

### Host permission and firmware permission are different

The README explicitly describes a privileged Python command. NVIDIA's [Confidential Computing Deployment Guide](https://docs.nvidia.com/cc-deployment-guide-snp.pdf) describes changing CC mode as a privileged host call. The tool's public PRC methods have no certificate/key/token argument or authentication handshake; they construct a request and check the firmware response. This supports **no additional credential is supplied by this public tool for its ordinary supported PRC controls**. It does not prove root can change any firmware object.

The explicit `*_ALLOW_INB` objects show that firmware configuration has in-band permission policy. A concrete enforced example is `set_next_sbr_to_fundamental_reset` (`nvidia_gpu_tools.py:1964–1973`): if reset coupling is disabled and its allow-inband object is zero, the tool refuses the change and says the permission must be enabled through out-of-band APIs. The public source does not expose the complete FSP-side authorization implementation for every object. Do not extrapolate that this one gate describes all objects, or that a generic setter overrides it.

Support is product/firmware dependent. `query_prc_knobs` recognizes firmware-invalid IDs, and the official release notes document corrections for Hopper-only objects being inappropriate on Blackwell. The tool's architecture recognition (`has_fsp` for Hopper+) is not a product guarantee that an RTX 5090 implements every security mode or every object.

### Access-related knobs: actual semantics and limits

These objects must not be dismissed solely because their names are not tensor-specific. BAR0 filtering can affect host register access, and reset coupling can affect which state a reset clears. The evidence supports the narrower distinctions below.

| Object | What public source establishes | Possible relationship to failed writes | Production/GB202 support and lifecycle |
| --- | --- | --- | --- |
| BAR0 decoupler / firewall, IDs 9–10 | `set_bar0_firewall_mode` maps off to 0 and on to 2 in ID10; `query_bar0_firewall_mode` reads active bit2 of `0x590`. `query_cc_settings` calls it the BAR0 filter. | Directly relevant to CPU/BAR0 ingress. FSP's boot code explicitly says the decoupler can block CPU access to GSP and cause reads to return zero. No public definition says it changes the privilege of GSP-originated accesses to the fuse/selector bank. | Tool explicitly exposes a Blackwell+ firewall control. ID10 read as 0 on the captured production RTX5090, ID9 as 1. Setter result says it becomes active after device reset. Standalone firewall persistence/cold-power requirements are not specified in this public API. |
| Force reset coupling, IDs 35–36 | ID36 is the permission/state prerequisite for a separate one-shot action that makes the next SBR equivalent to fundamental reset. That one-shot resets to false after the SBR. ID35 gates in-band enabling when ID36 is off. | Relevant to reset completeness and reinitialization, not documented as granting MMIO access or changing the selector bank's protection. | IDs35/36 read as 1 on this captured board, but the public high-level operation says **H100 only** and the implementation sets `is_reset_coupling_supported = self.is_hopper`. The dormant Blackwell branch does not override that support gate. No per-object persistence contract for IDs35/36 was found. |
| Protected PCIe, IDs 44–45 | Public mode for multi-GPU confidential operation: CPU–GPU traffic uses encrypted bounce buffers while NVLink traffic is unencrypted. The tool changes CC and BAR0-filter configuration along with PPCIE, so it is not an isolated register-access switch. | Can change the larger security/transport configuration on supported systems; no evidence of a selector-bank or GSP-write permission override. | The tool exposes PPCIE for Hopper only and verifies firmware object availability. Captured RTX5090 firmware returned invalid-ID for both 44 and45. NVIDIA's deployment guide labels this mode Hopper multi-GPU only; it applies after reset and persists across power cycles. |
| CECA, IDs46–47 | Only the names and paired in-band flag are public in reviewed sources; no expansion, value semantics, high-level setter, or reset/persistence contract was found. | Cannot conclude it grants CE/GSP/host register access merely from the acronym. | Both IDs returned invalid-ID on the captured board/firmware. No GeForce support documentation found. |

Precise source anchors:

- `nvidia_gpu_tools.py:3983–4001`: active BAR0 firewall query and config setter; `cli/per_gpu.py:261–285`: Blackwell support check and activation-after-reset message.
- `open-gpu-main/src/nvidia/src/kernel/gpu/fsp/arch/hopper/kern_fsp_gh100.c:1097–1124`: CPU-to-GSP access is gated until programmed decoupler settings clear; the function also checks the independent PRIV target lock. The comments explicitly distinguish these two gates.
- `open-gpu-main/src/nvidia/src/kernel/gpu/gsp/arch/blackwell/kernel_gsp_gb100.c:356–375`: when CC is enabled, the driver anticipates that the BAR0 decoupler may hide WPR2 MMU registers.
- `cli/main.py:137–138`: next-SBR operation is one-shot and supported on H100 only. `nvidia_gpu_tools.py:1964–1986`: separate permission/object check followed by the one-shot action; `:3509–3511`: PPCIE/reset-coupling are Hopper-only while BAR0 firewall is Blackwell+.
- `nvidia_gpu_tools.py:1862–1905`: PPCIE setter and firmware support check; `cli/per_gpu_nvswitch.py:160–181`: activate after reset. `nvidia_gpu_tools.py:2833–2893` distinguishes general persistent/one-shot PRC subcommands from the generic object methods; there is no generic per-object persistence declaration.

The two BAR0 source observations are compatible but not an exhaustive hardware mapping: the public source does not prove that PRC10 controls every temporary boot-time decoupler setting or every PRIV target mask. Opening a CPU-side filter would not, by itself, establish a higher effective privilege for a transaction that GSP subsequently issues to the fuse block.

PPCIe transport semantics come from the [Hopper/Blackwell Secure AI whitepaper](https://docs.nvidia.com/nvidia-secure-ai-with-blackwell-and-hopper-gpus-whitepaper.pdf), printed pp13–14. It describes that Hopper deployment on eight-GPU/four-NVSwitch HGX systems. Its separately described Blackwell multi-GPU CC encrypts NVLink traffic; the two modes should not be conflated.

NVIDIA's [deployment guide, v7.1](https://docs.nvidia.com/cc-deployment-guide-tdx-snp.pdf), printed pp16–17, documents CC/PPCIe mode settings as persistent across reboot and power cycles, and uses device resets for activation. That persistence statement is about the supported modes in that guide, **not every arbitrary PRC object**. It does not require a cold power cycle. Its supported Blackwell table lists RTX PRO6000 and B200, not GeForce RTX5090 (printed p6). The guide also notes that host Secure Boot can prevent the admin tool's mode configuration access.

NVIDIA's [Rowhammer notice](https://nvidia.custhelp.com/app/answers/detail/a_id/5873), in its SYS-ECC configuration section, identifies an official out-of-band **Get/Set Product Reconfiguration Permissions** interface via NVIDIA SMBPBI and defines OOB as BMC-to-GPU, InB as CPU-to-GPU. Its linked [SMBPBI document, DocID1001187](https://partners.nvidia.com/DocumentDetails?DocID=1001187), requires NVONLINE access. This is a genuine permission-management lead for supported data-center platforms. The public notice does not publish its bitfield, show applicability to GeForce, or establish a way for a normal local root process to grant itself FSP permissions.

### Existing RTX5090 evidence, without new traffic

The archive `work/rtx5090-unlock/prc-readonly-evidence.tar.gz`, member `prc-readonly-2/official-prc-query.txt`, contains a successful serial official-tool PRC query at 2026-10-18 15:35:54 on device `10de:2b85`, subsystem `1043:89e3`. Its raw NVDM responses use response type `0x15`, request type `0x13`, and zero status for these named objects:

| IDs | Captured values |
| --- | --- |
| 5,6 (CCD inband/config) | 1,0 |
| 7,8 (CCM inband/config) | 1,0 |
| 9,10 (BAR0 inband/config) | 1,0 |
| 35,36 (reset-coupling inband/config) | 1,1 |
| 41,42,43 (anonymous) | 1,0,1 |
| 44,45,46,47 (PPCIe/CECA pairs) | each `0x1e3`, invalid knob ID |

This is more informative than the separate `prc-scan-0-255.jsonl` members, which terminate on an FSP port0 error and do not establish a completed scan. The values above rely on the serial request/response log pairing; the response payload itself does not echo the object ID. The archived official query is a historical config response; it does not establish today's state, active firewall bit2, a writable object on GeForce, or an effect on the speed selectors. No new FSP traffic was generated for this review.

## Clock boost: genuine FSP feature, wrong mechanism

The public driver defines `NVDM_TYPE_CLOCK_BOOST = 0x20` and capability-query type `0x16` in `src/nvidia/arch/nvalloc/common/inc/nvdm_format.h:50–57`. Its named commands are:

- `FSP_CLOCK_BOOST_FEATURE_DISABLE_SUBMESSAGE_ID = 0`
- `FSP_CLOCK_BOOST_FEATURE_ENABLE_SUBMESSAGE_ID = 1`
- `FSP_CLOCK_BOOST_TRIGGER_RESTORE_SUBMESSAGE_ID = 2`

These names are in `fsp/fsp_clock_boost_rpc.h:28–30`. The GB202 HAL binds the clock-boost methods (`src/nvidia/generated/g_kern_fsp_nvoc.c:679–700`). Capability is explicitly queried before use (`kern_fsp_gb100.c:190–214`).

The associated public registry name is **`RmBootGspRmWithBoostClocks`**, documented as GSP-RM startup with boost clocks, default enabled (`src/nvidia/interface/nvrm_registry.h:2501–2508`; present in 580.95.05 at `:2293–2300`). In the FSP startup path, only an explicit zero disables it; otherwise the driver enables the feature before preparing COT (`kern_fsp_gh100.c:1329–1369`). Boot-state cleanup explicitly disables it (`kern_fsp.c:270–280`).

Consequently, this is a supported internal startup optimization with an opt-out, not an undiscovered persistent performance entitlement. Public definitions do not connect it to `0x82381c`, `0x823820`, or the SM issue-rate fields.

## Production firmware, CC DevTools, and debug credentials

CC DevTools mode and secure GSP debug mode are separate concepts:

- The [official GPU Admin Tools README](https://github.com/NVIDIA/gpu-admin-tools) describes CC DevTools as enabling the supported security features while allowing developer profiling/debugging. NVIDIA's [Hopper/Blackwell security whitepaper](https://docs.nvidia.com/nvidia-secure-ai-with-blackwell-and-hopper-gpus-whitepaper.pdf) specifically describes access to performance counters in CC DevTools mode. These are diagnostic permissions, not a published rate-selector feature.
- `kgspIsDebugModeEnabled_GB100` reads the `OPT_SECURE_GSP_DEBUG_DIS` fuse to decide whether GSP debug mode exists (`src/nvidia/src/kernel/gpu/gsp/arch/blackwell/kernel_gsp_gb100.c:309–323`).
- The FSP archive selection branches on that state: a debug device selects a debug-signed FMC; a production device selects a production-signed FMC (`kern_fsp_gh100.c:814–850`). This is not selected by the ordinary CC DevTools knob.
- Confidential-compute capability checks explicitly reject a debug board in the reviewed implementation (`conf_compute/arch/hopper/conf_compute_gh100.c:43–81`).

`NVDM_TYPE_HULK = 0x11` and `NVDM_TYPE_FIRMWARE_UPDATE = 0x12` are published message-type names (`nvdm_format.h:44–45`). **No public HULK provisioning/authentication contract, ordinary admin credential acquisition procedure, or performance-selector payload was found** in the reviewed source/docs. The HULK mentions in open RM only assign transport routing; the tool has an unused `hulk_ucode_data = None` field but no public HULK setter. A type constant is not a supported end-user API, and does not establish production acceptance of debug firmware or ability to alter fuses/shadows.

The public `NV2080_CTRL_CMD_GPU_SET_GPU_DEBUG_MODE` name is another false lead: its header describes coordinating timeout-prone client calls with `NV_ERR_BUSY_RETRY` (`ctrl2080gpu.h:1594–1624`). It does not claim to change the secure-debug fuse state or expose feature overrides.

For production scope, the [R595 TRD1 release notes](https://docs.nvidia.com/595trd1-trusted-computing-solutions-release-notes.pdf), printed p5, list supported CC SKUs including RTX PRO6000 Blackwell Server Edition, without GeForce RTX5090. Printed pp9–10 say DevTools-mode GPUs fail attestation. Neither fact changes PRC10's existence in the historical RTX5090 capture, but both prevent treating broad architecture detection as official GeForce CC-mode support.

## Negative findings and limits

- The issue-rate controls already identified in the architecture report are **GET** APIs. No companion documented setter was located in the reviewed public controls.
- No named PRC object in NVIDIA GPU Admin Tools identifies SM speed, tensor rate, arithmetic issue rate, or the two confirmed selector addresses.
- `BAR0_DECOUPLER`, CC DevTools, and `GPU_SET_GPU_DEBUG_MODE` should not be reinterpreted as permission to write the selector bank; their documented roles differ.
- No public firmware-update or HULK message definition reviewed exposes a selector override or establishes a user-accessible credential path for one.
- The public generic PRC route is genuinely different from the tested GSP register route, but the required missing evidence is **object semantics and firmware authorization**, not another transport encoding.
- This is a negative result over the reviewed public interfaces, not proof that NVIDIA has no private factory/service control. Manufacturer confirmation or a product-specific public interface specification would be necessary to turn that possibility into a supported lead.

## Practical disposition

The current supported-control inventory does not justify another selector write experiment. Existing register-address and native-throughput evidence remain the useful baseline. If escalating to NVIDIA, provide the exact board identity, production firmware/driver hashes, issue-rate query results, and throughput evidence, and ask specifically about a supported PRC/performance override for this SKU. The public tool's ability to address a numeric PRC index is insufficient evidence to name or select one.
