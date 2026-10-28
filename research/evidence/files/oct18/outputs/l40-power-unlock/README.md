# L40 Tensor + 350 W + 2520 MHz configuration

Tested on Ubuntu@gpu-host-018.invalid, GPU-66369e21-86fb-cef6-1d23-cf77247719ea,
L40 26b5:169d, VBIOS 95.02.39.00.01, Linux 6.8.0-90-generic and NVIDIA 580.126.09.
This adds a working 350 W power setting and 2520 MHz boost to the Tensor unlock. Matched 4096-square
GEMMs improved about 20%: FP16/BF16/TF32 approximately 136/137/102 to 164/164/122
TFLOPS from the power change. The clock change is a further 1.2% frequency increase.
The GPU's clock64/globaltimer counters and NVML both measured 2520 MHz.
No physical L40S was benchmarked. Memory remains 9001 MHz.

On this VM the package is installed in /opt/l40-power-unlock and the base Tensor
bootstrap is in /opt/l40-unlock. Enable with:

    sudo bash /opt/l40-power-unlock/enable.sh

It loads the temporary proprietary driver with GSP disabled, enables Tensor
selectors before initialization, keeps the power limit through persistence,
then applies the clock offset and runtime performance-table limits.
The installed stock driver and firmware files are unchanged. No boot service
was added. The scripts use this card's captured stock selectors 67813188/0.

The driver briefly reinstates half-rate FP16-accumulation and integer selectors
during initialization. enable.sh waits for their readback to settle to full
speed before returning (about 1.5 seconds idle in the measured reload). CUDA
jobs can then run normally. The earlier stale-JIT-cache explanation was not
established: cached binaries were identical, and cached runs reached full
throughput after the register state changed. No cache wrapper is required.

Restore the original installed driver, selectors and power policy with:

    sudo bash /opt/l40-power-unlock/restore.sh

Return only the clock settings to 2490 MHz while retaining Tensor + 350 W with:

    sudo python3 /opt/l40-power-unlock/clock-limit.py 2490

Use 2520 with the same command to re-enable the clock increase.

The power change edits one host RM byte: .text+955df3 (file+40), 76 to eb,
bypassing the request's upper-bound rejection. patch-driver.py accepts the
matching 580.126.09 proprietary kernel/nvidia/nv-kernel.o_binary path; rebuild
with the matching NVIDIA kernel interface and Linux headers.

The clock change initializes the programmable clock-domain positive offset
allowance to 30 MHz at .text+1a047e: 410fb7842448010000 becomes
b81e00000090909090. Normal offset request validation is retained. clock-limit.py
sets GPC target/maximum pairs in runtime VPSTATE slots 0, 1 and 3 to 2520 MHz
through RM controls 2080a0a6/2080e0a6, and applies a +30 MHz GPC offset. Both parts
are needed. No additional RegistryDwords flags are used. The earlier clock
validation-bypass experiment is excluded.

driver/nvidia-power350-only.ko preserves the previous module without the clock
allowance change. The installed stock kernel modules and VBIOS are untouched;
rebooting requires re-running enable.sh.
