# L40 Tensor + 350 W configuration

Tested on Ubuntu@gpu-host-018.invalid, GPU-66369e21-86fb-cef6-1d23-cf77247719ea,
L40 26b5:169d, VBIOS 95.02.39.00.01, Linux 6.8.0-90-generic and NVIDIA 580.126.09.
This adds a working 350 W power setting to the Tensor unlock. Matched 4096-square
GEMMs improved about 20%: FP16/BF16/TF32 approximately 136/137/102 to 164/164/122
TFLOPS. No physical L40S was benchmarked. Boost remains 2490 MHz; memory 9001 MHz.

On this VM the package is installed in /opt/l40-power-unlock and the base Tensor
bootstrap is in /opt/l40-unlock. Enable with:

    sudo bash /opt/l40-power-unlock/enable.sh

It loads the temporary proprietary driver with GSP disabled, enables Tensor
selectors before initialization, and keeps the power limit through persistence.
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

The power module changes one host RM byte: .text+955df3 (file+40), 76 to eb,
bypassing the request's upper-bound rejection. patch-driver.py accepts the
matching 580.126.09 proprietary kernel/nvidia/nv-kernel.o_binary path; rebuild
with the matching NVIDIA kernel interface and Linux headers. The bundled module
contains only this power patch. Experimental clock patches and policy flags
were excluded because they produced no additional measured performance.
