# Topology expansion and the other attempts

This page covers useful negative results, unfinished prototypes and research-only leads. A prepared patch or accepted mask is not a completed hardware unlock.

## AD102: more SMs on RTX 4090

The separate topology run targeted 12 GPCs / 72 TPCs / 144 SMs, and later an RTX6000-like 71-TPC / 142-SM configuration. The sampled 4090 exposed 128 SMs. This work is separate from its successful tensor issue-rate change.

The Booter path opened protected MMIO; expanded topology words sometimes read back. GSP then watchdogged while constructing/initializing the expanded topology, and several runs hard-locked the VM. No numerical workload ever established additional usable SMs.

The archive preserves experiments with authenticated-source timing, native DMA, Radix3/WPR mappings, PBUS markers, cached GPC/TPC data, post-auth source rewrites and deferred mapping cleanup. A benign source-mapping control also locked the VM, implicating lifecycle/mapping behavior independently of changed firmware bytes. A stale function pointer was corrected. Later patch revisions consistently updated advertised mask, initialization loop mask and popcount; these revisions were prepared but not validated to a working expanded GPU.

Modes 29–32 covered TPC-only, full 144-SM, GPC-only and 142-SM variants. The final retained revision deferred Radix3 unmapping until `AD102_RM_READY`. SSH still could not complete after repeated faults, so the next run was never completed in the available record. Subjective success probabilities quoted in the conversations were estimates, not experiment statistics.

Sources: [AD102 work](../evidence/files/oct18/work/ad102-topology/), [driver-tree patches](../evidence/upstream-patches/), [main stored execution segment](../evidence/history/messages/01a1509d-5c8e-7952-8e96-2e637d7ee432.md).

## AD103: RTX 4070 Ti SUPER toward larger topology

The sampled card was AD103-275 with 66 SMs. The Booter primitive transferred and opened protected access. Inventory found a disabled GPC, four additional disabled TPCs in that GPC and three singleton TPC disablements elsewhere; whole-GPC defective mask read zero. That is a configuration observation, not a health test of the missing units.

A Heavy-Secure raw GPC shadow write wedged initialization. Subsequent WPR controls also locked the GPU/SSH. Isolated probes and a signed WPR snapshot route were prepared, but access remained unavailable. No additional operational SMs or performance result was obtained.

Sources: [AD103 work](../evidence/files/oct18/work/ad103-topology/), [conversation](../evidence/history/messages/01a1509c-99ad-7c83-bb37-1c710fda98ed.md).

## GB202 / RTX 5090: unsuccessful or unqualified features

| Attempt | What the tests actually established |
|---|---|
| Direct host/GSP tensor writes | Stock selector writes ignored or rejected. This motivated the later successful PMU route. |
| Context-controller `THROTTLE_SM` | A setting reduced scalar FFMA ~40%, proving the control operated, but tensor rate did not improve. |
| Registry/feature-disable switches | Several tested settings did not change the tensor cap. A later constructor trace corrected the claim that some cached words were immutable fuse values. |
| Extra GPCs/SMs | Direct protected write faulted; no extra compute capacity. |
| Physical L2 slice mask | Effective mask path was identified; PMU clear faulted and did not activate slices. The later retention result changes priority within existing cache. |
| MIG | Direct write returned status but the disable readback stayed unchanged; no MIG functionality. |
| VRAM/register ECC | Feature/status bits could change, but initialization/diagnostics did not establish working protection. Zero counters alone prove nothing. |
| GPCMMU parity | Initialization/context-switch faults were partly resolved, later helper-free operation worked, but error injection/protection verification remained unavailable. Experimental mode restored off. |
| NVENC / NvFBC | Workstation flag did not satisfy a separate product-qualification gate. Session cap stayed eight in the tested configuration. |
| Other graphics fields | Broad texture/filtering/fill/geometry/tessellation/path tests produced no comparable extra gain. Some context bits changed raster coverage, invalidating same-image speed comparisons. |
| OptiX/RT | Identified the RT enable flag and observed all 170 RT cores already available. Tested rate field/capability comparisons added no gain. |
| Larger shared-memory allocation | Direct 99 KiB launches worked; 103 KiB and canonical 132 KiB configurations stalled. Bypassing the API check was insufficient. |
| Native remote multicast | Local bulk delivery worked; native remote tensor/global targets were rejected. Compiler/helper forms or shared-memory transfers could work stock without a performance win. |
| Server Blackwell Tensor Memory | Native SM120 decoder rejected tested allocation/load/store encodings. This narrows the instruction route without proving absent circuitry. |
| PMU raw PERF unload/load | Acknowledgment/brief healthy state was followed by asynchronous faults. No bootstrap-free helper conversion established. |
| VFE membership replacement | Removing a variable faulted before conversion/re-add; original bootstrap/reload method retained. |
| Extreme clock/curve settings | Several higher profiles caused Xid/PMU/context faults; lower validated profiles were ordinary overclocking and were later excluded from scope. |

Sources: [extended results](../evidence/files/oct18/outputs/rtx5090-next-step/README.md), [continuation work/cursor](../evidence/files/oct18/work/rtx5090-next/), [original GB202 work](../evidence/files/oct18/work/rtx5090-unlock/), [late conversation](../evidence/history/messages/01a15124-8103-7770-b143-ff149218d736.md).

## Static research and candidate lists

The archive also retains GSP/RISC-V cross-reference tooling, firmware config/condition parsing, register-filter and compute-method audits, public PRC research, rollback/update-policy investigation, VBIOS comparisons, DGX Spark portability discussion, hypothetical consumer clusters and GPU/used-price/rental surveys.

These materials helped choose targets. They are not experiments on every mentioned GPU, a verified driver-persistence guarantee, an actual distributed training/inference benchmark, or evidence of realized resale profit. Quoted prices, rental listings, market depth and product specifications are dated research snapshots. The collection did not refresh them.

Useful entry points: [architecture audit](../evidence/files/oct18/work/arch-source-audit/report.md), [cross-generation validation](../evidence/files/oct18/work/crossgen-validation/README.md), [firmware audit](../evidence/files/oct18/work/firmware-config-audit/REPORT.md), [positive-gains research](../evidence/files/oct18/work/positive-gains-research/REPORT.md), [source/thread index](../SOURCES.md).
