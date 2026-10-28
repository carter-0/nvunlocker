# Compute policy and profile controls: bounded source audit

## Result

The examined `NV2080` compute-policy setter is a saved GPU timeslice preference for channels/TSGs on a runlist. The compute-profile getter enumerates MIG execution-partition resources. Neither API exposes a math precision, opcode, accumulation type, instruction issue interval, or Tensor issue-rate field.

GB202 is included in the timeslice-support HAL. That establishes chip-family applicability of this scheduling preference, not a math-rate control. MIG profile availability additionally requires runtime support from GSP and enabled MIG state; the presence of GB202 in a compiled support list does not establish that a particular RTX 5090 configuration exposes MIG.

`ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT` remains behaviorally uncharacterized by these sources. Its published method and boolean are real, but no primary implementation/call-site cross-reference in the two inspected driver trees establishes that it is specifically a performance-counter activation method. This audit therefore does not assign it that meaning, and supplies no reason to perform an activation trial.

## Sources and scope

Read-only inspection of the official NVIDIA repositories already present in the workspace:

| Snapshot | Commit |
|---|---|
| open-gpu-kernel-modules 580.159.03 | `4dbb564094c7a73fe222b9b010d7782638643c65` |
| open-gpu-kernel-modules main snapshot | `ca2d03e6fafd4d4b56b383497d931c25b283bfcf` |
| open-gpu-doc full CEC0 class header | `9fdf5c4062007929d9f4e6cbad9c9771fe61b880` |

No VM, driver controls, GPU methods, or state changes were performed. This is an audit of the named public interfaces, not a claim about every proprietary policy or all NVIDIA controls.

## SET/GET_COMPUTE_POLICY_CONFIG

The public configuration is a `NvU32 type` plus a union whose only member is the timeslice enum. The only supported type is `NV2080_CTRL_GPU_COMPUTE_POLICY_TIMESLICE = 0`; `POLICY_MAX = 1`. Permitted values are DEFAULT=0, SHORT=1, MEDIUM=2 and LONG=3; the enum's MAX=4 is rejected as a value. GET carries a `numConfigs` result and up to 32 configurations. There is no precision or math-operation selector. [580 header](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gpu.h#L3706), [main header](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gpu.h#L3687).

The setter dispatch ID is `0x20800194`, confirmed by the generated dispatch table; the getter is `0x20800195`. In these snapshots the setter's complete named command macro is not present next to the public parameter typedef, so the dispatch table is the explicit primary evidence for its numeric ID. [580 dispatch](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_subdevice_nvoc.c#L1165).

The implementation:

1. Accepts only TIMESLICE and checks `gpuIsComputePolicyTimesliceSupported`.
2. Rejects values at or above MAX.
3. Resolves the GPU UUID.
4. Stores the enum through `gpudbSetGpuComputePolicyConfig`.

It contains no GR class-method submission, precision handling, math opcode, clock setting, or issue-rate programming. GET returns the saved policy. The complete setter and getter bodies are identical between the matching 580 and main snapshots after whitespace normalization. [580 handlers](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/subdevice/subdevice_ctrl_gpu_kernel.c#L2716), [main handlers](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/src/kernel/gpu/subdevice/subdevice_ctrl_gpu_kernel.c#L2747).

The database initializes the preference to DEFAULT and saves/returns the timeslice under a UUID-indexed, locked GPU database node. Its data structure explicitly describes channel/TSG runlist timeslice configuration. The examined open code does not supply durations in microseconds for these symbolic choices or directly apply them to hardware in this setter. [580 database](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu_mgr/gpu_db.c#L133), [timeslice data structure](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_db_nvoc.h#L59).

Both chip HAL tables explicitly include GB202 in `bComputePolicyTimesliceSupported = NV_TRUE`. This is a GPU-wide stored scheduling preference, not the private compute-context `THROTTLE_SM` bit tested separately. [580 support table](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_nvoc.c#L688), [main support table](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/generated/g_gpu_nvoc.c#L789).

## GET_COMPUTE_PROFILES

`NV2080_CTRL_CMD_GPU_GET_COMPUTE_PROFILES = 0x208001a2` is a query. It takes `partitionFlag`, returns `profileCount`, and fills execution-partition profiles with:

- `computeSize` (`NvU8`), a compute-partition size selector;
- `gfxGpcCount`, `gpcCount`, `veidCount`, `smCount` (`NvU32` resource quantities).

The main snapshot adds a `NvU16 flags` field whose published bit is MULTIDIE, indicating that a profile spans dielets. It adds no math-precision field. [580 profile schema](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gpu.h#L4111), [main profile schema](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gpu.h#L4086).

Both implementations require enabled MIG and populated static compute-profile information. They select a GPU-instance profile, filter compute profiles by SM and physical-slot capacity, omit duplicates, check whether a profile fits, and return resource counts. Main changes precedence so an explicit nonzero `partitionFlag` takes priority over the device's instance reference, and copies the added flags field. None of these operations selects instruction precision or changes the intrinsic issue cadence of an existing SM. [580 getter](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/mig_mgr/kernel_mig_manager.c#L8133), [main getter](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/src/kernel/gpu/mig_mgr/kernel_mig_manager.c#L8453).

The compiled MIG support property includes GB202 in both snapshots, but initialization validates it against `GspStaticConfigInfo.bIsMigSupported`. `kmigmgrIsMIGEnabled` then requires both supported and enabled state. Therefore availability on the specific device cannot be inferred solely from the family-level table. This distinction does not affect the semantic result: available profiles still describe partition resources. [580 family property](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_nvoc.c#L232), [580 runtime validation](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu.c#L2130), [GSP support getter](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu.c#L7231), [enabled-state predicate](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/mig_mgr/kernel_mig_manager.c#L1315).

## ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT

The full CEC0 class header publishes method `0x12a8` and one ALL boolean. It does not specify the activated settings or a Tensor/precision/issue-rate mode. [Official full CEC0 definition](https://github.com/NVIDIA/open-gpu-doc/blob/9fdf5c4062007929d9f4e6cbad9c9771fe61b880/classes/compute/clcec0.h#L576).

Exact-name and activation/perf-setting cross-reference searches in the inspected 580 and main driver implementation sources found class definitions but no matching implementation or call site that identifies the behavior. Unrelated performance-counter interfaces and the word "perf" do not establish equivalence. The defensible classification is **published activation method with unspecified behavior in these sources**, neither a verified math-rate setter nor a proven counter-only method.
