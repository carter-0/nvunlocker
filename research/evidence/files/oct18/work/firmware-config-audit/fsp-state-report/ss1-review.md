# SS1 ordinary-API trial: independent source review

No additional blocking issue found in the reviewed snapshot. This is a source review only; this agent did not run the trial, contact the VM, or edit the operational scripts. Input hashes and independently constructed wire bytes are in `ss1-review-snapshot.json`.

## Request scope and encoding

`ss1_api.py:8–10,33–51` fixes the address at `0x823820` and accepts writes only of test `8` or stock `0x5007`. It issues ordinary control `0x20800122` with exactly one operation. The descriptor is 32 bytes; opcode `1` is WRITE32 and type `0` is GLOBAL. High value and mask fields are zero, and the low AND-NOT mask is `0xffffffff`.

Official 580.95.05 `ctrl2080gpu.h:504–507,644–668,687–745` documents the descriptor, constants, and formula `new = (read & ~regAndNMaskLo) | regValueLo`. Thus these descriptors request the exact low DWORD and no neighboring DWORD. The 48-byte outer parameter structure uses zero-initialized targets, reserved fields, transactional flag, and route fields. Both RM and per-operation status are checked. A successful request is separately distinguished from observed readback.

Independent expected request bytes:

```
test:  01000000000000000000000020388200000000000800000000000000ffffffff
stock: 01000000000000000000000020388200000000000750000000000000ffffffff
```

The imported identity check requires exactly one NVIDIA GPU, the expected PCI/subsystem IDs at the fixed BDF, UUID, memory amount and driver. Both clients also require default override parameters. The main procedure verifies exact stock immediately before its sole test request; restoration writes only when the read value is exactly `8`, treats stock as an idempotent success, and refuses a third value.

## Guard and reporting lifecycle

The guard is a systemd transient service, independent of the invoking shell, with its own open RM client. It confirms stock before its readiness marker, then restores at 60 seconds or on the completion marker. The service is bounded with `RuntimeMaxSec=95` and `TimeoutStopSec=5`. The main process is bounded to 45 seconds, checks that the guard is active before writing, and restores in `finally`. Its precision subprocess is bounded to 15 seconds; the probe binary and module file are pinned by SHA-256 before the trial.

The wrapper additionally invokes a bounded immediate restore after abnormal completion, waits up to 30 seconds for the independent guard's result, and fails if the guard result is absent, lacks `stock_verified`, or contains restoration/close errors. Main and guard persist their reports when close raises. The wrapper compares before/after module parameters and bounds the final `nvidia-smi` check. These changes address the previously reported lifecycle and reporting gaps.

The source can enforce its address/value scope and record whether restoration was verified. Successful hardware acceptance or recovery remains an observed trial result, not something established by this static review.
