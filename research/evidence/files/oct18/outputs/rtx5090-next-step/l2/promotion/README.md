# Fetch promotion: available on the stock card

The L2 register investigation identified 64-byte and 128-byte fetch promotion. Fetching a larger aligned region can help when later dependent loads read neighboring fields. In a 512 MiB synthetic record traversal, 64-byte promotion improved the two-sector case from approximately 1.11 to 0.56 ms; 128-byte promotion improved the four-sector case from 2.33 to 1.00 ms. However, 128-byte promotion slowed the single-sector case from 0.53 to 0.70 ms.

**These gains do not require an unlock.** Ordinary PTX `ld.global.cg.L2::64B` / `L2::128B` hints matched the hardware changes. NVIDIA's per-context driver command `NV0090_CTRL_CMD_PROGRAM_VIDMEM_PROMOTE` (`0x900107`, two 32-bit fields) also produced the same results. Both paths worked with all three tensor/workstation/line overrides disabled and LTC host-write permissions closed. All 21,760 outputs per case matched CPU references and per-case hashes matched across states.

The included tracing shim records only its own process's channel-group allocations. After an initial CUDA workload creates the GR context, its exported function `owned_vidmem_promotion(size)` requests none (0), 64 bytes (1), or 128 bytes (2) through the driver's normal API. It modifies no NVIDIA binaries and needs no PMU helper. This permits a context-wide policy without editing each kernel's load instructions.

This is a controlled research prototype with a fixed set of live channel groups. It is not a general-purpose interposer for applications that repeatedly destroy and recreate contexts. CUDA also creates copy-only groups; those return `NV_ERR_INVALID_STATE` and are skipped. Always restore size zero before destroying the context.

```sh
cd /root/tensor-unlock/next-step/l2/promotion
gcc -O2 -shared -fPIC owned_channel_promotion.c -ldl -pthread -o libowned_channel_promotion.so
/usr/local/cuda/bin/nvcc -O3 -std=c++17 -arch=sm_120a probe.cu -ldl -o probe
LD_PRELOAD="$PWD/libowned_channel_promotion.so" ./probe <<'INPUT'
baseline
rm64
rm128
rmrestore
quit
INPUT
```

Without the shim, use the commands `baseline`, `hint64`, `hint128`, `restored`, `quit` to compare ordinary PTX hints. `baseline` initializes and warms the context before the driver-policy calls. The prototype is tested on this R580/170-SM RTX 5090 setup. No general application speedup is established.
