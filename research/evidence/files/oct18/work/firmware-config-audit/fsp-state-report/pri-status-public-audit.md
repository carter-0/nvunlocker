# Public-source check of GB202 PRI status semantics

The available public sources do **not** establish read-clear, write-one-to-clear, or other acknowledgement semantics for the firmware-selected GB202 addresses `0x120058`, `0x123120`, `0x123124`, and `0x123128`. This audit does not recommend a hardware read on that incomplete basis.

The firmware-trace agent supplied these concrete addresses: selected function `0x1598024` reads `0x120058` bit 10 and then `0x123120`, `0x123128`, and optionally `0x123124`; `0x1596c60` examines bit 3 of `0x120058` and calls `0x15965f8`. This report only covers the independent public-source search; the firmware agent owns the implementation and clearing-path trace.

No definitions for `0x123120`, `0x123124`, or `0x123128` were found in local official open driver 580.95.05, current main, or GPU-admin-tools sources, including alternate hexadecimal, decimal and relative-address forms. `0x120058` appears in `src/common/inc/swref/published/nvswitch/lr10/dev_pri_ringmaster.h:61`, but that is an NVSwitch LR10 definition. It lacks the observed bit 10 and names bit 3 `RING_ENUMERATION_FAULT`; this is not evidence of GB202 semantics.

The public host-driver configurations explicitly disable the PrivRing implementation:

- `open-gpu-580.95.05/src/nvidia/generated/rmconfig.h:693`: `RMCFG_MODULE_PRIV_RING 0`.
- `open-gpu-main/src/nvidia/generated/rmconfig.h:714`: `RMCFG_MODULE_PRIV_RING 0`.

The separate GB202 RISC-V header defines relative `PRIV_ERR_STAT +0x420` (RW), `PRIV_ERR_INFO +0x424` (R), `PRIV_ERR_ADDR +0x428` (R), `PRIV_ERR_ADDR_HI +0x42c` (R), and `HUB_ERR_STAT +0x430` (RW). It does not provide the requested bitfield or acknowledgement semantics, and those offsets are not the selected PrivRing addresses. They must not be substituted for this path.

This was a read-only local-source search. No VM or device actions were performed.
