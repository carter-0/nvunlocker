# Read-only audit of proprietary CEC0 THROTTLE_SM defaults

Status: used for the read-only audit of `libcuda.so.580.95.05`; see [findings.md](findings.md). The candidate encodings below are a search plan, not claims about emitted method values or runtime behavior.

The requested question is whether an ordinary initialization or launch path in the exact matching driver emits Blackwell B compute method `NVCEC0_THROTTLE_SM` with an identifiable default value. The method is `0x07fc`, `MULTIPLY_ADD` is bit 0, and NVIDIA defines FALSE=0/TRUE=1 in the full CEC0 class header (source: `oct18/work/rtx4090-unlock/official-open-gpu-doc/classes/compute/clcec0.h`; not bundled here). Kepler's reuse of `0x07fc` for texture operand ordering must not be used as evidence here.

## Artifact intake

Record the supplied absolute path, SHA-256, file size, ELF class/architecture, build ID, SONAME, and driver-version strings. Confirm that this is the driver library paired with the experiment, rather than a stub, compat-library shim, or a different installed driver release. Keep all inspection local and read-only; do not load or execute the library.

If a candidate resides in a dependency instead of `libcuda`, identify that dependency and its hash before extending the evidence. Lack of a candidate in `libcuda` alone will not prove lack of driver programming.

## Packet-format basis and candidate constants

NVIDIA's A06F DMA definitions (source: `oct18/work/arch-source-audit/open-gpu-580.95.05/src/common/sdk/nvidia/inc/class/cla06f.h`; not bundled here) publish address bits 11:0, subchannel bits 15:13, count/immediate-data bits 28:16, and opcode bits 31:29. Mesa's [packet builder](https://gitlab.freedesktop.org/mesa/mesa/-/blob/c823a83e8f373a5c36c2b9ed1d7dc98a4f3360ee/src/nouveau/headers/nv_push.h#L106) explicitly stores the byte method address shifted right by two. Therefore `0x07fc >> 2 = 0x01ff`.

The following are **candidate encodings only**, illustrated with subchannel 1; the target library's actual class binding/subchannel must be established independently:

| Packet form | Illustrative header | Meaning if it is really a push-buffer header |
|---|---:|---|
| Incrementing, count 1 | `0x200121ff` | First payload belongs to `0x07fc` |
| Incrementing, count 5 | `0x200521ff` | First payload belongs to `0x07fc`; later payloads address later methods |
| Nonincrementing, count 1 | `0x600121ff` | Payload belongs to `0x07fc` |
| Increment-once, count 1 | `0xa00121ff` | First payload belongs to `0x07fc` |
| Immediate, value 0 | `0x800021ff` | The value is encoded in the header |
| Immediate, value 1 | `0x800121ff` | The value is encoded in the header |

Search all eight subchannels, both immediate values, incrementing packets beginning earlier whose method interval includes `0x07fc`, nonincrementing packets, and increment-once packets. A packet can be built dynamically from shifts/ORs, so absence of a full encoded constant is not a negative proof. Search primitive method/word-address/class constants too: `0x07fc`, `0x01ff`, `0xcec0`, and `0xce97`; both 32-bit table entries and CPU instruction immediates may carry them.

The little-endian bytes `fc 07 00 00` or `ff 01 00 00` alone establish no method use. Neither does a coincidental `ff 21 01 20` sequence. Treat all raw-byte matches only as locations to inspect.

## Required cross-references

1. Map each interesting file offset to an ELF section and virtual address. Distinguish executable instructions, allocated read-only/data tables, debug/string material, and non-loaded bytes.
2. For a code hit, disassemble the containing function and follow stores/calls until the value demonstrably reaches the driver's method/push-buffer builder. Distinguish method headers, arguments, comparisons, lengths, and unrelated constants.
3. For a table hit, identify a code reference to the table and show how entries are decoded or copied into a command stream. A plausible static packet layout without a consumer is insufficient.
4. Recover the exact class and subchannel context. Show CEC0 selection/binding in the same path or the concrete class-dispatch entry selecting the code. A CE97 graphics use, an older-class use, or an unrelated class at the same offset cannot establish the compute default.
5. Recover the payload source. Constant 0/1 is stronger than a register whose value depends on an unresolved condition. Account for immediate packets and packets that include the target method after an earlier start address.
6. Determine whether the path is ordinary context initialization, an optional setting, validation/test code, or an error path. Note conditions and possible later overwrites. A branch that can emit a value does not by itself establish the normal default.

## Result vocabulary

- **Byte candidate:** matching literal only; no behavior claim.
- **Emitter identified:** code/table is connected to a push-buffer producer, but class or execution conditions remain unresolved.
- **CEC0 programming identified:** class context and exact value source are resolved; report branch conditions.
- **Default established statically:** ordinary initialization path and no unresolved controlling condition/later overwrite in the audited scope. This establishes intended emitted state, not successful hardware acceptance or Tensor throughput behavior.

Any negative result must name the sections/symbols/paths searched and preserve the possibility of dynamic construction, another dependency, firmware initialization, or a path outside the bounded audit. A static default write never by itself proves the half/full Tensor-rate effect.

The local CPU disassembly tool available at preparation time is `/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/llvm-objdump`. Its use will be inspection only. No patching, emulation, execution, VM access, or hardware write belongs to this audit.
