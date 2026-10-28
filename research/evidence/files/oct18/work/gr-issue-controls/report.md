# GB202 per-context Tensor issue-rate control audit

## Finding

**No documented or verified per-context control was found that changes GB202 dense FP16/BF16-input, FP32-accumulating Tensor/HMMA throughput from the observed half rate to full rate.** This is a bounded result about the inspected public interfaces and open kernel code, not a proof that no private firmware mechanism exists.

There is one concrete math-related class method that prevents a stronger blanket claim: **`THROTTLE_SM`, method `0x07fc`, with the one-bit `MULTIPLY_ADD` field**, is published for both Blackwell B compute and graphics. The public headers do not identify the affected instruction families, state the throttle ratio or reset/default state, describe its relationship to SKU speed-select limits, or say that disabling it changes Tensor FP32-accumulation throughput. It must be retained as an **uncharacterized candidate**, not described as an established unlock and not dismissed as merely SM allocation.

This audit did not perform hardware operations, send class methods, alter context images, write registers, modify driver code, or create firmware payloads. The previously investigated speed-select registers and cached issue-rate getter interfaces are outside the result being repeated here.

## Sources and scope

The checked local copies have official NVIDIA Git remotes:

| Repository | Commit | Coverage |
|---|---|---|
| `open-gpu-kernel-modules`, 580.95.05 | `2b436058a616676ec888ef3814d1db6b2220f2eb` | GR initialization, context allocation/promotion, context controls, public RM controls, published context headers, Nouveau extraction code |
| `open-gpu-kernel-modules`, main snapshot | `ca2d03e6fafd4d4b56b383497d931c25b283bfcf` | Same GR/control areas and newer public compute definitions |
| `open-gpu-doc` | `9fdf5c4062007929d9f4e6cbad9c9771fe61b880` | Full Blackwell B compute/graphics headers and QMD definitions; available older GR/FECS register manuals |

The full documentation checkout matters: the Blackwell B class headers in the kernel-module trees contain only class IDs. The separate official documentation repository contains full method definitions. GB202 explicitly uses `BLACKWELL_B` (`0xCE97`) and `BLACKWELL_COMPUTE_B` (`0xCEC0`) in main's class list (source: `oct18/work/arch-source-audit/open-gpu-main/src/nvidia/generated/g_gpu_class_list.c`; not bundled here).

## Actual class methods and their evidence limits

| Interface | Published definition | Result |
|---|---|---|
| Compute `NVCEC0_THROTTLE_SM` | `0x07fc`; `MULTIPLY_ADD` bit 0, FALSE/TRUE | Actual math-related candidate. No published mapping to HMMA/Tensor, accumulation type, issue interval, speed-select precedence, or half/full selection. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here) |
| Graphics `NVCE97_THROTTLE_SM` | Same method and boolean | Same evidence limit for the graphics class. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/3d/clce97.h`; not bundled here) |
| `NVCEC0_ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT` | `0x12a8`; only an `ALL` boolean | Activation method exists, but no selectable math-rate settings or Tensor mode are described. It is not evidence of a rate setter. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here) |
| `NVCEC0_SET_SCG_COMPUTE_SCHEDULING_PARAMETERS(i)` | `0x0da0 + i*4`; opaque 32-bit `V` | Scheduling-named interface with unpublished subfields; no documented per-opcode issue-rate setting. Its contents cannot responsibly be inferred. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here) |
| `NVCEC0_SET_SM_SCG_CONTROL` | `COMPUTE_IN_GRAPHICS` boolean | Compute/graphics scheduling context control, without precision or issue-interval fields. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here) |
| Local-memory provisioning | `NON_THROTTLED` memory size, `MAX_SM_COUNT`, TPC/GPC quantities | The word “throttled” here belongs to local-memory resource provisioning. The published fields contain resource quantities, not a Tensor instruction-rate selection. Definition (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here) |

The full Blackwell B compute and graphics headers contain no Tensor/HMMA accumulation-specific issue-rate field. Searches of both open-kernel snapshots found no non-header use sites for the exact `THROTTLE_SM`, `ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT`, or `SET_SCG_COMPUTE_SCHEDULING_PARAMETERS` identifiers. This establishes the absence of an exposed implementation trail in those trees, not the absence of users in proprietary user-space or GSP code. The primary public [Blackwell B compute header](https://github.com/NVIDIA/open-gpu-doc/blob/9fdf5c4062007929d9f4e6cbad9c9771fe61b880/classes/compute/clcec0.h#L543) confirms the candidate's definition, but supplies no further behavioral documentation.

## QMD fields: resource availability and launch scheduling

The full Blackwell B QMD header (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0qmd.h`; not bundled here) publishes QMD versions 05_00, 05_01, and 04_01. None has a named HMMA, Tensor, FP16/BF16/FP32 math, instruction issue, or math-throttle field. The nearest V05_00 controls are:

- Scheduling requirements and dependent-QMD actions: lines 54–56 and 105–107.
- TPC-disable-mask validity and mask: lines 57–59 and 291.
- CTA launch queue and free CTA slots: lines 197–198.
- Shared-memory occupancy thresholds/maxima: lines 208–209.
- Warp/register occupancy thresholds/maxima: lines 228–231.
- Register/shared-memory resource amounts: lines 249–255.
- CGA CTA distribution (`LOAD_BALANCING`/`MULTI_CAST`): lines 283–285.

These fields can affect occupancy, eligible processors, launch ordering, and achieved utilization. No public definition here says that they change the intrinsic issue cadence of an already resident Tensor instruction on a participating SM. They do not establish an alternative route around the measured FP32-accumulation rate limit.

## GR context, initialization, and FECS

The explicit context-level RM controls in ctrl0090.h (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/common/sdk/nvidia/inc/ctrl/ctrl0090.h`; not bundled here) cover TPC partitioning, MMU debug mode, and memory-sector promotion. The TPC mode setter and `bEnableAllTpcs` control processor participation; the documented mode enum is NONE/STATIC/DYNAMIC. The open implementation forwards that control to physical RM/GSP in kernel_graphics_context.c (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics_context.c`; not bundled here). Neither interface has a per-precision or per-opcode math-rate parameter.

The main context and patch buffers are allocation/transport mechanisms, not published math-policy structures. Context promotion (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics_object.c`; not bundled here) prepares physical/virtual buffer addresses and sends `GPU_PROMOTE_CTX`. The initialization interface (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gpu.h`; not bundled here) specifies buffer addresses, size, and memory attributes; `PRESERVE_CTX` describes whether to load the golden image. It does not publish an issue-rate field or a writable map of arbitrary internal context state. The open golden-context path (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics.c`; not bundled here) creates a GR object and does not reveal a Tensor-rate configuration sequence.

The published Blackwell `dev_ctxsw_prog.h` covers trace-buffer pointers and graphics-preemption pool offsets/sizes, not Tensor issue cadence. There is no corresponding full GB202 GR/FECS context layout in the inspected publication. The available Blackwell FECS setters (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/nvidia/src/kernel/gpu/gr/arch/blackwell/kgraphics_gb100.c`; not bundled here) control trace enable and trace read/write positions. `CTXSW_SMPC_MODE` explicitly concerns SM **performance counters** (documentation (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gr.h`; not bundled here)); preemption controls describe context-switch boundaries (documentation (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/common/sdk/nvidia/inc/ctrl/ctrl2080/ctrl2080gr.h`; not bundled here)). None supplies the requested math-rate selector.

No open GR initialization policy that programs a Tensor issue cadence was found. The kernel module's own README (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/README.md`; not bundled here) requires matching GSP firmware and user-space components. Its Nouveau extraction description (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/README.md`; not bundled here) is extraction of firmware images and related data, not source or semantics for a hidden GR policy. These opaque components are the material boundary on the negative result.

## Supported conclusion

The public sources support **“no documented/verified per-context FP32 Tensor half-to-full selector found.”** They do not support **“there are no math-throttle class methods”**: `THROTTLE_SM.MULTIPLY_ADD` is real. They also do not support asserting that method is FFMA-only, that it overrides the protected speed-select state, or that its FALSE value unlocks the observed SKU limitation. Answering those narrower behavioral questions would require additional authoritative documentation or controlled measurement; neither is supplied by this source audit.

## Follow-up: historical uses and normal values

The primary Mesa repository was inspected at commit `c823a83e8f373a5c36c2b9ed1d7dc98a4f3360ee` (2026-10-18), using the Nouveau Gallium and NVK source trees. One real raw-address write exists in [nvc0_screen.c](https://gitlab.freedesktop.org/mesa/mesa/-/blob/c823a83e8f373a5c36c2b9ed1d7dc98a4f3360ee/src/gallium/drivers/nouveau/nvc0/nvc0_screen.c#L566): the initialization code emits graphics method `0x07fc` with value `1`, **only** when `NVE4_3D_CLASS <= obj_class < GM107_3D_CLASS`.

That write is **not historical evidence of enabling the modern multiply-add throttle**. The method address has a different published meaning on precisely those older classes:

| Graphics class | Published `0x07fc` meaning | Defined value `1` |
|---|---|---|
| Kepler A097 (`NVE4_3D_CLASS`) | `SET_TEXTURE_INSTRUCTION_OPERAND.ORDERING` | `KEPLER_ORDER` |
| Kepler A197 (`NVF0_3D_CLASS`) | `SET_TEXTURE_INSTRUCTION_OPERAND.ORDERING` | `KEPLER_ORDER` |
| Kepler A297 (`NVEA_3D_CLASS`) | `SET_TEXTURE_INSTRUCTION_OPERAND.ORDERING` | `KEPLER_ORDER` |
| Modern Blackwell B CE97 / CEC0 | `THROTTLE_SM.MULTIPLY_ADD` | `TRUE` |

The older meanings are explicit in NVIDIA's A097 header (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/3d/cla097.h`; not bundled here), A197 header (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/3d/cla197.h`; not bundled here), and A297 header (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/3d/cla297.h`; not bundled here). Mesa's current class-ID header maps the names to those numbers. Thus a bare search for `0x07fc` can produce a convincing but false inference about throttle defaults.

Mesa history reinforces the class boundary:

- [Initial Kepler support, 2012-04-15, `e44089b2`](https://gitlab.freedesktop.org/mesa/mesa/-/commit/e44089b2f79aa2dcaacf348911433d1e21235c0c) introduced the `0x07fc = 1` write for `NVE4_3D_CLASS` and later classes then known. Its message discusses missing shader scheduling data, but does not attribute that issue or a throughput effect to this method.
- [Maxwell support, 2014-05-15, `9c64cb80`](https://gitlab.freedesktop.org/mesa/mesa/-/commit/9c64cb80d29bb779a99f5a32b0974e8f92e8c902) explicitly placed the write under the `< GM107_3D_CLASS` condition. Current Mesa retains that condition.

The local envytools register database labels this older slot `UNK07FC`, type boolean, for `GK104_3D-` (definition (source: `oct18/work/root-analysis/envytools/rnndb/graph/gf100_3d.xml`; not bundled here)). Its [original 2013 scan](https://github.com/envytools/envytools/commit/3fa8e2a2dee0b89cf2062cb514ca7a463f93d6d7) and [2014 architecture-name rename](https://github.com/envytools/envytools/commit/f4d336bb9f75950f4304ed97bbeb1fae9eadf583) supply no math semantics. That unknown alias is superseded by the NVIDIA Kepler class definition above; it cannot transfer Kepler behavior to the later Blackwell method.

The upstream Linux Nouveau GR context sources were also checked at `32c52ec87d6245ee2d12ed5dd509e40062939b50`: `ctxgf100.c`, `ctxgk104.c`, `ctxgm107.c`, `ctxgm200.c`, `ctxgp100.c`, `ctxgp102.c`, `ctxgv100.c`, `ctxtu102.c`, and `ctxga102.c`. No named throttle/ordering assignment or literal `0x07fc` initialization was found. Expanding the compressed address/count/stride initialization entries in the GF100/GK104/GM107 method tables also found no entry covering that address. The [GK104 method pack](https://github.com/torvalds/linux/blob/32c52ec87d6245ee2d12ed5dd509e40062939b50/drivers/gpu/drm/nouveau/nvkm/engine/gr/ctxgk104.c#L584) is explicitly bound to A097 and the GM107 pack to B097; their contents do not provide a modern throttle value. The short [GA102 context description](https://github.com/torvalds/linux/blob/32c52ec87d6245ee2d12ed5dd509e40062939b50/drivers/gpu/drm/nouveau/nvkm/engine/gr/ctxga102.c#L51) exposes no local method pack. That omission is not evidence of a zero/default value.

No non-header write of the modern `THROTTLE_SM` symbol was found in the inspected Mesa Nouveau/NVK source, nor a modern graphics/compute raw `0x07fc` assignment that establishes `0` or `1` as its normal initialization value. The separate tinygrad launch-route audit also reported no non-header `THROTTLE_SM` write in its current NV backend. **The normal proprietary Blackwell driver value therefore remains unknown from these public sources.** Neither an omitted Mesa write nor the header's FALSE/TRUE constants establishes the hardware reset value or the NVIDIA golden-context default.

For the command's status: `0` and `1` are both published legal values of the Blackwell method's boolean field. Using that declared method on its matching allocated class is ordinary class-command programming, not an unsupported MMIO address or a firmware payload. The public definition alone still does not guarantee a performance effect, establish context-state inheritance, or prove a particular submission valid. Nothing in this source audit demonstrates that either value changes the FP32 Tensor SKU limit.

The subsequent read-only [matching libcuda static audit](proprietary-defaults/findings.md) also recovered no verified CEC0 throttle default or adjacent performance-settings emitter. Its eliminated candidates, matching-class evidence, hash, and static-analysis limits are recorded separately; the driver default remains unknown.
