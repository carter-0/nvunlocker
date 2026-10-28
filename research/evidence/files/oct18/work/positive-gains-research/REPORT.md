# Positive uses for the Ampere/Ada privileged-write primitive

**Static research note — 18 October 2026**

## Executive result

The primitive is much more useful than “one arbitrary register write” makes it sound, but the promising targets divide into very different classes.

The strongest **new performance moonshot** is the media block on AD102. NVIDIA ships RTX 4090 with two NVENC and one NVDEC, while RTX 6000 Ada and L40 use the same AD102 die with three NVENC and three NVDEC. NVIDIA’s AD102 driver model explicitly has identifiers for `NVENC0..2`, `NVDEC0..3`, and `NVJPG0..3`. If the missing instances on a particular 4090 are healthy and only omitted from the GSP engine mask or boot-time disablement, the ceiling is roughly **+50% aggregate encode throughput** and **up to 3× aggregate decode throughput**. This is an inference from the common die and software model, not evidence that every 4090 physically contains working disabled engines.

The highest-value **usability moonshot** is SR-IOV/vGPU. NVIDIA’s own open kernel source marks GA102 and AD102 as SR-IOV-capable at the architecture level; AD102 is also marked capable of GSP vGPU offload. RTX A6000 and RTX 6000 Ada are supported vGPU products, and the 4090 GSP image contains live controls named `RMSetSriovMode`, `RMSetVgpuGspPluginOffloadMode`, `GridSupportQuadro`, and `RmEmulationQuadro`. This is unusually good static evidence that the consumer/pro distinction passes through boot-time policy. It is still a multi-gate system: PCIe capabilities, product branding, GSP plugin support, profiles, host software, and a valid NVIDIA vGPU licence all have to agree.

The highest-probability economically interesting use is **salvage**, rather than adding healthy units. NVIDIA’s floorsweeping machinery is designed to remove defective GPC/TPC/SM, L2/FB, and memory resources. The primitive can potentially force a more conservative topology or memory map early enough to boot an otherwise unstable card. That could convert some “artifacting / crashes under load / bad memory channel” cards into stable lower-spec cards. This direction matches the hardware’s normal design and therefore has much better priors than re-enabling fused-off units.

The headline full-die idea remains the largest pure-compute moonshot and one of the least likely. RTX 4090 could theoretically move from 128 toward the AD102 maximum of 144 SMs (or the commercial RTX 6000 Ada/L40 configuration of 142), from 176 toward 192 ROPs, and from 72 to 96 MiB L2. The corresponding ceilings are **+12.5% SM/RT/Tensor count**, **+9.1% ROP count**, and **+33.3% L2 capacity**. Topology is latched very early, the ordinary fuse-control window is primarily remove-only, and advertising extra units without completing their power, reset, ring, and context initialization causes the driver to fail. On RTX 3090 the ceiling is only 82 to 84 SMs, or **+2.4%**, because it already has the full 112 ROPs and 6 MiB L2.

## Ranked opportunity map

The confidence column is a research prior, not a measured probability. “Easy” means a short first experiment, not a guaranteed working product.

| Rank | Target | Current consumer state | Best plausible result | Value if it works | Required control level | Research prior / difficulty |
|---:|---|---|---|---|---|---|
| 1 | Hidden AD102 media engines | RTX 4090: 2 NVENC, 1 NVDEC | 3 NVENC, 3 NVDEC; perhaps additional NVJPG engines | **+50% encode; up to 3× decode** on parallel media workloads | GSP engine/device mask plus early engine power/reset/ucode init | **Medium-low / hard** |
| 2 | SR-IOV and vGPU | Architecture-capable but consumer product path disabled | Multiple hardware-backed VFs/vGPUs; pro virtual-workstation/server use | Transformative usability; RTX 6000 Ada profiles reach 32 small vGPUs | Several live GSP keys, branding/static config, PCI capability and proprietary host plugin | **Low-medium / very hard** |
| 3 | Salvage down-binning | Faulty cards crash, artifact, or fail initialization | Retire a bad TPC/GPC/FB partition/channel and run with reduced resources | Could recover otherwise near-worthless cards | Early floorsweep/topology override | **Medium / hard diagnosis, plausible mechanism** |
| 4 | 48 GiB after physical memory rework | 24 GiB fitted | 48 GiB recognized and initialized without a custom signed VBIOS | Very high model/workload usability | Physical rework plus pre-init memory geometry/timing override | **Medium after good hardware mod / very hard overall** |
| 5 | Extra logical copy engines | Consumer GSP exposes a smaller/default LCE set | Expose all usable logical CEs; better overlap and multi-GPU transfers | Potentially material concurrency gain; probably 0% for one copy stream | Live `RmCeExposeAllLce` boot key; perhaps engine mask | **Medium-high to test / workload-dependent payoff** |
| 6 | SRAM ECC controls | Consumer cards do not expose pro-style ECC controls | Enable L1/SM/shared-memory ECC or at least error reporting | Reliability and fault-detection value; possible capacity/perf cost | Live ECC GSP keys plus fuse-check override | **Medium-low / moderate-hard** |
| 7 | P2P, large BAR1, GPUDirect RDMA | GeForce policy blocks or limits useful paths | Direct GPU/device memory transfers and large BAR mappings | Large multi-GPU/network/storage gains | Existing open-driver patches and boot keys | **High / already achievable without this exploit** |
| 8 | Professional branding/features | GeForce branding | Quadro/GRID branches, displayless mode, pro app feature flags | Useful as a dependency; limited alone | Live branding keys and GSP static config | **High to flip flags / low chance of complete conversion** |
| 9 | Full AD102 topology | 128 SM, 176 ROP, 72 MiB L2 | Up to 144 SM, 192 ROP, 96 MiB L2 | At most +12.5% raw core count; workload-dependent cache gain | Pre-DevInit topology and probably GSP/WPR data or code patch | **Very low / extreme** |
| 10 | Second GA102 decoder | RTX 3090 has one NVDEC; pro GA102 has two | Two active NVDEC instances | Up to 2× parallel decode | GSP/device mask and early engine init | **Low-medium / hard** |
| 11 | Power/clock policy | Normal GeForce OC/power behaviour | Remove remaining VBIOS/driver policy limits or lock deterministic clocks | Usually low single-digit performance; useful determinism | Live performance keys or GSP policy patch | **Medium / moderate, limited ceiling** |
| 12 | GDDR6X VRAM ECC | No exposed DRAM ECC | Working VRAM ECC | Reliability, with capacity/bandwidth cost | Pre-DevInit memory-controller mode plus suitable DRAM support | **Very low / extreme** |

## What the primitive actually buys

There are two different meanings of “registry” here:

1. **RM registry keys** are named boot-time configuration values such as `RmCeExposeAllLce`. On Linux the open module accepts arbitrary `NVreg_RegistryDwords` and per-device key/value pairs, packages them, and sends them to GSP-RM before GPU initialization. These do not need the memory-corruption primitive.
2. **GPU registers** are BAR0/MMIO addresses such as the feature-override privilege mask. The Booter corruption gives Heavy-Secure execution after signature verification. The current payload turns that into a privileged BAR0 write, which can open a privilege-level mask; ordinary host code can then write the newly exposed protected register family.

The useful control ladder is therefore:

| Level | Mechanism | Appropriate targets |
|---|---|---|
| A | Inject an ordinary RM/GSP registry key before initialization | LCE exposure, branding, SR-IOV mode, ECC policy, BAR1, clock policy |
| B | Use the HS payload for a protected MMIO write or to open a PLM | Tensor selectors, feature overrides, WPR/FBPA access controls |
| C | Change a value before GSP/DevInit caches topology and engine state | Media-engine mask, floorsweep masks, FB geometry, ECC controller setup |
| D | Modify GSP code/data in WPR after verification or redirect an existing DMA helper | Checks that recalculate/overwrite the desired state and multi-stage engine bring-up |

This order matters. A static string is not itself proof that a key works on retail silicon, but a live code cross-reference makes it an excellent cheap probe. The privileged primitive is most valuable when a live setting is rejected because of a fuse/product check, when the destination MMIO is protected, or when GSP recomputes the result after the ordinary key has been consumed.

The current exploit productizes one privileged write per Booter invocation. The underlying corruption gives code execution in the Heavy-Secure Booter context, so it is conceptually broader. Turning it into reliable arbitrary writes to external VRAM or WPR would require adapting its DMA helpers and address validation, then coordinating with GSP startup. That is the bridge from Levels B/C to D.

All of these changes should be treated as volatile boot state. A full power cycle returns the GPU to its fused and firmware-derived configuration unless a host-side loader reapplies the changes. Some always-on register state can survive a function-level reset, which makes reset-based tests misleading, but it does not make the modification permanent.

## 1. Hidden video engines: the best new performance target

NVIDIA publishes a clean same-die comparison:

| AD102 product | SMs | ROPs | L2 | NVENC | NVDEC | NVJPG |
|---|---:|---:|---:|---:|---:|---:|
| GeForce RTX 4090 | 128 | 176 | 72 MiB | 2 | 1 | not advertised as a multi-engine feature |
| RTX 6000 Ada | 142 | 192 | 96 MiB | 3 | 3 | professional whitepaper does not list it in the same table |
| L40 | 142 | 192 | 96 MiB | 3 | 3 | 4 JPEG decoders |
| Full AD102 design | 144 | 192 | 96 MiB | physical media count not stated in the block diagram | | |

The open AD102 fault-engine mapping contains names for three NVENC instances, four NVDEC instances, and four NVJPG instances. Separately, the host driver obtains an `engineCaps` mask and a device-information table from GSP, then uses those masks to decide whether each NVENC/NVDEC/OFA/NVJPG instance exists. This gives a concrete control point: hidden engines do not have to be invented in the host driver; GSP has to enumerate them and initialize the matching hardware.

Likely gates, in order:

1. Fuse-shadow or SKU-derived presence bits used during GSP static configuration.
2. GSP `engineCaps` and its device-information table.
3. Top-level clock/power/reset enable for each instance.
4. Instance-specific firmware/ucode selection and boot.
5. Runlist, MMU fault ID, interrupt, and reset-domain registration.
6. SDK scheduling across the newly exposed engines.

Merely OR-ing an engine bit into the host-side mask is unlikely to work. It would make the driver submit to an engine that might still be clock-gated, held in reset, missing from the runlist, or excluded from the GSP device table. A clean experiment should capture all three layers on a stock 4090 and a pro AD102 control card: the GSP static engine mask, the full device-info table, and the per-engine top-level/reset state. The first actual modification should be early enough that GSP performs the normal bring-up itself.

`RmEnableNvjpg` exists in the AD102 GSP image and the driver knows four NVJPG instances. That is an additional lead, although the value is narrower than NVENC/NVDEC and the string alone is weaker evidence until its executable cross-reference and semantics are confirmed.

The second Ghidra pass found a code reference to `RmEnableNvjpg`, but it landed in a region for which Ghidra had not recovered a containing function. That upgrades it above a bare string while still falling short of a decompiled live setting. The same pass found no usable references for `RmVirtualTpcEnumerationType`, `RMOverrideSmSpeedSelect[1]`, or `RMGpcTileMap`; those topology names may be shared-build residue, reached through an indirect table Ghidra did not resolve, or restricted to another path. They are not presently evidence of a simple topology key.

Ampere offers a smaller analogue. RTX 3090 and RTX A6000 use GA102; NVIDIA reports one NVDEC core on RTX 3090, while the professional GA102 configuration exposes two decoders. There is no comparable hidden encode gain: RTX 3090 and RTX A6000 each have one NVENC.

## 2. SR-IOV/vGPU: the largest usability unlock

The open NVIDIA source contains unusually explicit evidence:

- `bSriovCapable` is true for both GA102 and AD102, among other architectures.
- SR-IOV system-memory dirty-page tracking is enabled in the HAL for GA102 and AD102.
- `PDB_PROP_GPU_VGPU_OFFLOAD_CAPABLE` is true for AD102 and other Ada chips, but not GA102.
- `RMSetSriovMode` is consumed by the open host RM and changes `bSriovEnabled`.
- The retail AD102 GSP binary has executable references to `RMSetSriovMode`, `RMSetVgpuGspPluginOffloadMode`, `RmEmulationQuadro`, and `GridSupportQuadro`.
- GSP static information carries product-branding booleans including Quadro, VGX, Tesla, GeForce, and CMP.

This means the architecture is not missing the abstract virtualization machinery. The remaining blockers are a chain of product and platform decisions. A successful research path likely needs to:

1. make the physical function expose an SR-IOV capability and a nonzero VF count;
2. place host RM and GSP into the same SR-IOV mode;
3. make the card pass supported-product/branding checks;
4. load the correct GSP vGPU plugin and construct valid profiles for 24 GiB;
5. initialize VF BARs, interrupts, address spaces, engines, and reset semantics; and
6. use the normal NVIDIA vGPU licensing path.

Flipping `RMSetSriovMode=1` alone may only reach a partially initialized branch. It is nevertheless the right first probe because it reveals how far stock firmware goes before a later product or hardware check fails. RTX 6000 Ada’s published profiles go as high as 32 one-GiB vGPUs, although a 24-GiB 4090 would naturally have a lower profile ceiling.

MIG is not a sensible Ada/Ampere target. The same generated HAL that marks GA102/AD102 SR-IOV-capable excludes them from `PDB_PROP_GPU_MIG_SUPPORTED`; supported AD102 professional products use vGPU rather than MIG. The physical partitioning and fault-containment assumptions differ, so spoofing a MIG flag would at best enter unsupported code paths.

## 3. Salvage and deliberate down-binning

Re-enabling a fused resource fights the hardware’s yield-management design. Disabling one more resource follows it. A practical tool could probe a failing card, identify the smallest unstable unit, add that unit to the software floorsweep mask before GR or FB initialization, then let GSP build a self-consistent reduced topology.

Possible salvage modes include:

- retire one bad TPC or its two SMs after localized CUDA/graphics faults;
- retire a GPC if faults cannot be isolated more narrowly;
- disable a failing L2 slice/FB partition and reduce the visible memory map accordingly;
- exclude a bad memory channel or cap the framebuffer below a bad address range;
- force page retirement/row-remap state early enough to survive normal allocation; and
- disable a defective video/copy engine while preserving compute and display.

The GSP image includes `OverrideFbSize`, dynamic TPC/floorsweep controls, virtual TPC enumeration controls, ECC/error logging, and memory-repair machinery. More significantly, the fuse `CTRL_OPT` surface is structurally suited to adding disablements. The hard parts are diagnosis and consistency: the memory controller, L2, compression tags, BAR1, MMU, and reported framebuffer size must describe the same reduced geometry.

This could have higher practical yield than the flashy unlocks. A card sold as “boots but crashes under load” may have one marginal unit, but some failures will instead be board power, solder, or widespread VRAM damage and cannot be solved in firmware.

## 4. Memory capacity after physical rework

There is no hidden 24 GiB of memory on a stock 4090 or 3090. The positive opportunity appears after fitting higher-density packages or populating the reverse side of a compatible board. Working 48-GiB RTX 4090 conversions are publicly demonstrated and sold: they transplant AD102 and the donor memory onto a custom 24-package clamshell PCB, add twelve matching 2-GiB GDDR6X packages, and use special firmware. Public evidence for 48-GiB RTX 3090 construction is much thinner; the linked 3090 repository is an acceptance-test suite for such cards, rather than documentation of a successful build. The secure primitive could potentially remove dependence on a suitable signed/custom VBIOS by changing FB geometry and timing after verification but before memory initialization.

The relevant static clues are:

- the AD102 GSP image consumes `OverrideFbSize`;
- GSP owns memory-region and framebuffer static configuration;
- the existing research has already shown privileged access to FBPA/WPR controls; and
- the exploit runs after firmware authentication, allowing boot-time policy to be altered without forging a signature.

This would still require correct DRAM type, density, ranks, straps, timings, training, and PCB routing. A false framebuffer size alone creates aliased or inaccessible memory. The same machinery could be used in the opposite direction to salvage a card with one bad channel.

## 5. Copy engines, BAR1, P2P, and GPUDirect

`RmCeExposeAllLce` is a live key in the 4090 GSP image. It is the cleanest first experiment in the entire list. Exposing more logical copy engines can improve concurrent host/device, peer, compression/decompression, and asynchronous-copy scheduling. It does not imply more physical DMA datapaths: several logical CEs may share a physical engine or memory bottleneck, so one large transfer may show no gain.

The same image carries live BAR1 controls such as `RMForceStaticBar1` and `RMBar1ApertureSizeMB`, plus P2P policy strings. There are already open-driver patches that enable GeForce P2P/GPUDirect RDMA on RTX 3090/4090-class cards. Consequently this is a strong practical result and useful baseline, but weak evidence for needing the HS exploit. It demonstrates how much product segmentation lives in host/GSP policy.

A useful combination would be large BAR1 + P2P + all LCEs, benchmarked with bidirectional and overlapped transfers. The success criterion is aggregate concurrency rather than a higher PCIe line rate.

## 6. ECC and reliability features

The same-die professional products provide a useful clue but not a direct equivalence: RTX A6000 and RTX 6000 Ada use 48-GiB GDDR6 with ECC, while RTX 3090/4090 use 24-GiB GDDR6X. DRAM ECC therefore depends on a different memory population and potentially different controller mode.

The more credible target is on-chip SRAM ECC. The 4090 GSP binary has executable references to:

- `RMEnableL1ECC`
- `RMEnableSMECC`
- `RMEnableSHMECC`
- `RMNoECCFuseCheck`

Those controls separate L1, SM, and shared-memory ECC policy from framebuffer ECC. A sensible probe would check whether each key changes GSP’s reported ECC capabilities, scrub sequence, interrupt enables, and injected-error behaviour. A reporting change without syndrome counters or correctable-error handling is not an unlock.

DRAM ECC is much less promising. Previous experiments found the visible framebuffer ECC readout to be fuse/POR-latched and runtime feature-override writes did not change effective memory behaviour. It may require a pre-DevInit controller mode before training; GDDR6X may still lack the expected mode. Enabling a label or interrupt without the underlying data/check-bit layout would provide false confidence.

## 7. Branding and professional software branches

The GSP static configuration explicitly carries `bIsQuadroGeneric`, `bIsQuadroAd`, `bIsVgx`, `bIsTesla`, `bGeforceSmb`, and related product booleans. The retail binary consumes `RmEmulationQuadro` and `GridSupportQuadro`. These are good candidates for unlocking software branches such as displayless operation, professional application paths, or prerequisites for vGPU.

Branding is a dependency rather than a complete transformation. It cannot create a Quadro Sync connector, extra DRAM chips, working ECC, or engines omitted from initialization. Host drivers and applications may also consult PCI device IDs, signed profile databases, or licence state separately.

## 8. Full-die SM/ROP/L2 topology

For AD102, the mathematical ceiling is tempting:

- 128 to 142 SMs matches RTX 6000 Ada/L40: **+10.9%**.
- 128 to the full design’s 144 SMs: **+12.5%**.
- 176 to 192 ROPs: **+9.1%**.
- 72 to 96 MiB L2: **+33.3% capacity**, with much smaller or larger application gains depending on working set and bandwidth pressure.

For GA102, RTX 3090 already has 82 of 84 SMs and the full 112 ROPs/6 MiB L2. Its remaining raw-compute ceiling is only **+2.4%**.

Why a late mask write is insufficient:

1. OTP fuses are sampled into shadows and combined with software disable masks.
2. GSP/DevInit derives the active GPC/TPC/FB topology early.
3. That topology determines reset, clock, priv-ring, MMU, interrupt, runlist, cache, and context-image construction.
4. Host RM later consumes the GSP’s cached topology.
5. Advertising an extra unit only at step 4 creates a mismatch and initialization failure.

Consumer GA102/AD102 reportedly have software-override enable set, which makes early experimentation less hopeless than GA100, but the ordinary `CTRL_OPT` model is still usually subtractive: it can add disable bits rather than erase physical fuse disablement. A real attempt would need to intercept the earliest topology derivation or modify GSP’s cached fuse/product data before engine construction. It may then discover why the die was binned: one or more recovered units can be electrically defective or fail only at voltage/temperature corners.

This target should be attempted only after the engine-mask and salvage work has produced a reliable pre-init hook. That tooling is reusable; jumping directly to host-visible SM-count spoofing teaches very little.

## 9. Performance and clock policy

The GSP image contains live-looking controls for overclocking all P-states, voltage/frequency overrides, performance-limit overrides, forced P-states, locked-clock mode, and booting GSP-RM at boost clocks. These can be useful for deterministic compute, undervolting, or removing a narrow driver/VBIOS policy.

The upside is modest because RTX 3090 and 4090 already ship with aggressive consumer power envelopes; their professional siblings are generally lower-power cards. The real constraints are the board VRM, cooling, voltage reliability, and silicon frequency curve. This is more likely to produce a configurable single-digit gain than an A100-style step change. The primitive could emulate a modified VBIOS policy after signature verification, but it does not increase physical current or thermal capacity.

## Ideas that static evidence demotes

| Idea | Why it is weak |
|---|---|
| MIG on GA102/AD102 | NVIDIA’s generated HAL excludes both architectures even while marking them SR-IOV-capable. Professional AD102 uses vGPU. |
| PCIe Gen5 | GA102 and AD102 products, including professional variants, implement Gen4. No same-die product proves a hidden Gen5 PHY. |
| NVLink on RTX 4090 | AD102 professional cards also omit NVLink and the board has no connector. |
| Extra stock VRAM | There are no unfitted logical bytes to reveal; capacity requires physical packages or a narrower salvage map. |
| Device-ID spoof alone | Branding, fuses, engine masks, and host/GSP product checks are independent. A new ID can leave every capability unchanged. |
| NVENC session-count bypass | Modern driver policy can already change session limits; it does not add physical encoder throughput. |
| Runtime DRAM-ECC register flip | The effective controller mode is initialized earlier and prior late writes changed readback without proving protection. |
| More Tensor modes | The meaningful GA102/AD102 FP32-accumulate throughput selectors are already the discovered feature-override target; the next gains lie elsewhere. |

## Recommended experimental order when hardware is available again

This order maximizes information per reboot and avoids developing a WPR patch for a feature already controlled by a key.

1. **Build a stock inventory collector.** Dump GSP static info, engine caps, device-info table, branding, SR-IOV state, BAR sizes, ECC capabilities, and per-engine reset/power state before CUDA initializes.
2. **Run one-key-at-a-time GSP probes.** Start with `RmCeExposeAllLce=1`, `RMDisableFeatureDisablement=1`, `RmEmulationQuadro=1`, `GridSupportQuadro=1`, `RMSetSriovMode=1`, then the SRAM-ECC keys separately. Capture the first divergence from stock, including boot failures.
3. **Use a professional same-die control.** The decisive comparison is 4090 versus RTX 6000 Ada/L40, or 3090 versus RTX A6000/A40, with the same driver branch. Diff the GSP inputs and resulting engine/device tables.
4. **Target media masks first.** Patch the earliest GSP-derived engine presence value, then verify that the extra engine appears in device info and leaves reset before submitting work.
5. **Develop a pre-init hook.** Reuse the Booter entry to alter GSP static data or an early protected register before topology construction. Avoid late host-side count spoofing.
6. **Try subtractive salvage.** Disable one known-good TPC or reduce FB size as a controlled validation that the hook changes real topology coherently.
7. **Only then attempt additive topology.** Compare each recovered unit against a pro control at idle, load, voltage, and temperature. A count change without workload completion is not success.

The fastest feedback loop for any target is: **stock inventory → one input change → engine/topology inventory → smallest real workload**. Broad benchmark and persistence testing can wait until that sequence shows a physical change.

## Static evidence and primary sources

### NVIDIA architecture/product documentation

- [NVIDIA Ada GPU Architecture whitepaper](https://images.nvidia.com/aem-dam/Solutions/geforce/ada/nvidia-ada-gpu-architecture.pdf): full AD102 topology; RTX 4090 configuration; L40 configuration and 3× encode/3× decode/4× JPEG decode.
- [NVIDIA RTX Ada GPU Architecture whitepaper](https://images.nvidia.com/aem-dam/en-zz/Solutions/technologies/NVIDIA-ADA-GPU-PROVIZ-Architecture-Whitepaper_1.1.pdf): RTX 6000 Ada 142 SM, 192 ROP, 96 MiB L2, 3× encode, 3× decode.
- [NVIDIA Ampere GA102 Architecture whitepaper](https://www.nvidia.com/content/PDF/nvidia-ampere-ga-102-gpu-architecture-whitepaper-v2.pdf): full GA102 84-SM topology and RTX 3090 82-SM configuration.
- [NVIDIA vGPU supported GPUs](https://docs.nvidia.com/vgpu/gpus-supported-by-vgpu.html): RTX A6000 and RTX 6000 Ada support.
- [NVIDIA vGPU type reference](https://docs.nvidia.com/vgpu/latest/grid-vgpu-user-guide/virtual-gpu-types-grid-reference.html): published RTX 6000 Ada vGPU profiles.
- [NVIDIA 8K60 split-frame encoding note](https://developer.nvidia.com/blog/?p=75226): two NVENC on RTX 4090/4080 and three on RTX 6000 Ada/L40.

### Open source and binary receipts in this workspace

- [`kernel_fifo_ad102.c`](../arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/fifo/arch/ada/kernel_fifo_ad102.c): AD102 identifiers for NVENC0–2, NVDEC0–3, and NVJPG0–3.
- [`gpu.c`](../arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/gpu.c): host engine presence derives from GSP `engineCaps`.
- [`gpu_gspclient.c`](../arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/gpu_gspclient.c): host receives the device-information table from GSP.
- [`g_gpu_nvoc.c`](../arch-source-audit/open-gpu-main/src/nvidia/generated/g_gpu_nvoc.c): generated architecture flags for SR-IOV, vGPU offload, and MIG.
- [`gpu_registry.c`](../arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/gpu_registry.c): `RMSetSriovMode` changes SR-IOV state.
- [`kernel_gsp.c`](../arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c): registry packaging/static information, branding, engine mask, and feature parsing.
- [`os-registry.c`](../arch-source-audit/open-gpu-main/kernel-open/nvidia/os-registry.c): Linux arbitrary/per-device `RegistryDwords` parsing.
- [`ad102-gsp-registry-strings.txt`](./ad102-gsp-registry-strings.txt): extracted strings from the 580.159.03 AD102 GSP-RM image.
- [`target-xrefs.disasm.txt`](./target-xrefs.disasm.txt): static executable cross-references for the highest-value live keys.
- [`ghidra-import.log`](./ghidra-import.log): analyzed AD102 GSP image and decompilation receipts.
- [`ghidra-second-pass.log`](./ghidra-second-pass.log): follow-up cross-references for framebuffer sizing, SR-IOV heavy mode, NVJPG, profiling, and rejected/simple-topology leads.
- [Canary in the Crypto Mine paper and exploit record](https://zenodo.org/records/20916112): post-verification Booter corruption and Heavy-Secure code execution.

### Existing demonstrations that bound the opportunity

- [GeForce GPUDirect RDMA patch](https://github.com/mcornea/geforce-gpudirect-rdma): GeForce P2P/GPUDirect policy can already be changed in the open driver.
- [48-GiB RTX 4090 validation repository](https://github.com/gparemsky/48gb4090): capacity increase after physical memory modification.
- [48-GiB RTX 3090 validation repository](https://github.com/Danial-Dirar/3090-48gb-vram-mod-validator): an acceptance-test suite that describes the expected 48-GiB result; it does not itself document construction of a working card.

## Overall judgement

If the objective is a spectacular benchmark number, pursue AD102 media engines before full-die SMs. The same-die delta is large, the driver already models the instances, and the failure modes are localized.

If the objective is a new product capability, pursue SR-IOV/vGPU. Static evidence is stronger than expected, but success requires coordinating several layers rather than finding one magic register.

If the objective is the best chance of creating real value from cheap hardware, build the pre-init tooling around deliberate down-binning and memory-channel exclusion. It uses the same hard-won access, follows the direction NVIDIA’s fuse machinery was designed to support, and can be tested on known-good cards before buying broken ones.
