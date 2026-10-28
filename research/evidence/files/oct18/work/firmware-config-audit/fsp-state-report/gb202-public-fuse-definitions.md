# Public GB202 fuse-definition search

No authoritative definitions for the proposed GB202 mappings `+0x40 = EN_SW_OVERRIDE`, `+0x3f0 = FEAT_OVR_DISABLE`, or `+0x3804 = PLM` were found in the inspected official `open-gpu-580.95.05`, current `open-gpu-main`, and `gpu-admin-tools` sources. These labels remain unconfirmed.

The current main tree's GB202 `src/common/inc/swref/published/blackwell/gb202/dev_fuse_zb.h:26–33` defines only `NV_FUSE_ZB_OPT_FPF_GSP_UCODE1_VERSION` at `0x41c0` and `NV_FUSE_ZB_OPT_FPF_SEC2_UCODE1_VERSION` at `0x4140`, both with data bits `14:0`. Their `__PRIV_LEVEL_MASK` metadata is `0xfc`; this does not identify a register at `+0x3804`.

The 580 tree has no GB202-specific fuse header. The GPU tools have no GB202 fuse module and contain none of the requested field names. `FEAT_OVR` hits in the locally modified 580 FSP source were checked against its Git diff: they are local audit additions, not published NVIDIA definitions. Older architecture layouts were not treated as proof for GB202.
