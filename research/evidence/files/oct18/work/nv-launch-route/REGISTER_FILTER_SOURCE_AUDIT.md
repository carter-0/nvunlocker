# Register-filter registration and callback source audit

Scope: the official 580.159.03 tree at `4dbb564094c7a73fe222b9b010d7782638643c65`, and the official main snapshot at `ca2d03e6fafd4d4b56b383497d931c25b283bfcf`. This is local read-only cause analysis. No VM access, firmware changes, filter registration, payload, or permission change was performed.

## Result

The 580 publication supplies the full `regAddRegisterFilter` interface, record layout, list-management code and callback dispatcher. It contains **no concrete registration caller** of that function and no FUSE-specific filter callback/range. The main publication retains the interface but replaces registration/removal/dispatch with stubs. These host trees therefore give useful structural matching anchors, but cannot name the dynamically installed GSP callback observed at the unresolved firmware dispatch.

No public source evidence here identifies a filter covering `0x82381c` or `0x823820`. The existing firmware report also says that the actual GB202 FUSE aperture base is device-info-driven rather than established by the legacy fixed address. A range match must therefore use the resolved runtime register address, device index and instance; a matching constant alone would not establish that this callback handles the selector.

## APIs and record

The published interface is:

```c
NV_STATUS regAddRegisterFilter(
    RegisterAccess *access, NvU32 flags,
    DEVICE_INDEX device, NvU32 instance,
    NvU32 rangeStart, NvU32 rangeEnd,
    GpuWriteRegCallback writeCallback,
    GpuReadRegCallback readCallback,
    void *parameter, REGISTER_FILTER **filterOut);

void regRemoveRegisterFilter(RegisterAccess *access, REGISTER_FILTER *filter);
```

The write callback returns void and receives `(OBJGPU *, void *parameter, NvU32 addr, NvU32 value, NvU32 accessSize, NvU32 flags)`. The read callback returns `NvU32` and omits the value argument. The flags argument is passed **by value**, containing flags accumulated from earlier matching entries. The dispatcher ORs the current entry's flags into its accumulator after invoking that entry's callback. [580 callback types and record](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_access_nvoc.h#L61), [580 registration](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu_access.c#L787).

`REGISTER_FILTER` contains, in order: next pointer; flags; device index; device instance; inclusive range start/end; write callback pointer; read callback pointer; parameter pointer. Under the ordinary LP64 layout implied by those published types, the offsets are:

| Field | Derived LP64 offset |
|---|---:|
| `pNext` | `0x00` |
| `flags` | `0x08` |
| `devIndex` | `0x0c` |
| `devInstance` | `0x10` |
| `rangeStart` | `0x14` |
| `rangeEnd` | `0x18` |
| `pWriteCallback` | `0x20` |
| `pReadCallback` | `0x28` |
| `pParam` | `0x30` |
| total size | `0x38` |

These offsets were checked with an equivalent LP64 ctypes structure. They are a source-derived candidate signature, not proof that a private GSP build has the same ABI or record.

`DEVICE_MAPPING` owns `DEVICE_REGFILTER_INFO`, which contains active and recycle list pointers, a spinlock, reference count, and deferred-removal flag. `RegisterAccess` holds the GPU pointer and register-access bookkeeping. [580 owning structures](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_access_nvoc.h#L121).

## Semantics relevant to the unresolved write

The published flags are READ=1, WRITE=2, INVALID=4, VIRTUAL=0, READ_WRITE=3, and NO_GSP_WARNING=8. READ/WRITE mean the base read/write is skipped and the callback is expected to perform the corresponding operation; **WRITE does not itself mean denial**. A callback with VIRTUAL/zero flags can observe or otherwise act while allowing the base access afterward. NO_GSP_WARNING is defined with a comment about suppressing an add-on-GSP warning, but it has no use site in either inspected implementation; no further behavior can be assigned to it from this source. [580 flag contract](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_access_nvoc.h#L78).

The 580 registrar:

- resolves the device/instance mapping;
- requires at least one callback;
- requires the corresponding callback when READ or WRITE is set;
- creates the list lock as needed;
- allocates or recycles a record;
- warns on some overlapping registrations, then prepends the new record.

Thus multiple overlapping entries can exist, and newest registrations are visited first. The write dispatcher visits each matching non-invalid entry, calls its nonnull write callback, ORs its flags into the accumulated result, and continues. Match requires exact device index, exact instance, and `rangeStart <= addr <= rangeEnd`. An empty list or lockless-ISR early return adds no flag and therefore does not by itself suppress the base write. [580 dispatcher](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu_access.c#L1114), [matcher](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu_access.c#L1205).

The aperture wrapper passes the full register address `aperture.baseAddress + offset` to the filter, while the eventual mapped write uses its mapping-relative offset. This agrees structurally with the existing firmware report's callback argument flow. The device-info type used to discover a FUSE aperture is not interchangeable with `DEVICE_INDEX` in the filter record. [580 aperture writer](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu_access.c#L311).

Removal can mark an entry INVALID while dispatch references are active, then defer unlinking until the reference count reaches zero. Consequently an allocated-looking record need not be an active matching registration. [580 removal](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/src/kernel/gpu/gpu_access.c#L906).

## Concrete callers and firmware/host boundary

A complete exact-symbol search of both published trees found only declarations and definitions for `regAddRegisterFilter`; there are no concrete registration calls to list, and no published range/callback tuple for FUSE. Broader register-filter phrase/type searches found the dispatcher itself and interrupt-path comments, but not an alternative registration API. `RegisterMemory`'s `regmemControlFilter` is an RM object-control filter and is not this register-I/O callback mechanism.

The configured source boundary matters:

| Build feature | 580.159.03 | Main snapshot |
|---|---:|---:|
| `RMCFG_FEATURE_KERNEL_RM` | 1 | 1 |
| `RMCFG_FEATURE_GSP_CLIENT_RM` | 1 | 1 |
| `RMCFG_FEATURE_PLATFORM_MODS` | 0 | 0 |
| `RMCFG_MODULE_FUSE` | 0 | 0 |

[580 configuration](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/rmconfig.h#L275), [580 disabled FUSE module](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/rmconfig.h#L717), [main configuration](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/generated/rmconfig.h#L281), [main disabled FUSE module](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/generated/rmconfig.h#L737).

The full 580 filter implementation is not enclosed in a special RMCFG branch in the inspected file; DEBUG branches add lockless-ISR assertions. `GPU_REGISTER_ACCESS_DUMP` is separately defaulted to zero. Main's registration function unconditionally asserts and returns NOT_SUPPORTED, removal asserts, write dispatch is empty, and read dispatch returns zero. Those main stubs are not proof that the independently observed GSP callback path is absent or inert. [Main stubs](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/ca2d03e6fafd4d4b56b383497d931c25b283bfcf/src/nvidia/src/kernel/gpu/gpu_access.c#L1541), [disabled optional access dump](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/4dbb564094c7a73fe222b9b010d7782638643c65/src/nvidia/generated/g_gpu_access_nvoc.h#L280).

## Matching guidance, bounded to the source evidence

The strongest registration anchors are the full 580 registrar's record-field stores and prepend sequence, its callback-presence checks, and the exact callback ABI. A compatible dynamic entry covering the resolved FUSE address, with matching device/instance, active flags and a concrete write callback, would be meaningful evidence. The WRITE=2 result then means that callback owns the access; interpreting it still requires its body or a positive runtime receipt.

There is no source-supported concrete FUSE callback name, registered range, registration site or priority ranking in these publications. The missing FUSE module and absent callers prevent that next step. The unresolved callback at the GSP dispatch in `work/gb202-policy-trace/REPORT.md` must therefore remain a dynamic/private boundary until the actual registration or record is identified. This report does not infer one from the host API, the absolute legacy addresses, a warning's absence, or a main-tree stub.
