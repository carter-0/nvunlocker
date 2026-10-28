# AD102 / GB202 tensor-speed-select architecture audit

Date: 2026-10-18

## Scope and source baselines

This is a static, public-source and official-firmware audit. It did not touch either remote GPU and made no hardware writes.

Primary source baselines:

- NVIDIA Open GPU Kernel Modules 615.78.08, local checkout `open-gpu-main` at `ca2d03e6fafd4d4b56b383497d931c25b283bfcf`. The official annotated tag `615.78.08` peels to `1a82fbfda8f321b056eb3568850f9316c5e465c5`.
- NVIDIA Open GPU Kernel Modules 580.159.03, the local patched working tree at `../tensor-research/bendy2-cmp90hx/work/cmp90hx-persistent-build` at `ca62a90451b2166f87b1c833f19ec8da4703bed5`. The official unmodified tag `580.159.03` peels to `4dbb564094c7a73fe222b9b010d7782638643c65`.
- Upstream Linux Nova sources at master `32c52ec87d6245ee2d12ed5dd509e40062939b50`, copied under `linux-nova/`.
- Locally extracted official 580.159.03 Booter debug images:
  - GA102 decrypted image SHA-256 `2fb117a367e7a05aae390655105f46648999ff1b6a2e597f3a3c28617f3c2a80`; disassembly SHA-256 `4429aad668a9091a9fe4d7e46b66bfa92adc5f5810944192d433dfec315f65e7`.
  - AD102 decrypted image SHA-256 `d89cfd562dac8b949725377926ba798228ad3c719e71437eff78a78e6f435fba`; disassembly SHA-256 `aa0c637ae2b74342949ed20bf511bb5356b8b648dd8d3f84501a0308a4280aff`.

The Booter instruction addresses in this report are valid only for those exact 580.159.03 images. In particular, a machine running 575.51.03 must not use them. The official `575.51.03` tag peels to `e00332b05f433f1fe2e465d4741dfa7e41bf0a72`; either move the whole driver, userspace, and firmware set to 580.159.03, or extract and independently remap the 575 Booter.

## Conclusions

1. Both public RM controls used by the workers are real and applicable to current Ada/Blackwell drivers. V1 is `0x20801230`; V2 is `0x2080123c`. V1 value `3` for FMLA32 is authoritatively defined as **reduced speed 1/8**. V2 index 2 is FMLA32. V1 and V2 returning the same raw value on GB202 therefore strongly supports 1/8, although NVIDIA does not publish a separate Blackwell-specific V2 value-enumeration table. A throughput microbenchmark is still the right independent confirmation.
2. These controls report cached GSP static information. They are not live MMIO probes and are not setters. A before/after change is useful evidence, but the actual throughput benchmark is decisive.
3. The GA102 addresses `0x823804`, `0x82381c`, and `0x823820`, and values `0x88888888` / `0x00000008`, come from the custom CMP90HX patch. They do not appear as published feature-override constants in NVIDIA's 580 or 615 source. No public Ada or GB202 header validates those exact registers. Treating them as safe writes on AD102 or GB202 would be unjustified.
4. Ada is structurally close enough for a narrow Booter port: AD102 selects the same TU102 SEC2 Booter execution functions and has its own signed AD102 Booter archive. The exact Booter image, stack layout, gadget addresses, canary address, and target MMIO map still require per-image proof.
5. GB202 is structurally different. It selects the GH100 FSP/FMC boot path, while `kgspExecuteBooterLoad` is bound to the `NV_ERR_NOT_SUPPORTED` stub. The GA102 temporary-Booter-module flow cannot reach a corresponding stage on GB202. A Blackwell attempt would need an independently authenticated FMC/FSP route or a documented FSP management knob; public source currently exposes neither a tensor selector nor a general arbitrary register-write surface.
6. The old GA102 cleanup landing at IMEM `0x5789` has no defensible AD102 counterpart. The core guarded-read helper maps cleanly, but the distinctive wrapper does not exist in the AD image.
7. For a one-write, teardown-only Ada probe, the mapped AD102 BAR0-write routine can structurally return directly into the mapped secure teardown. This avoids the missing wrapper. It deliberately skips the inherited register-table/PKA cleanup tail and is therefore only suitable for the existing temporary-module-then-external-reset design, never an in-process return to normal Booter operation.

## 1. Runtime issue-rate APIs

### Public controls and fields

`open-gpu-main/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gr.h` is authoritative for the public ABI:

- Lines 1533-1568 describe V1 output fields: `imla0`, `fmla16`, `dp`, `fmla32`, `ffma`, and `imla1` through `imla4`.
- Line 1570 defines `NV2080_CTRL_CMD_GR_GET_SM_ISSUE_RATE_MODIFIER` as `0x20801230`.
- Lines 1590-1595 define FMLA32 values: 0 = full, 1 = 1/2, 2 = 1/4, **3 = 1/8**, 4 = 1/16, 5 = 1/32.
- Lines 1638-1649 define the V1 result structure. The route information is followed by nine `NvU8` values.
- Lines 1651-1666 define V2 indices. The 580 ABI has indices 0-12: FMLA16, DP, FMLA32, FFMA, IMLA0-4, FP16, FP32, DFMA, DMLA. Current 615 adds CTRL0 and CTRL1 at 13 and 14.
- Lines 1668-1692 define V2. Command `0x2080123c` accepts up to 255 `{index,data}` entries; passing list size zero requests all available fuse values.

The legacy encoding is not merely a guess: the same official header explicitly names raw `3` as `FMLA32_REDUCED_SPEED_1_8`. The Blackwell-specific conclusion uses two pieces of evidence together: GB202 returns V1 FMLA32 raw 3, and V2 index 2 returns raw 3 as well. The exact V2 `data` enumeration is not separately spelled out by architecture, so the 1/8 interpretation is strongly supported rather than an architecture-specific register-map proof.

### These APIs return cached static data

`open-gpu-main/src/nvidia/src/kernel/gpu/gr/kernel_graphics.c` shows the data path:

- `subdeviceCtrlCmdKGrGetSmIssueRateModifier_IMPL`, lines 3291-3340, copies all V1 fields from `KGRAPHICS_STATIC_INFO::pSmIssueRateModifier`.
- `subdeviceCtrlCmdKGrGetSmIssueRateModifierV2_IMPL`, lines 3369-3442, searches and copies `pSmIssueRateModifierV2`; size zero expands to every cached entry.
- Lines 1393-1438 populate those caches through internal static controls, rather than reading a feature-override register in the public handler.
- `ctrl2080internal.h` line 565 defines the V1 internal control `0x20800a34`; line 5452 defines V2 `0x20800b03`.

Evidence implication: a public-control transition after a reboot is meaningful, but no single control call proves a live shadow-register write. Benchmarking the affected MMA mode closes that gap.

## 2. Register-map audit

### What is actually documented

The custom patch `../tensor-research/bendy2-cmp90hx/patches/0001-58015903-cmp90hx-direct-compute.patch` introduces, rather than inherits from NVIDIA headers:

- Line 74: `CMP90HX_FEAT_OVR_PLM = 0x00823804`
- Line 75: `CMP90HX_FEAT_OVR_SM_SPD = 0x0082381c`
- Line 76: `CMP90HX_FEAT_OVR_SM_SPD_1 = 0x00823820`
- Lines 298-302: write `0x00000008` to the second selector and `0x88888888` to the first, then check readback.

An exact-text search of official 615 sources finds none of those three addresses or the selector constant as source definitions. Incidental byte sequences in compressed bindata are not register definitions.

NVIDIA does publish nearby but different evidence:

- `src/common/inc/swref/published/ampere/ga100/dev_fuse.h:26` publishes `NV_FUSE_FEATURE_READOUT = 0x00823814`.
- `src/common/inc/swref/published/blackwell/gb100/dev_fuse_zb.h:26` publishes the relative offset `NV_FUSE_ZB_FEATURE_READOUT = 0x3814`.
- `src/common/inc/swref/published/blackwell/gb202/dev_fuse_zb.h:26-33` publishes only relative GSP and SEC2 ucode-version locations `0x41c0` and `0x4140`; it publishes no feature-override speed selector.
- `src/nvidia/generated/g_gpu_nvoc.c:2880-2889` binds GB202 to `gpuGetPrimaryFuseBaseAddr_GH100`; `src/nvidia/src/kernel/gpu/arch/hopper/kern_gpu_gh100.c:701-706` returns `NV_FUSE0_PRI_BASE`; the included GH100 hwproject value is decimal 8519680, or `0x820000`. GB100 states the same base directly in `published/blackwell/gb100/hwproject.h:31`.

### Evidence versus inference

Evidence: GB202's primary fuse aperture begins at `0x820000`, and published relatives such as `0x4140` / `0x41c0` are used through that base.

Inference: the nearby layout may preserve additional unpublished feature-override words. This is plausible lineage evidence only. It does not identify their offsets, access policy, privilege-level mask, or value encoding.

Unsupported claim: GA102's `0x823804/1c/20` are inherited unchanged and writable on AD102 or GB202. There is no public source support for that claim, and no write should be based on it.

The safest useful Blackwell read-only correlation range is the set of published GB202 offsets, not a sparse scan copied from GA102. Even a harmless-looking read of an undocumented privileged aperture can have side effects on some blocks; the public map does not establish otherwise.

## 3. Boot architecture and reachability

### AD102

The current generated HAL bindings are explicit:

- `src/nvidia/generated/g_kernel_gsp_nvoc.c:762-768` binds AD102, along with Turing/Ampere/Ada peers, to `kgspBootstrap_TU102`.
- The same file at lines 1621-1635 binds AD102 to `kgspExecuteBooterLoad_TU102`.
- Lines 1753-1783 select a dedicated `kgspGetBinArchiveBooterLoadUcode_AD102` archive.
- `src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_booter_tu102.c:82-121` resets SEC2 and executes the signed Booter Load ucode on SEC2.
- `src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_tu102.c:392-442` calls that Booter during normal GSP bootstrap.

Upstream Nova independently describes and implements the same lineage. `linux-nova/booter.rs:141-177` selects and patches the correct signed Booter signature, distinguishes GA102+ image layout, and `:181-205` resets SEC2, loads Booter, passes WPR metadata in mailboxes, and runs it.

Conclusion: the 580.159.03 temporary-module hook can structurally reach an AD102 SEC2 Booter stage. A port remains image-specific; structural reachability does not validate GA102 gadgets or registers.

### GB202

The same generated HAL makes the break clear:

- `g_kernel_gsp_nvoc.c:762-768` sends architectures after Ada, including GB202, to `kgspBootstrap_GH100`.
- `g_kernel_gsp_nvoc.c:1628-1635` binds only through AD107 to `kgspExecuteBooterLoad_TU102`; GB202 takes the default stub.
- `g_kernel_gsp_nvoc.h:2215-2217` defines that stub as immediate `NV_ERR_NOT_SUPPORTED`.
- `arch/hopper/kernel_gsp_gh100.c:875-911` prepares GSP-FMC arguments and FSP/SEC2 boot commands; `:934-1032` sends the FSP Chain-of-Trust command and waits for target-mask and lockdown release.

Upstream Nova is even more direct:

- `linux-nova/fsp.rst:15-23`: FSP is an internal root of trust booting from immutable ROM.
- `:41-56`: Hopper/Blackwell use FSP -> authenticated FMC -> GSP-RM, with no SEC2 Booter or FWSEC-FRTS stage.
- `:68-78`: the COT payload carries an FMC address, SHA-384 hash, RSA-3K public key/signature, and GSP boot arguments; FSP verifies FMC before launch.
- `linux-nova/firmware-fsp.rs:64-120` extracts and validates the signed FMC material.
- `linux-nova/fsp.rs:226-305` constructs the COT payload, and `:531-548` sends it synchronously.

Conclusion: the GA102 580 temporary-module flow is not a Blackwell porting base. The relevant authenticated component is the roughly 216 KiB FMC image, not the roughly 72 MiB GSP-RM ELF observed by the worker.

### Public FSP management surfaces

Two leads exist, but neither currently yields a tensor selector:

- PRC: `linux-nova/fsp.rst:116-142` says PRC knobs can represent active/persistent configuration. The public implementation exposes only subcommand `0x0c` (read), object `0x29` (vGPU mode), the active flag, and a 16-bit response (`linux-nova/fsp.rs:56-95, 115-166, 504-529`). The prose says the protocol can modify knobs, but no public tensor knob ID or write subcommand is present.
- Firmware update: `src/nvidia/arch/nvalloc/common/inc/nvdm_format.h:43-48` names `NVDM_TYPE_FIRMWARE_UPDATE = 0x12`. The open code inspected contains no public payload definition or caller that turns this into an arbitrary update/write interface.

These are research leads for documented protocol discovery, not evidence that the needed PLM can be opened.

## 4. 580.159.03 GA102-to-AD102 Booter audit

### GA102 `0x5789` semantics

`work/root-analysis/ga102/booter_load_dbg_fuc6.asm:7120-7145` shows that `0x5789` is inside the function beginning at `0x576b`:

```text
576b  add sp,-8
576e  r15 = D[0x6140]             ; stack canary
5772  mpush r0
577c  r0 = sp
5781  r0 += 4                     ; local result word
5784  r10 = 0
5786  r11 = 0x114
5789  r12 = r0                    ; old chain lands here
578b  call 0x0d03                 ; guarded regblock read
578f  r9 = D[r0]
5791  if r9 != 1: r10 = 0x11
5795  if r10 == 0: continue
579b  canary/unwind
57b2  mpopaddret r0,8
```

It is therefore a `pka_ready_check` tail: read table/register selector `0x114` into a caller-prepared local pointer, require value 1 and success status, then unwind. It is not the BAR0 write.

The called GA helper `0x0d03` maps cleanly to AD `0x2171`. Compare GA asm lines 1017-1047 with AD asm lines 2664-2693: the prologue, argument saves, `r11=1`, guarded inner calls, result move, canary check, and `mpopaddret r3,4` are instruction-for-instruction equivalent, apart from relocated callees and canary (`0x6140` -> `0x5f50`). The already established epilogue map `0x0d44 -> 0x21b2` is part of that same function.

### Why there is no AD analogue for `0x5789`

An exhaustive instruction search of the AD image found:

- Calls to `0x2171` only at `0x2206`, `0x229d`, and `0x22e4`, all inside other computed register-table paths.
- `mov r11,0x114` only at `0x13fd` and `0x14a3`; both call unrelated functions with different argument setup.
- Eight `mov r12,r0` sites (`0x3682`, `0x431b`, `0x43ce`, `0x52d6`, `0x55a1`, `0x5735`, `0x6747`, `0x6769`); none immediately calls `0x2171` or implements the subsequent value-one/error-0x11 check.

The block-similarity helper `match_fuc_blocks.py` ranks AD `0x2fea` highest at only 0.6316. Its behavior is unrelated: it calls `0x225b`, reads and writes `0x1180f8`, invokes the BAR0 writer, and then calls `0x21c0`. It must not be used as a semantic substitute.

Conclusion: the core helper survived, but the PKA wrapper was removed or restructured. There is no safe address translation for GA `0x5789` in this official AD image.

### Direct BAR0-write-to-teardown path

`work/root-analysis/ad102/booter_load_dbg_fuc6.asm:3027-3054` shows AD `0x256f`:

- Full function prologue `add sp,-4; mpush r3`.
- Copies `r10` address and `r11` data into locals.
- Saves canary from `D[0x5f50]` at its own `sp+0x10`.
- Waits through `0x2529`.
- Issues mailbox transactions through `0x7acc`: address to `I[0x1c100]`, data to `I[0x1c200]`, command `0x800000f2` to `I[0x1c000]`.
- Reads the command register via `0x7b0c`, waits again, verifies canary, then returns with `mpopaddret r3,4` at `0x25c4`.

This is the semantic AD port of GA `0x1101`. The epilogue takes its successor return address from the next crafted stack word after the write-gadget slot. The write has completed its mailbox waits before that return.

`work/root-analysis/ad102/booter_load_dbg_fuc6.asm:9943-9980` shows AD `0x771e`, a perfect semantic map of GA `0x81ee`:

- Wait for Falcon/SEC2 idle status.
- OR `0x70` into `I[0xf100]` and wait again.
- Zero every dword across the full `0x10000`-byte DMEM aperture.
- Clear registers `r0` through `r15`.
- Execute `exit` at `0x7781`.

It has no stack or canary precondition at entry and never returns. Therefore `0x256f -> 0x771e` is structurally valid for a one-write experiment that intentionally ends SEC2 and relies on an external reset. It avoids every old cleanup gadget, including the missing `0x5789` wrapper.

Material limitation: the inherited long tail eventually invokes GA `0x0d52` / AD `0x21c0`, interpreted as register-table or ACR mutex cleanup, and exercises the PKA readiness path. Direct teardown skips that state cleanup. Because teardown wipes DMEM and exits, the short route is reasonable only when the module is expected to stop and the device is reset; it cannot be used to continue stock Booter or report normal success.

## 5. Source locations for a narrow driver port

For Ada:

- HAL selection: `src/nvidia/generated/g_kernel_gsp_nvoc.c`, especially `kgspBootstrap`, `kgspExecuteBooterLoad`, and `kgspGetBinArchiveBooterLoadUcode` bindings.
- SEC2 execution: `src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_booter_tu102.c`, `kgspExecuteBooterLoad_TU102` and `s_executeBooterUcode_TU102`.
- Bootstrap call site: `src/nvidia/src/kernel/gpu/gsp/arch/turing/kernel_gsp_tu102.c`, `kgspBootstrap_TU102`.
- Signature allocation/WPR metadata hook: `src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c`, `_kgspCreateSignatureMemdesc` and the WPR metadata population around it. The CMP90 patch modifies this exact area.
- Signed archive: `src/nvidia/generated/g_bindata_kgspGetBinArchiveBooterLoadUcode_AD102.c` and its descriptor/archive binding.
- Verification: `ctrl2080gr.h` plus `kernel_graphics.c` public control handlers, paired with a narrowly targeted MMA benchmark.

For Blackwell:

- HAL break: the same `g_kernel_gsp_nvoc.c` bindings and `kgspExecuteBooterLoad_5baef9` stub.
- FSP/FMC path: `src/nvidia/src/kernel/gpu/gsp/arch/hopper/kernel_gsp_gh100.c`, especially `kgspPrepareForBootstrap_GH100`, `kgspBootstrap_GH100`, `_kgspBootstrapGspFmc_GH100`, and COT construction.
- GB202 FMC archives: `src/nvidia/generated/g_bindata_kgspGetBinArchiveConcatenatedFMC_GB202.c` and `...FMCDesc_GB202.c`.
- Public FSP messages: `src/nvidia/arch/nvalloc/common/inc/nvdm_format.h` and `src/nvidia/src/kernel/gpu/fsp/arch/{hopper,blackwell}/`.
- Independent implementation reference: upstream Nova `fsp.rs`, `firmware/fsp.rs`, and `Documentation/gpu/nova/fsp.rst` at the pinned Linux commit.

## Practical priorities

1. Ada: use an exactly matched 580.159.03 stack, validate the canary-only control path, then use the short teardown route if the image and stack slots are confirmed. Do not spend time porting GA `0x5789`; it is absent.
2. Ada register discovery: establish the AD102 target through public control correlation, firmware dataflow, or read-only evidence before any write. The GA102 offsets are not a safe hypothesis to execute.
3. Blackwell: benchmark raw-3 behavior first. It determines whether there is a meaningful delta to pursue. Treat FSP PRC object enumeration and official FMC symbol/data analysis as the architecture-correct research directions; discard the GA Booter-payload route.
4. In all cases, record the exact driver tag, firmware hashes, control outputs, and benchmark mode. Gadget offsets and cached speed-select reports are version-sensitive.
