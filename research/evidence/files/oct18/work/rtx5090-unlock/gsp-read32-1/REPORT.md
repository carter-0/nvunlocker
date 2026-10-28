# Stock GSP register-read diagnostic

One fixed, transactional batch of seven READ32 operations completed through the ordinary exported `NV2080_CTRL_CMD_GPU_EXEC_REG_OPS` (`0x20800122`) API. Overall RM status and every operation status were zero/success. No WRITE operation, register mask, raw MMIO access, driver change, allowlist change, or FSP message was used.

## Why this API

The proposed `GPU_EXEC_REG_OPS_NOPTRS` (`0x2080019d`) is declared in `ctrl2080gpu.h`, but its comment reserves it for GSP plugins because it may override access restrictions. It has no exported host method in stock 580.95.05. It was not invoked.

The ordinary API is exported in `g_subdevice_nvoc.c` (method ID `0x20800122`). `subdevice_ctrl_gpu_regops.c` validates its offsets through `gpuValidateRegOps(..., bSkipPermissionValidation=NV_FALSE)` and then, for `IS_GSP_CLIENT`, calls `NV_RM_RPC_GPU_EXEC_REG_OPS`. The corresponding `rpcGpuExecRegOps_v12_01` serializes the descriptors into RPC function 50 and copies the returned per-operation status and value fields. No host CPU register-read branch is executed by this handler for the GSP client.

`gpuValidateRegOffset_IMPL` checks BAR bounds. It checks the user register allowlist for non-administrator callers; this experiment used the already-authorized root identity without changing any permission setting. This is the interface's normal administrator behavior, not a modified validation path.

## Values

| Address | Field / purpose | GSP API value | Host baseline |
|---|---|---|---|
| `0x000000` | PMC_BOOT_0 identity control | `0x1b2000a1` | Valid GB202 identity control |
| `0x82381c` | SM speed selector 0 | `0x73776045` | Same |
| `0x823820` | SM speed selector 1 | `0x00005007` | Same |
| `0x823804` | Observed FUSE offset `+0x3804` | `0x80842bcf` | Same |
| `0x820040` | Observed FUSE offset `+0x40` | `0x00000000` | No fresh raw CPU read made |
| `0x8203f0` | Observed FUSE offset `+0x3f0` | `0x00000000` | No fresh raw CPU read made |
| `0x1381e4` | Jtag predicate register | `0x00000000` | No fresh raw CPU read made |

The GSP-observed selector and `+0x3804` values agree with the read-only post-reboot host snapshot. This establishes consistency at the stock baseline; it does not yet show what GSP reads during a boot with override keys active or establish whether a subsequent hardware write would be accepted.

The original capture labels call `+0x40` EN_SW_OVERRIDE, `+0x3f0` FEAT_OVR_DISABLE, and `+0x3804` a privilege mask. Those names were hypotheses inherited from the proposed experiment. The subsequent GB202-specific static audit did not verify those three names or their bitfield semantics; interpret them here only as observed offsets. The selector offsets `+0x381c/+0x3820` are positively bound to the firmware callback.

The Jtag predicate function in the independent static trace returns the inverse of bit 3. The observed zero would therefore yield one if that function were called, but its call is gated by a separate runtime object flag. The constructor initializes that flag to zero on GB202. The register read alone does not reveal the runtime object flag or prove the call occurred.

## Verification and artifacts

`result.json` preserves exact input/output array bytes, all statuses, values and the identity gate. Offline validation checked all seven 32-byte descriptors: operation=READ32, type=GLOBAL, all masks zero. Default driver parameters are byte-identical before/after. The exact FP32 sentinel remains `1025.00390625`; no new Xid appeared.

- Immutable archive: `../gsp-read32-1.tar.gz`
- SHA256: `af827cf967acb664b8e6de3c86264ac592bcad4176e72a3e50497c8ae3b2bec5`
- Capture source: `../read_gsp_regops.py`
- Machine summary: `analysis-summary.json`

No further register operation was attempted after this successful batch.
