# Static configuration callback audit

The `+0x918` callback is **not a no-op** for the supplied GB202 firmware. It is bound to a function that forwards the two configuration words to register-access methods with offsets `0x381c` and `0x3820`. The selected direct address resolver maps these to `0x82381c` and `0x823820`. The same mapping is present for AD102 in both supplied firmware versions.

This is an offline analysis of the supplied files. No firmware was executed, no VM was used, and no device state was read or written. This establishes code selection and dataflow; it does not establish that a runtime configuration was parsed, the relevant initialization stage executed, a bus transaction was accepted, or hardware behavior changed.

## Inputs and selected methods

The chip-index premises are the parent task's verified NVIDIA 580.95.05 source mappings: GB202 → ChipHal index 69 (`0x45`), AD102 → index 52 (`0x34`). The binary binders divide the halfword at the HalSpec owner's `+0x10` into `index >> 5` and `index & 31`, matching those group/bit indices. `+0x12` is also loaded, but is not consulted before the relevant `+0x918` assignment in either traced path.

| Firmware / chip index | Binder | Store to `+0x918` | Selected callback | Nested object from root | Nested `+0x130` write method | Nested `+0x160` address resolver |
| --- | --- | --- | --- | --- | --- | --- |
| 580.95.05 / GB202 69 | `0x1afdf80` | `0x1afe710` | `0x14a9350` | `+0x1b20` | `0x1400500` (store `0x19a0c10`) | `0x13faddc` (store `0x19a08ca`) |
| 580.95.05 / AD102 52 | `0x1afdf80` | `0x1aff63e` | `0x14a9350` | `+0x1b20` | `0x1400500` (store `0x19a0f86`) | `0x13faddc` (store `0x19a1014`) |
| 580.159.03 / AD102 52 | `0x1b11ee0` | `0x1b1359e` | `0x14af2e4` | `+0x1b28` | `0x14049fc` (store `0x19adb32`) | `0x13ff2d8` (store `0x19adbc0`) |

The bounded branch traces reach the return in each binder, and contain exactly one store to the object's `+0x918`. They do not stop immediately after finding a candidate store. The selected values therefore survive the complete traced binder invocation.

The nested register-access object has class ID `0x95ba71`, size `0x310`. In 580.95.05 the object creation call at `0x1431688`–`0x14316a2` supplies its destination as root `+0x1b20`; its class descriptor is at `0x1c5cd90` and its creator is `0x19a0754`. In 580.159.03 the corresponding class descriptor is `0x1c741f0` and creator is `0x19ad300`.

## Original default versus selected callback

The generic default is a stub: descriptor `0x1c2f698 + 0x210` contains `0x1155b98`. The generic constructor loads it at `0x11576ac` and copies it to object `+0x918` at `0x115771c`. Function `0x1155b98` just returns zero. The chip binder subsequently replaces this default as shown above.

The eight initial candidate stores resolve as follows; equal byte offsets in other object layouts are not sufficient to identify a configuration callback:

| Candidate store | Stored function |
| --- | --- |
| `0x1915a04` | `0x12e5258` |
| `0x1915a92` | `0x192d8bc` |
| `0x19176c0` | `0x192d8bc` |
| `0x1917a1a` | `0x12994ec` |
| `0x1afe14e` | `0x14a9350` |
| `0x1afe710` | `0x14a9350` |
| `0x1aff63e` | `0x14a9350` |
| `0x1b05e5e` | `0x135e500` |

## Configuration word dataflow

In 580.95.05 the consumers at `0x14ac45a` / `0x14ac49c` load the object's selected `+0x918` callback. The first call at `0x14ac46c` supplies `a2 = &object[0xe60]`, `a3 = 0`; the second at `0x14ac4ac` supplies `a2 = 0`, `a3 = &object[0xe64]`. These correspond to the parent task's already identified `RMOverrideSmSpeedSelect` and `RMOverrideSmSpeedSelect1` storage. The two caller-side enable bytes are read at object `+0xdff` and `+0xe00`.

Function `0x14a9350`:

* Loads the nested object from root `+0x1b20` (`0x14a935c`–`0x14a9360`).
* If `a2 != 0`, loads its 32-bit word (`0x14a936e`), sets the offset argument to `0x381c` and index argument to zero, and calls nested `+0x130` (`0x14a937c`).
* If `a3 != 0`, loads its 32-bit word (`0x14a9388`), sets offset `0x3820` and index zero, and tail-calls the same method (`0x14a93a2`).

The corresponding 580.159.03 consumers are `0x14b1f6e` / `0x14b1fb0`. Callback `0x14af2e4` has the same word forwarding behavior, with the nested object moved to root `+0x1b28`.

The consumers do not inspect a return value after either call. However, these routines have the shape of void register writes; the binary does **not** support a specific claim that an error status is silently ignored.

## Write route and conditional predicate

In original write method `0x1400500`, the requested offset is reduced modulo `0x6000` at `0x1400506`. Both `0x381c` and `0x3820` remain unchanged. If the nested object has a window table at `+0x2e8`, the method selects index zero (entry stride `0x88`) and ultimately calls the window register object's `+0x40` method with that offset and the original 32-bit data (`0x14005e8`–`0x1400610`).

With no window table, the direct route loads the mapped register base from root `+0xad8`, calls nested `+0x160`, aligns the returned address to a 4-byte boundary, and stores the original 32-bit data (`0x1400676`–`0x1400692`). The selected resolver at `0x13faddc` returns:

```
0x820000 + (requested_offset % 0x820000)
```

Thus the two offsets map to `0x82381c` and `0x823820`. The instruction-level resolver and write route are also present in 580.159.03 at `0x13ff2d8` and `0x14049fc`.

The write method has these additional branches and checks:

* It loads the nested object's window table at `+0x2e8` and its entry count at `+0x2e4`. A present table selects a window entry with stride `0x88`; the caller-supplied index is zero. An out-of-range index takes a logging/assertion path. A null table selects the direct mapped-register route.
* It reads a root flag at `+0x498c` (`0x140055e`, or `0x14006c4` on the null-table route). A set flag enables offset filtering. For these two offsets, the selected resolver and comparison at `0x140058e`–`0x14005a2` still lead to the write predicate: `(resolver(0x10) + 0x35c) << 2 = 0x02080db0`, which is greater than both `0x381c` and `0x3820`. Thus this filter does not itself drop these two offsets in the traced binding.
* It loads a conditional object from root `+0x1b18`; if that object's byte `+0x108` is set, it invokes its `+0x100` predicate with the last two arguments zero. A nonzero predicate result takes the logging/return path without reaching the data write (`0x14005c0`–`0x14005d4`, `0x1400612`–`0x1400628`, and `0x14006fc`–`0x140070e`). This conditional object is class `0xd73cf9`, creator `0x19a3374`.

For both chip indices 69 and 52, the object's creator initially stores **zero** into byte `+0x108` at `0x19a344a`. The selected predicate for GB202 is `0x1454838`; if enabled later, it returns the inverse of bit 3 read from mapped register offset `0x1381e4`. AD102's predicate is `0x1454810`, with offset `0x1373a0`. The audit does not assume whether the enable byte changes later at runtime, and assigns no unverified policy name to this predicate.

The 32-bit values are forwarded without a data mask: callback `lw` → argument `a3` → write method's saved `s3` → final `sw`, or the equivalent `a2` data argument to the window object's write method. Address alignment changes the address only. The direct route performs no readback after its final `sw`; its remaining instructions check the stack canary and return. The callback performs no readback and does not check the result of the delegated write. The window route tail-calls another write method; this audit has not established whether that deeper implementation performs a readback.

Consequently the static result rules out “GB202 leaves this slot on the generic no-op” for the supplied binding. It does **not** distinguish “the consumer never ran” from “it ran but the write was suppressed by a runtime predicate” or “it ran and the hardware did not exhibit a measurable change.” A negative throughput measurement alone cannot select among those cases.

## Reproduction and receipts

`audit-summary.json` contains input hashes and machine-readable selected stores. `580.95.05-disassembly.txt` and `580.159.03-disassembly.txt` retain the complete callbacks, write methods and resolvers, plus relevant constructor spans. Per-chip `*-binder-full-path.dis` files retain every instruction on the complete bounded binder path; `*-nested0x130-path.dis` and `*-nested0x160-path.dis` retain the selected nested method assignments.

`disasm.py`, `trace_hal.py`, and `make_receipts.py` are local read-only analysis helpers. `trace_hal.py` interprets only the simple branch/arithmetic/memory-copy instructions required for these binder paths, using synthetic memory and the supplied chip index; it does not execute firmware calls or access hardware. Reproduce from the workspace root with:

```
python3 work/firmware-config-audit/make_receipts.py
```
