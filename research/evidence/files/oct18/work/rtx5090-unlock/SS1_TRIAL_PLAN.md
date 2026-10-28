# Reviewable SS1-only ordinary API experiment

Prepared target: RTX5090 UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, driver 580.95.05, PCI `10de:2b85`, subsystem `1043:89e3`, memory 32607 MiB. Runtime PTOP independently confirmed the FUSE aperture at `0x820000`. Target is only the already-established selector-1 DWORD at `0x823820`.

The test uses the exported `GPU_EXEC_REG_OPS` API `0x20800122` and its normal administrator validation. No plugin/internal interface, validation change, firmware/module change, FSP command, SS0, other register, or raw MMIO path is used.

The official `ctrl2080gpu.h` defines WRITE32 as opcode 1, GLOBAL as type 0, and the update as `new = (read & ~regAndNMaskLo) | regValueLo`. The fixed test descriptor is `offset=0x823820,value=8,mask=0xffffffff`; the fixed restore descriptor differs only in `value=0x5007`. Independent byte unpacking verified all 32 bytes and both RMW formulas.

Before the test write, a separate systemd service opens its own normal RM client, verifies the exact stock preimage `0x5007`, writes a readiness file, and keeps the client open. At 60 seconds, or when the main process requests completion, it independently reads selector 1 and restores `0x5007` if the value is exactly 8. It verifies the final value. It issues no write if stock is already present and refuses an unexpected third value.

The main process also keeps a normal RM client open. It records a baseline precision probe, verifies preimage `0x5007`, issues exactly one test WRITE32, and reads back once. If denied or unchanged, it records the negative and stops testing. If 8 reads back, it runs the existing native-format correctness/throughput probe. Its `finally` restores stock, verifies it, asks the independent guard to finish, and runs the restored precision probe. The shell has an additional immediate restore invocation on abnormal exit; the independent guard survives loss of the shell.

All exact request/response bytes, per-op statuses, preimage/readback, precision files, default parameters and dmesg are retained. No selector-0 expansion occurs without review of this result.

Prepared files:

- `ss1_api.py`: fixed address/value API and exact guarded restore.
- `ss1_restore_guard.py`: independent timed or immediate restore.
- `ss1_direct_trial.py`: main one-write experiment and finally restoration.
- `run_ss1_direct_trial.sh`: service launch, readiness gate, timeout and evidence capture.

Local validation: Python/shell syntax checks; fixed descriptor unpack/RMW formulas; four restore tests (stock no-op, test→stock, unknown-value refusal, failed-restoration detection).
