# Extended L2 retention on the tested RTX 5090

The card has 96 MiB of physical L2. CUDA advertises a maximum persisting-cache allowance of 60 MiB and rejects requests for 72 or 96 MiB. The hardware eviction-priority quota can nevertheless be raised beyond the API limit through the existing PMU primitive, or through CPU MMIO after opening LTC host-write access.

| Reused working set | 60 MiB quota, hit ratio 1.0 | Extended quota, hit ratio 1.0 | Speedup |
|---|---:|---:|---:|
| 16 MiB control | 0.330 ms | 0.330 ms, 14 ways | Unchanged |
| 64 MiB | 0.440 ms | 0.328 ms, 12 ways | 1.34× |
| 80 MiB | 0.614 ms | 0.330 ms, 14 ways | 1.86× |
| 88 MiB | 0.645 ms | 0.373 ms, 15 ways | 1.73× |

These are synthetic dependent-load workloads, interrupted by a 256 MiB streaming workload. Each timing excludes the streaming pass. The same allocation, access policy and code run before, during and after the quota change. Restoring the quota restores the slower behavior. Each case checks 38,080 results against CPU references. The 80 MiB case with 14 ways also returns to the small control's approximately 423 cycles per load.

This increases priority retention within the existing cache. It does not add physical cache, improve tensor arithmetic throughput, or establish a general application speedup. Applications must actually use CUDA persisting access-policy windows to obtain the demonstrated benefit. Higher retention competes with other cache traffic.

## PyTorch FlashAttention comparison

The unmodified PyTorch 2.11.0+cu128 FlashAttention backend also benefits. This test decodes one query token with 32 query heads, 8 KV heads and head dimension 128, using BF16 inputs. The KV allocation is contiguous and receives a persisting access-policy window. A 256 MiB streaming read precedes each attention call.

Ordinary CUDA hit-ratio tuning recovers much of the initial gain. After checking ratios 0.25, 0.375, 0.5, 0.625, 0.9, 1.0 and `60 / KV_MiB`, plus streaming versus normal misses at the fitting ratio, the best tested normal setting was 0.5 (0.625 tied at 80 MiB):

| KV cache | Best tested 60 MiB configuration | Extended 14-way quota | Attention-stage speedup |
|---|---:|---:|---:|
| 80 MiB / 20,480 tokens | 38.912 µs | 34.816 µs | 1.12× |
| 88 MiB / 22,528 tokens | 45.056 µs | 36.864 µs | 1.22× |

Including the streaming pass, the improvements shrink to under 1% at 80 MiB and about 3% at 88 MiB. The smaller combined difference is close to timing variation. These are isolated attention-stage comparisons, not full-model inference measurements. The earlier roughly 1.8–1.9× attention-stage result compared against an oversubscribed 1.0 hit ratio; it should not be presented as the incremental gain over normal software tuning.

All 4,096 output elements were bit-identical across states and repeated calls. Two complete query heads were also checked against CPU float64 softmax attention, within 0.0002 absolute error of the BF16 output. Restored reference timings returned to the slower range. The capture records include both attention-only and combined times. Sources and captures are in [attention/](attention/); [PyTorch documents the selected SDPA backend](https://docs.pytorch.org/docs/stable/generated/torch.nn.functional.scaled_dot_product_attention).

## Use on this VM

This package is pinned to the tested GPU UUID, BDF, R580 setup and active tensor/workstation/line overrides. With GPU applications stopped:

```sh
bash /root/tensor-unlock/next-step/l2/access.sh enable
```

The command opens CPU writes to the LTC register block through the PMU, then reloads the stock driver to remove the helper. All 16 LTC permissions remain open after that reload. Repeating the command is a no-op. It does not set an application's retention quota.

In the application, request the standard 60 MiB CUDA persisting-cache limit and configure a persisting access-policy window. Then use the Python context manager around the workload:

```python
from retention import Retention

# CUDA context, 60 MiB limit and access-policy window already configured.
with Retention(14) as quota:
    run_workload()
    assert quota.active()
```

The context manager restores the previous quota on exit. A later CUDA limit request or driver action can overwrite the setting; it is a global hardware control, so use one experimental workload at a time. Exit the context manager before destroying the CUDA context. No PMU helper is active during this CPU-controlled workload.

After the application exits:

```sh
bash /root/tensor-unlock/next-step/l2/access.sh restore
```

This closes LTC host-write access and reloads the stock driver. `access.sh status` reports the permission, helper state and current retention field. The optional L2 control is separate from `all.sh`.

## Reproduce

```sh
cd /root/tensor-unlock/next-step/l2
/usr/local/cuda/bin/nvcc -O3 -std=c++17 -arch=sm_120a probe.cu -o probe
bash access.sh enable
python3 probe.py --ways 14
# Optional larger working sets:
python3 probe.py --ways 15 --extended
bash access.sh restore
```

The tested field values are 12, 14 and 15, corresponding nominally to 72, 84 and 90 MiB at 6 MiB per way. **16 failed:** it stalled the GPU/GSP and produced incorrect results. It is excluded from the controller. Recovery succeeded by restoring the quota through CPU MMIO and reloading the driver. These are short experimental comparisons, not long-duration or multi-process validation.

The native CUDA limit changes established `0x17e2ac[20:16]` as the retention field on this GPU. NVIDIA's GA10b header names this field `MAX_EVICT_LAST`, and the installed GSP also contains matching getters/setters. The CPU access change is only bit 4 of `0x17e390`: `0xffffffcf` ↔ `0xffffffdf`, verified across all 16 LTCs. The retention setter preserves every other bit of the observed 60 MiB configuration. No clock, voltage, firmware image or NVIDIA driver binary is changed.

## Related control that already works stock

The same investigation mapped 64/128-byte fetch promotion at `0x17e298`. It accelerated dependent record traversal, but ordinary PTX prefetch hints and NVIDIA's own per-context API matched the gains with all our unlocks disabled. This is not another SKU restriction. A [controlled per-context prototype and comparison](promotion/README.md) are retained as a usability result; they do not require LTC host access or a PMU helper.

## Cacheable host-memory prototype

The [host-cache example](host-cache/run.sh) enables cacheable mappings of its own pinned CPU memory through UVM. This also works with all three hardware overrides disabled. Single-warp dependent reads over 4–128 KiB took about 0.30 ms instead of 1.2–1.3 ms; larger working sets lose the benefit. These are synthetic load timings, not application throughput.

The live discovery table identifies a separate SysLTC at `0xb00000`, with two slices. Both slice size registers read `0x00020080`, consistent with two 128 KiB slices: 256 KiB total. NVIDIA's [profiling guide](https://docs.nvidia.com/nsight-compute/ProfilingGuide/index.html) distinguishes system/peer-memory SysL2 from video-memory L2. Changing the framebuffer L2's system-memory quota did not expand this cache. Two native GB202 SysLTC policy changes, separately clearing bits 25 and 22 of `0xb0027c`, also produced no gain; both were restored.

The prototype now alternates CPU and GPU ownership, including GPU writes that the CPU checks. Its working sequence synchronizes CUDA, resets persisting cache tags, synchronizes again, and requests full system-cache writeback/invalidation before CPU access; CPU writes are followed by system-cache invalidation before GPU access. Removing the cache-tag reset failed a subsequent handoff. The calls affect the system cache globally, so this example is for a controlled, sequential, single-device process.

Run on the existing VM:

```sh
bash /root/tensor-unlock/next-step/l2/host-cache/run.sh
```

The mapping interposer is pinned to NVIDIA 580.95.05: newer headers change the cache-flush flag layout. It alters only allocations explicitly armed by this example. It performs no PMU or MMIO writes, and does not require opening LTC access. Treat it as a research example rather than a general-purpose allocator.
