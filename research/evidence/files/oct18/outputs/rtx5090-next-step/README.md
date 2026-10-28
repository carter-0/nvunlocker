# RTX 5090: tensor throughput, memory sharing, graphics and L2 retention

## Extended L2 retention

A further hardware control now extends the persisting-cache quota beyond CUDA's advertised 60 MiB maximum. The 14-way setting (nominally 84 MiB) reduced the dependent-load portion of an 80 MiB cache-sensitive test from **0.614 ms to 0.330 ms, about 1.86× faster**. A 16 MiB control was unchanged, all checked outputs matched CPU references, and restoring the quota restored the slower result. The 15-way setting also improved an 88 MiB case by about 1.73×. These tests interleave a 256 MiB streaming workload; its time is excluded from those figures.

Those synthetic figures use a fixed full-persistence policy. In unmodified PyTorch FlashAttention, after testing ordinary CUDA hit-ratio tuning, the extended quota gave a further **12% and 22% attention-stage speedup** for 80 and 88 MiB KV caches. Including the streaming workload reduced the benefit to under 1% and about 3%. All output elements matched across states. This is an isolated attention result, not a full-model inference gain; [the L2 notes](l2/README.md#pytorch-flashattention-comparison) contain the fairer tuned comparisons.

The primitive also opens CPU access to the relevant LTC registers. That permission survives a stock-driver reload, allowing the quota to be controlled with the original PMU variable restored and no temporary helper active. An optional application-scoped controller and reproduction commands are in [l2/README.md](l2/README.md). It increases priority retention within the existing 96 MiB cache, with a tradeoff against other traffic. It adds no physical cache or tensor arithmetic capacity. A 16-way experiment stalled the GPU and produced incorrect results; that setting is excluded.

## One command for all three overrides

The new combined control enables or restores tensor throughput, workstation capabilities and smooth-line throughput in one bootstrap/cleanup cycle:

```sh
bash /root/tensor-unlock/next-step/all.sh status
bash /root/tensor-unlock/next-step/all.sh enable
bash /root/tensor-unlock/next-step/all.sh restore
```

`restore` returns all three fields to their original settings. `enable` applies all three and leaves the PMU's original variable in place after a stock driver reload. An already correct, clean state is a no-op. Keep `all.sh`, `all_control.py` and `finish_unlock.sh` together with the existing pinned PMU package. Stop GPU applications and unload `gdrdrv` before a state change, as for the individual controls below.

The combined restore → enable sequence passed native tensor-output and FP32 precision checks. A real 2 MiB CUDA DMA-BUF export is rejected in the restored state and succeeds after enabling. The cached workstation flag refreshes correctly, all three register settings match, and repeated enable avoids driver reloads. No clocks or voltages are changed. The individual commands remain available for selecting only particular overrides.

## Smooth-line throughput unlock

A second feature field now removes a large OpenGL smooth-line slowdown on this RTX 5090. In the headless EGL test, the same stock NVIDIA driver renders the same images roughly **49–55 times faster**:

| Workload | Original field | Unlocked field | Gain |
|---|---:|---:|---:|
| Smooth lines, width 1 | 195.9 ms | 3.55 ms | 55× |
| Smooth lines, width 4 | 389.3 ms | 7.93 ms | 49× |

Each timing covers 32 draws of 1,048,576 vertices at 1024×1024, measured with OpenGL GPU timer queries. These are specialized primitive-throughput results, not a general gaming or CAD application speedup. Ordinary lines, triangles and points showed no comparable improvement. Clocks, voltages and power limits remain at their stock settings.

```sh
bash /root/tensor-unlock/next-step/graphics.sh status
bash /root/tensor-unlock/next-step/graphics.sh enable
bash /root/tensor-unlock/next-step/graphics.sh restore
```

The control sets bit 3 of volatile feature register `0x823808`, leaving its two data bits at zero. With memory sharing enabled, `0x900080` becomes `0x900088`, and readout `0x823814` changes from `0x333` to `0x330`. It preserves the workstation and tensor overrides. The workstation controls also preserve this new graphics field. Keep `graphics.sh`, `graphics_state.py`, `graphics_control.py`, and `finish_unlock.sh` together; the existing PMU package is required, as for the other controls. Stop GPU applications before a state change because cleanup reloads the stock driver.

The speed change works inside a single already-open OpenGL context. The two data bits select measured times of approximately 3.54, 49.27, 98.13 and 195.83 ms for values 0, 1, 2 and 3 respectively. Returning to the original setting restores the slowdown. All five saved 4 MiB images from this experiment compared byte-for-byte equal. No driver or firmware file is patched. The tested control removes the temporary helper after applying the field.

The line field also works independently of the workstation flag: with that flag off, narrow smooth lines improve from 235.2 to 5.49 ms, and wide smooth lines from 389.3 to 7.93 ms. Both before/after image pairs compared byte-for-byte equal. Changing the workstation flag itself changes narrow-line rasterization in this test, so the image comparisons are made within each flag setting. Both flags together give the fastest tested narrow-line result. Compatibility-profile smooth points and polygons showed no additional gain.

The new control passed enable → restore → enable, stock-driver cleanup and a repeated-enable no-op. Tensor precision checks and an actual CUDA DMA-BUF export passed with all three unlocks enabled. The benchmark source and small results are in [graphics/](graphics/).

Further tests found the same field accelerates dashed smooth lines by about 26× (142.4 → 5.47 ms). It produced no comparable gain with 4×/8× MSAA, ordinary stippled lines or polygons, XOR logic operations, clip distances, or pixel readback. The second lower feature field at bit 11 produced no improvement in these tests and remains at its original setting. A subsequent comparison also found no gain across ten 2D/3D texture-filtering cases (RGBA8, RGBA16F and RGBA32F, nearest/linear) or scalar FP32/FP64, packed FP16, integer MAD and DP4A arithmetic. Texture outputs matched across states and scalar reference checks passed. Further tests of RGBA8/16F/32F fill and additive blending, geometry-shader output and tessellation also found no gain from the bit-11 field; all per-workload images matched.

## Additional workstation graphics features

The existing `workstation.sh enable` command also enables these verified OpenGL capabilities. No additional register change is required:

| Capability | Workstation flag off | Workstation flag on |
|---|---|---|
| Deep 3D textures using immutable storage | Maximum depth 16,384 | Depth 32,768 works |
| Offscreen multisample image/render targets | 32 samples maximum | 64 samples work |
| Geometry and tessellation shaders during multiview rendering | Extension rejected by compiler | Two distinct views rendered correctly |
| Deep OpenGL textures shared with CUDA | GL allocation above 16,384 slices rejected | CUDA correctly samples the 32,768-slice GL texture |
| GLX copies between separate context buffer namespaces | `GLX_NV_copy_buffer` not advertised | Both bound and named copy APIs work |

The deep-texture test allocated a `4 × 4 × 32768` R32UI texture, uploaded unique values, and verified all 524,288 texels through GPU sampling. **Use `glTexStorage3D` followed by `glTexSubImage3D`: `glTexImage3D` still rejects depths above 16,384 on this driver.** The queried deep-texture width/height limit is 8,192, but the test does not establish that every format or combination of maximum dimensions is allocatable. The extension provides separate depth and width/height limits; see NVIDIA's [NV_deep_texture3D specification](https://registry.khronos.org/OpenGL/extensions/NV/NV_deep_texture3D.txt).

CUDA can import the unlocked deep OpenGL texture and correctly sample all 524,288 texels. **Native CUDA already supports this depth with the workstation flag off**; the gain is interoperability with the expanded OpenGL storage capability. To run the optional interop probe, build its adjacent helper with `nvcc -O3 -std=c++17 -arch=sm_120a --shared --cudart=shared -Xcompiler=-fPIC -Xlinker=-rpath,/usr/local/cuda/lib64 cuda_gl_deep.cu -o libcuda_gl_deep_next.so`, then run `python3 cuda_gl_deep.py`. CUDA and OpenGL development headers are required.

The 64-sample test used a 16 × 16 R32UI multisample texture attached to a complete framebuffer. GPU image writes, texture reads and per-sample fragment rendering each passed all 16,384 sample checks. The API returned 64 distinct sample positions. Stock configuration rejects the 64-sample allocation. EGL window/pbuffer configurations still expose only up to 8 samples; the higher counts were tested with offscreen texture/framebuffer objects.

The multiview test used a geometry shader to generate different output for each of two views and checked all 512 pixels. The same shader is rejected with the workstation flag off and works again after re-enabling it. The tessellation control and evaluation stages now also pass a separate two-view test: all 512 pixels contain their expected view-specific values. The tessellation shader is rejected with the flag off and works again after re-enabling it. See [EXT_multiview_tessellation_geometry_shader](https://registry.khronos.org/OpenGL/extensions/EXT/EXT_multiview_tessellation_geometry_shader.txt).

These tests ran enabled → disabled → enabled with the stock driver and unchanged probe sources. The API inventory covered 140 named CUDA attributes; only the three previously identified sharing attributes changed.

`GL_ARB_cl_event` now works in the GLX probe: OpenCL fills a shared buffer, OpenGL waits on the release event, and all 4,096 words read back correctly without a preceding host OpenCL wait. **This also works with the workstation flag off**, despite the extension being unadvertised there, so it is not an additional hardware unlock. The earlier release error came from a missing `libOpenCL.so` loader name: NVIDIA's GL library could not initialize its OpenCL callbacks although `libOpenCL.so.1` was installed. Installing the standard Ubuntu `ocl-icd-opencl-dev` package fixed it without changing NVIDIA binaries. The working probe is `workstation-graphics/cl_event_glx.py`; it requires an NVIDIA X server and `DISPLAY` (for example, the supplied temporary `:99` server). EGL sharing remains unverified.

GLX also newly advertises `GLX_NV_copy_buffer`. Both `glXCopyBufferSubDataNV` and `glXNamedCopyBufferSubDataNV` successfully copied about 2 MiB between two contexts with separate buffer namespaces. Each test checked all 524,288 destination words, including unchanged regions outside the copy. This establishes copies within one process on this GPU, not cross-process or multi-GPU transfers. See the [GLX extension specification](https://registry.khronos.org/OpenGL/extensions/NV/GLX_NV_copy_buffer.txt). The optional probe needs a running NVIDIA X server and `DISPLAY`; the supplied `glx_server.py` manages a temporary headless server on `:99` on this pinned VM. Stop that server before changing the hardware flags.

A Vulkan inventory adds `VK_NV_present_barrier` with the workstation flag. Its feature query returns true and creating a device with the feature enabled succeeds. The headless Xlib surface reports `presentBarrierSupported = false`, so actual synchronized presentation is unverified on this VM. The extension is intended to synchronize presentation across swapchains; see the [Khronos specification](https://docs.vulkan.org/refpages/latest/refpages/source/VK_NV_present_barrier.html).

Read-only functional probes and compact results are in [workstation-graphics/](workstation-graphics/). These are additional features exposed by the existing workstation override, not additional tensor speedups.

## OpenCL shared-memory/cache control

The workstation flag also enables `cl_nv_kernel_attribute`. On this pinned driver, the native `clSetKernelAttributeNV` / `clGetKernelAttributeNV` entry points reject the device with `CL_INVALID_DEVICE (-33)` when the flag is off, and work when it is on. Attribute zero requests the kernel's preferred shared-memory reservation in KiB, affecting the shared-memory/L1-cache split. The tested requests were default (`-1`), 0, 16, 32, 64 and 100 KiB. This was established by inspecting and exercising the installed library; these undocumented entry points should not be assumed stable across driver versions. The getter reports a preference, not a measurement of the actual hardware allocation.

An unchanged OpenCL kernel followed a randomized 64 KiB pointer chain with cached loads. With the workstation flag enabled, small/default reservations took about 0.07 ms, 32 KiB took 0.45 ms, and 64/100 KiB took 1.06 ms. Every run checked all 43,520 results. Disabling the flag made every setting fail and left timings near 0.07 ms; re-enabling restored the control and its effect. This establishes additional application control, **not a demonstrated speedup over the default**, which was already fastest for this workload. It does not expand physical on-chip memory or change clocks.

A second kernel actually initializes and reads 16 KiB of shared memory per block, followed by the cached pointer chain, with 680 blocks of 256 threads. Here the default is substantially slower than a manually chosen preference:

| State and setting | Kernel time |
|---|---:|
| Workstation flag off; attribute API rejected | 4.09–4.21 ms |
| Workstation flag on; default preference | 4.09–4.21 ms |
| Workstation flag on; 0/16/32 KiB preference | 0.251–0.258 ms |

That is approximately **16× in this deliberately cache-sensitive synthetic kernel**. All 174,080 outputs matched independent CPU reference values in each trial, and resetting the preference restored the slower time. The same source and inputs ran enabled → disabled → enabled. This is an OpenCL usability unlock that permits workload-specific tuning; it is not a general 16× speedup or additional tensor capacity. CUDA already has a documented [shared-memory/cache preference API](https://docs.nvidia.com/cuda/cuda-driver-api/cuda_driver_api/group__CUDA__EXEC.html), so this does not establish a new capability beyond what CUDA applications can configure.

The standalone probes and small captures are in [opencl/](opencl/). Run `python3 opencl/carveout.py` for the first case, or `CL_BLOCKS_PER_SM=4 CL_SCRATCH_BYTES=16384 python3 opencl/mixed_carveout.py` for the second, with the desired workstation state already selected. They change only their own kernel attributes and free the kernel/context on exit. No extra hardware bit is needed beyond `workstation.sh enable`.

## Workstation memory sharing

The workstation override now enables CUDA DMA-BUF export on this RTX 5090 using the stock NVIDIA driver. NVIDIA's unmodified GDRCopy also passes its data-validation tests for both ordinary CUDA allocations and CUDA virtual-memory allocations, including direct CPU writes checked through CUDA reads. The tensor throughput unlock remains active and its precision checks pass.

```sh
bash /root/tensor-unlock/next-step/workstation.sh status
bash /root/tensor-unlock/next-step/workstation.sh enable
bash /root/tensor-unlock/next-step/workstation.sh restore
```

These commands preserve the tensor unlock. They require it to be enabled first. Stop GPU applications and unload `gdrdrv`, if loaded, before changing state: the stock NVIDIA driver reload refreshes its cached capabilities. An already active, clean state returns without a reload.

The added control changes bit 23 of volatile register `0x823808`: the tested word changes from `0x100080` to `0x900080`, and the workstation status bit at `0x823814[8]` changes from zero to one. Activation uses the existing PMU/VFE helper, then removes that helper through a stock driver reload. It does not modify NVIDIA driver or firmware files, clocks, voltages, or power limits. Keep `workstation.sh`, `workstation_state.py`, `workstation_control.py`, and `finish_unlock.sh` together.

CUDA attributes for GPUDirect RDMA, RDMA with virtual-memory allocations, and DMA-BUF all change from zero to one. A real 2 MiB allocation export changes from `CUDA_ERROR_NOT_SUPPORTED` to a valid DMA-BUF descriptor. The forced-PCIe export flag remains unsupported; it is intended for a different platform configuration. No RDMA NIC or second GPU is present in this VM, so NIC-to-GPU RDMA and GPU-to-GPU transfers remain untested. This is not evidence that every workstation feature is enabled.

The [NVIDIA GDRCopy](https://github.com/NVIDIA/gdrcopy/tree/fcec3ce0bb40a97a6cc45dd4afeec4bccb509712) checkout and built tests are in `/root/tensor-unlock/next-sharing/gdrcopy`. Its standard companion module was loaded for testing and subsequently unloaded; the NVIDIA driver itself is unchanged. The successful tests were `data_validation_cumemalloc` and `data_validation_vmmalloc`. A short 2 MiB copy benchmark also completed, measuring approximately 23 GB/s CPU-to-GPU and 3.6 GB/s GPU-to-CPU on this VM; these are direct mapped-memory copy results, not RDMA network measurements.

## Tensor controls

The tensor throughput override survives a stock driver reload while the PMU returns to its original configuration. The controls below use that behavior to leave the card with its original PMU variable after either enabling the unlock or restoring stock throughput. The override has also survived multiple VM reboots; a physical power cycle remains untested.

Installed on the current authorized VM:

```sh
bash /root/tensor-unlock/next-step/manage.sh status
bash /root/tensor-unlock/next-step/manage.sh enable
bash /root/tensor-unlock/next-step/manage.sh restore
```

When the requested selectors and original PMU variable are already active, the command returns without reloading the driver. Otherwise it initializes the temporary helper if needed, changes the selectors, and reloads the stock driver to remove the helper. Stop GPU applications before changing state. Persistence mode remains enabled; these commands do not change clocks or voltages.

These scripts are pinned to this GPU and driver 580.95.05 and require the existing package at `/root/tensor-unlock/pmu-unlock`. Keep `manage.sh`, `finish_unlock.sh`, and `unlock_once.sh` together. `unlock_once.sh` is a shortcut for `manage.sh enable`; `finish_unlock.sh` alone cleans up an already enabled card.

The complete restore → native benchmark → enable → native benchmark sequence passed, including FP32 accumulation precision checks and original-variable verification after both operations. The instruction probe measured BF16/FP32 accumulation at 490.4 versus 905.6 FLOP/SM-cycle, with FP16 accumulation unchanged at 961.6; this probe includes instruction-loop overhead. A repeated enable command took the no-reload path. The original tensor-unlock archive remains unchanged.

## Ordinary FP8 gains without the unit-scale workaround

The existing hardware unlock also removes the restriction on ordinary E4M3 FP8 multiplication with FP32 accumulation. The earlier unit-scale instruction workaround is unnecessary for this tested path once the hardware unlock is active. No new selector setting is needed.

| Test | Stock | Unlocked |
|---|---:|---:|
| Ordinary FP8/FP32 instruction throughput, FLOPs/SM-cycle | 1,010 | 2,040 |
| Unit-scale FP8/FP32 instruction throughput, FLOPs/SM-cycle | 2,036 | 2,036 |
| Ordinary CUTLASS FP8/FP32 GEMM, 4096³, dense TFLOP/s | 412.8 | 684.6–684.7 |
| Unit-scale version of the same GEMM, dense TFLOP/s | 676.9 | 673.1–676.7 |

These captures used unlocked → stock → unlocked order with automatic stock clocks, unchanged binaries, and identical inputs. The instruction-rate gain is approximately 2×; the complete resident-buffer GEMM gains 65.8%. The instruction loop reached 972–1,002 dense TFLOP/s in the unlocked captures. This is a small benchmark set, not an application-wide speed guarantee. CUDA-event GEMM timings exclude allocation, transfers, and reference checks.

In each instruction capture, ordinary and unit-scale FP8 matched bit-for-bit on 262,144 random-input outputs and 262,144 FP32 precision-sentinel outputs. All six large GEMM outputs were byte-identical, and each run passed 1,024 independent CPU reference entries. The GEMM uses the earlier pinned CUTLASS binaries in `/root/tensor-unlock/crossgen-validation/fp8-gemm/build`. Small result files and the instruction probe source are in [fp8-hardware/](fp8-hardware/).

## Sparse and integer tensor coverage

The existing tensor control also nearly doubles sparse FP16/BF16 multiplication with FP32 accumulation. A new instruction probe measures approximately **1,022 → 2,035 dense-equivalent operations per SM-cycle** (1.99×), while dense FP16/BF16 measures 511 → 1,018. All 1,392,640 output values per mode and sample matched their expected values across all 170 SMs. Sparse figures count the operations of the equivalent matrix with its zeros included; they are not dense-workload FLOPS. The metadata follows NVIDIA's [documented 2:4 sparse MMA layout](https://docs.nvidia.com/cuda/archive/12.8.0/parallel-thread-execution/index.html#warp-level-matrix-instructions-mma-sp).

A full CUTLASS 2:4 sparse BF16 GEMM with FP32 accumulation/output at `4096 × 4096 × 4096` measures **398.3 TFLOP/s stock versus 525.0–532.7 TFLOP/s unlocked**, a **32–34% improvement**. These are sparse dense-equivalent rates, not dense BF16 throughput. The enabled → disabled → enabled comparison used the same binary, 700 timed GEMMs per capture, random nonuniform inputs and metadata, and stock automatic clocks. All three complete-output hashes matched, and every capture passed 512 independent CPU reference entries. Timings exclude input generation, sparsity preprocessing, allocation and transfers. The probe uses the existing unmodified CUTLASS checkout; build it with `nvcc -O3 -std=c++17 -arch=sm_120a -Icutlass/include -Icutlass/tools/util/include sparse_bf16_gemm.cu -o sparse_bf16_gemm` from a directory containing that checkout. No additional selector bit is required.

Dense and sparse INT8 are already at their full tested rates with the tensor override off: approximately 2,037 and 4,074 operations per SM-cycle. They do not improve with the override. INT4 PTX is much slower in this test, but inspecting the generated SM120a instructions shows compiler-generated unpacking and INT8 tensor operations, so that result does not identify another hardware throttle. Sources and small captures are in [tensor-extra/](tensor-extra/).

These additional controls exclude overclocking. The earlier [clock experiments](performance/README.md) are retained for reference; the card is running at stock clocks. No additional compute units or cache capacity have been enabled.


## Helper reliability update

The optional [transport/](transport/) files replace only our own `pmu_raw_rpc.py` and `pmu_vfe_probe.py` in `/root/tensor-unlock/pmu-unlock`. They are installed on the current VM. The VFE wrapper now resolves the transport relative to its own directory, avoiding an older copy when launched from elsewhere. It retries up to four total attempts only when queue activity is detected **before any command-slot write**. Errors after slot writes or submission are not retried. NVIDIA driver and firmware files remain unchanged, and the original tensor archive is unchanged.


## Hardware-guided memory placement prototype

[access-counters/run.sh](access-counters/run.sh) demonstrates reading GB202 hardware access-counter notifications and prefetching only the reported regions of its own managed allocation. This works with all three unlocks restored to stock; it is a stock capability, not another SKU unlock. The unmodified R580 UVM driver consumes these notifications but skips automatic migration on 4 KiB-page kernels. The prototype uses its built-in test-event interface and ordinary CUDA prefetch calls.

On the current VM, a 1 GiB CPU-resident allocation with a 512 MiB hot region, changing halfway through eight rounds, took **320.8 ms with observation only versus 113.4 ms with event-guided placement (2.83×)**. That measured phase includes GPU work, counter processing, and transfers; it excludes allocation and initial CPU data generation. Each first touch remained about 40 ms, each 512 MiB migration cost about 10.3 ms, and subsequent GPU reads took about 2.05 ms. All checksums matched, and no events were dropped. Explicit application prefetch reaches the same resident-memory bandwidth.

Run `bash /root/tensor-unlock/next-step/access-counters/run.sh` as root on the pinned RTX 5090/R580 VM, with no other GPU applications. It builds against the installed driver headers, temporarily enables UVM access counters and built-in test events, runs both changing-region examples, then restores both module settings. No driver or firmware binaries are changed. This is a small prototype with allocation-range filtering, not a general memory manager; it does not implement eviction or oversubscription policies.
