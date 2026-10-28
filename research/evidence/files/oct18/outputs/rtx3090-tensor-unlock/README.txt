RTX 3090 Tensor FP32-accumulation unlock — experiment record
18 October 2026

STATUS
The VM was left unlocked, running the original 580.95.05 driver, with no
benchmark still running and no recovery timer armed.
A genuine throughput increase was measured on the rented RTX 3090.
Two complete bootstrap runs succeeded, including one after a gate-relock probe.
The driver query reported all nine SM issue-rate fields at full rate afterward.
This package is scoped to that exact GPU and software stack; it is not a
universal consumer-card installer.

VALIDATION
40 complete matrix comparisons (20 cases before and after sustained load),
2,404,488 elements checked against an independent scalar FP64 reference:
zero error. 102,000 4096-square FP32-accumulating GEMMs over
120.937 seconds, with 102 full-output comparisons against the
stock-validated result: zero mismatches. Maximum sampled GPU temperature:
81 C; maximum sampled board power: 350.36 W (existing limit 370 W).

WHAT CHANGED
A port of bendy2's CMP 90HX GA102 bootstrap opens the protected feature-
override register gate. The two volatile SM speed-selector words are then
set to 0x88888888 and 0x00000008. The temporary bootstrap module is unloaded,
the PCI function is reset, and the original installed NVIDIA driver resumes.
The OTP fuse values remain unchanged. No VBIOS was flashed, no physical fuse
was programmed, and no host-driver or hypervisor changes were required.

TESTED MACHINE
RTX 3090, 82 SMs, 24 GiB; PCI 0000:00:07.0, 10de:2204/10de:1454.
UUID GPU-8187c1df-1c08-ad9e-1503-750776a2eeac.
VBIOS 94.02.59.00.DD. Ubuntu 22.04.5, kernel 6.8.0-59-generic.
Stock open NVIDIA driver 580.95.05. Temporary module 580.159.03.
CUDA compiler/runtime 12.8; cuBLAS 12.8.4.1. PCI reset method: FLR.

MEASURED RESULTS (initial stock -> first unlocked run)
Dense direct MMA, FP16 input / FP32 accumulation: 72.24 -> 139.32 TFLOPS.
Dense direct MMA, FP16 input / FP16 accumulation: 144.23 -> 143.75 TFLOPS.
cuBLAS FP16 input / FP32 accumulation:
  2048 square: 59.30 -> 89.24 TFLOPS (1.50x)
  4096 square: 62.89 -> 119.84 TFLOPS (1.91x)
  8192 square: 77.49 -> 119.33 TFLOPS (1.54x)
Final reapplication reproduced 139.55 TFLOPS in direct FP32 MMA and
119.84 TFLOPS in 4096-square cuBLAS. The packaged recovery command was
tested and verified with the driver query, then the unlock was reapplied.
All six cuBLAS output hashes matched stock byte-for-byte; 128 CPU-double
reference samples per result passed. Direct-MMA checked outputs were exact.
Restoring original selectors returned the direct FP32 result to 72.24 TFLOPS.
NVIDIA's RM query independently reported FMLA32 and IMLA4 at half rate in
stock mode. See evidence files for additional validation and repeat runs.

These are dense operation counts (multiply plus add = two operations), not
sparse/marketing rates. GPU clocks varied with boost; a requested clock lock
was not honored. The unchanged FP16 control and reversible A/B results are
stronger evidence than an unnormalized peak number. This does not imply a
2x speedup for all AI models, FP32 CUDA arithmetic, or memory-bound workloads.

USING THE ALREADY-PREPARED VM
The working files live in /root/tensor-unlock.
Unlock, or reapply after a state reset:
  bash /root/tensor-unlock/unlock.sh
Switch to original performance settings once the gate is open:
  bash /root/tensor-unlock/switch_mode.sh stock
Re-enable full selectors once the gate is open:
  bash /root/tensor-unlock/switch_mode.sh unlocked
Emergency/best-effort recovery to stock compute settings and installed driver:
  bash /root/tensor-unlock/restore_stock.sh
Run benchmarks:
  cd /root/tensor-unlock
  LD_LIBRARY_PATH=/usr/local/cuda-12.8/lib64 ./tensor_probe
Run the independent reference and sustained-load checks:
  LD_LIBRARY_PATH=/usr/local/cuda-12.8/lib64 ./validate

Run the unlock with no CUDA workload active. Scripts intentionally refuse a
different board, kernel, or installed driver. A recovery timer is armed during
the full bootstrap. About one minute in the temporary firmware stage is
expected: the original exploit deliberately causes a Booter timeout. An
initialization failure from the temporary module is expected before handoff.
Do not start GPU clients while that stage is running.

RECOVERY LIMITS
Restoring stock performance means restoring the recorded selector values and
the original driver. It does not undo every aspect of firmware security state.
The opened privilege gate survives the tested FLR. A one-time attempt to write
its original mask back produced a different locked mask (0xfffffcee), so that
operation is deliberately excluded from the recovery script. A full reset of
all security state may require a host-level power cycle; this was not tested.
No automatic boot service or persistent replacement driver was installed.
Persistence across host reboots, arbitrary driver versions, other 3090s and
3080 variants is not established by this experiment.

REBUILDING THE TEMPORARY MODULE
Use NVIDIA's official open-gpu-kernel-modules tag 580.159.03 and matching
580.159.03 firmware from its official Linux driver archive. Do not replace
the installed working driver. The exact modified-source patch is included.
In a clean clone:
  git checkout 580.159.03
  git apply /path/to/rtx3090-58015903-experiment.patch
  make -j16 modules CC=gcc-12
The matching kernel headers must be installed. The existing VM already has
the source, compiled module, and staged firmware in /root/tensor-unlock.
Matching GSP firmware was extracted (not installed) from:
https://us.download.nvidia.com/XFree86/Linux-x86_64/580.159.03/NVIDIA-Linux-x86_64-580.159.03.run
The gsp_ga10x.bin and gsp_tu10x.bin files were copied alongside the existing
firmware into /lib/firmware/nvidia/580.159.03/. Existing 580.95.05 files were
left intact.
Benchmark build:
  /usr/local/cuda-12.8/bin/nvcc -std=c++17 -O3 -arch=sm_86 tensor_probe.cu -lcublas -o tensor_probe
  /usr/local/cuda-12.8/bin/nvcc -std=c++17 -O3 -arch=sm_86 validate.cu -lcublas -o validate

ATTRIBUTION / RESEARCH TRAIL
Original GA102 exploit and patch: https://github.com/bendy2/cmp90hx
Examined commit ca62a90451b2166f87b1c833f19ec8da4703bed5.
The included RM query is adapted from that project's script for this board
and GeForce stock rates. The port, measurement harness, selector controller,
and recovery/orchestration scripts were developed during this experiment.
Additional research: https://github.com/WildFlash1st/cmp90hx-unlock
Examined commit 76940ae583281daa2b883518a2e89b56c11d3a46.
Register comparison: https://gist.github.com/JRex286/0480d2b2b35ad594e57b6543952be307
NVIDIA source: https://github.com/NVIDIA/open-gpu-kernel-modules/tree/580.159.03

Do not interpret a successful register write alone as proof of an unlock.
The numerical tests, reversible throughput change, and runtime rate query
are the evidence for the result on this particular card.
