# Graphics override execution preconditions in official 580.95.05 GSP

This extends `work/firmware-config-audit/REPORT.md`; it does not repeat or revise the established register writer, address resolver, or downstream predicate analysis. The input is the existing official 580.95.05 inner GSP image `work/root-analysis/gb202/gsp_rm_inner_1a0040.elf`, SHA-256 `7311911a812cd2998cb15ecf5521afab0d222a65b53598fe451da184cb3faff8`.

The new result is that **GB202 and AD102 select the same upstream consumer as well as the same final override callback**. The two key-presence bytes, populated during Graphics engine construction, are the immediate runtime gates. No chip-specific rejection of these keys or rejection of a zero DWORD occurs in the reader or consumer examined here. There are earlier object/setup failure paths and a separate software-registry cache/fallback distinction. Static analysis alone cannot establish which branches the tested GPU actually took. The later raw-log follow-up below positively confirms both consumers in the supplied override trial.

No firmware or other binary was executed. No remote machine, device, MMIO, firmware modification, or VM operation was used. Local Python disassembly, byte inspection, control-flow graph construction, and the existing restricted binder interpreter were used. The interpreter tracks synthetic registers/memory through assignment/branch instructions; it does not execute firmware calls or hardware instructions.

## Construction stage and object identity

The relevant object is `Graphics`, class ID `0xd334df`, matching the official source declaration in `work/arch-source-audit/open-gpu-580.95.05/src/nvidia/generated/g_eng_desc_nvoc.h:287`.

The firmware class descriptor at `0x1c5c6d8` contains size `0x3e28`, class ID `0xd334df`, and creator `0x19a7514`. Creator `0x19a7514` converges both the caller-supplied-storage and new-allocation cases on zeroing the `0x3e28`-byte object at `0x19a755c`–`0x19a756a`. In the new-allocation case, the allocation at `0x19a80f0`/`0x19a80f4` returns to this zeroing block when nonnull. Thus the presence bytes start clear on this creation path. The creator installs Graphics metadata `0x1c57a78` at object `+0`, and OBJENGSTATE metadata `0x1c57a90` at `+8` (`0x19a7636`–`0x19a766c`).

The key-reading function at `0x14777e4` is the Graphics **ConstructEngine** implementation, established through an inherited-vtable bridge rather than proximity:

1. The first function in official `NVOC_VTABLE__OBJENGSTATE` is `engstateConstructEngine` (`generated/g_eng_state_nvoc.h:141`–`142`). Its metadata layout is RTTI, Object metadata, then this vtable (`:159`–`163`).
2. Graphics' OBJENGSTATE vtable starts at `0x1c57ac0`, whose first entry is `0x199d584`.
3. That thunk subtracts 8 from the base-object pointer, loads Graphics metadata from the resulting object, and tail-calls metadata `+0x168` (`0x199d58a`–`0x199d598`).
4. `0x1c57a78 + 0x168 = 0x1c57be0`, containing `0x14777e4`.

The initializer stores the low byte of its engine descriptor at Graphics `+0xe30` (`0x147780a`–`0x147781a`). Both selector keys are read in this construction operation, after its subordinate setup work. Their respective successful `0x1043100` returns are checked at `0x1478778`–`0x147877a` and `0x14787a4`–`0x14787a6`. Only success sets presence `+0xdff`/`+0xe00` to 1 and writes `+0xe60`/`+0xe64`. The DWORD itself is not tested for truth; zero is a present value.

The construction routine has real earlier failure paths: status failure after helper `0x19c6cf8` at `0x14778e4` branches to cleanup/return, and required allocation failures at `0x14784d8`, `0x147853a`, and `0x14785ba` return status `0x51` (`NV_ERR_NO_MEMORY`, official `nvstatuscodes.h:110`) before these key reads. Other subordinate object creation checks exist in the routine; these are initialization failures rather than a demonstrated SKU policy switch. A control-flow graph receipt identifies the branches dominating the first key read in `parser-dominators.txt`.

For lifecycle context, official `gpu.c:1417`–`1502` creates a permitted child, performs `engstateConstructBase`, invokes `engstateConstructEngine`, and deletes the child if construction fails or the engine is marked missing. `gpuShouldCreateObject` permits only a class present in the HAL's child list and an instance index below its instance count (`gpu.c:1674`–`1693`). The source also describes engine removal before later state initialization (`gpu.c:1714` onward). Those are general lifecycle conditions; the private Graphics initializer body is not present in the open source.

## Common consumer selected on both chips

The complete existing binder can be followed to its return with the already established chip indices, 69 for GB202 and 52 for AD102:

| Chip | Store to Graphics `+0xa38` | Stored consumer | Store to Graphics `+0x918` | Stored writer callback |
|---|---|---|---|---|
| GB202, 69 | `0x1afefba` | `0x14ac150` | `0x1afe710` | `0x14a9350` |
| AD102, 52 | `0x1aff8b8` | `0x14ac150` | `0x1aff63e` | `0x14a9350` |

These assignments survive the complete binder, not merely the next few instructions. See `binding-receipts.txt`. The creator invokes this binder at `0x19a8068`/`0x19a806c`.

The upstream indirect caller at `0x1489c14`–`0x1489c1c` loads Graphics `+0xa38` and calls it with `(GPU, Graphics)`. It belongs to a larger routine at `0x14883cc` that receives an additional object pointer and performs substantial object/context preparation first. Its two direct callers found are `0x144f134` and `0x19b8fac`. This is evidence that callback binding alone does not establish execution. The private name and complete higher-level lifecycle contract of `0x14883cc` are not established here; it would be inaccurate to label it unconditionally as every GPU state load.

Within selected consumer `0x14ac150`:

- Two calls to `0x1b392d8` must return status zero. Nonzero status at `0x14ac1b0` or `0x14ac1da` takes an error path that returns without the selector section.
- GPU `+0x4f8b`, GPU `+0x643`, and Graphics `+0xe3c` choose additional setup work. Their normal branches rejoin the shared setup at `0x14ac1fe`/`0x14ac34a`; they do not, by themselves, bypass the selector section.
- Graphics `+0xdc8` chooses additional work at `0x14ac4b0` that rejoins at `0x14ac222` (`0x14ac4fc`). Graphics `+0xdca` chooses another callback at `0x14ac420` and then checks `+0xdff` at `0x14ac430`. Neither byte is a demonstrated override-disable bit.
- A nonzero Graphics `+0xdff` reaches the first callback call at `0x14ac46c`. A nonzero `+0xe00` reaches the second at `0x14ac4ac`. If both are zero, both calls are skipped. These are independent keys.
- The checks at `0x14ac234`/`0x14ac242` and `0x14ac430`/`0x14ac472` inspect presence, not the DWORD values. Zero-valued inputs are forwarded to the writer when present.

The remainder of the previously audited writer route, including its conditional hardware predicate, still applies after these calls. This report intentionally does not rerun that analysis.

## Software registry readiness and fallback

Reader `0x1043100` is common code and does not inspect a chip ID in the examined body. It validates the key/output pointers, then uses a normalized software registry cache:

- `0x1043132`/`0x1043136` reads readiness byte VA `0x419b3dc`.
- When nonzero, `0x1043144`/`0x1043148` calls lookup `0x1a57cdc` with type 1. A hit returns its inline 32-bit value from node `+0x10`, copies it to the output, and returns zero (`0x104314e`–`0x1043154`).
- A miss then tries type 2 at `0x10431be`/`0x10431c2`. A hit whose length at node `+0x14` is greater than 3 reads the first DWORD through node pointer `+8` and returns zero.
- The lookup itself follows a linked list, matches node type byte `+0x18`, and compares the inline NUL-terminated name at `+0x19` case-insensitively (`0x1a57cdc`–`0x1a57d5c`). It does not use a GPU/SKU argument.
- **Readiness zero is an assertion/log path, not a silent skip:** `0x104317a` onward logs/asserts, then reaches the same type-1 lookup at `0x10431ac`. Whether an assertion traps at runtime is outside static proof. Simply changing this readiness state is not evidence for a supported alternative route to apply the DWORDs.
- Only failure to find a usable type-1/type-2 cache entry reaches fallback at `0x104320e`. A null GPU returns `0x31` (`NV_ERR_INVALID_OBJECT`). A nonzero GPU byte `+0x5bb` goes through a log/assert block and returns `0x3f` (`NV_ERR_INVALID_REQUEST`). With a nonnull GPU and that byte clear, it builds fallback arguments and calls `0x10425c4` at `0x104327e`/`0x1043282`; only successful outer and inner statuses copy the fallback DWORD and return zero.

The semantic names of readiness byte `0x419b3dc`, GPU `+0x5bb`, and the fallback service are not established by the available private-source symbols. In particular, assigning a confidential-compute, SKU-lock, or Blackwell-only policy meaning to `+0x5bb` would be speculative. Its failure applies to the fallback branch; it does not reject a cache hit.

## What this resolves, and what remains open

The examined common construction, registry-reader, and consumer code supports neither “GB202 binds this consumer to a no-op” nor “a zero override DWORD is treated as absent.” It also does not expose a distinct GB202 initialization mode that bypasses the read while still supplying valid presence/value fields. The observed successful alternative read is type-2 binary cache data of at least four bytes; that is an alternate representation of the same software configuration, not a way to bypass the consumer's presence checks.

A later state transition may reuse an existing Graphics object and its already populated fields rather than rerun construction. Conversely, deleting and recreating this object clears those fields before the next ConstructEngine call. The general lifecycle source permits this distinction, but this static audit does not prove what reset/reload operation happened in the tested session or whether `0x14883cc` was entered afterward.

The missing runtime observations are therefore: (1) `0x1043100` returned zero for each key during the relevant Graphics construction; (2) the corresponding presence/value fields remained populated in that object; (3) setup reached `0x1489c1c` and `0x14ac46c`/`0x14ac4ac`; and (4) the separately audited downstream write predicate allowed the transaction. The existing negative throughput/readback result cannot choose among these possibilities.

Receipts are local disassembly text and restricted synthetic binder traces. `trace_preconditions.py` resolves immediate PC-relative pairs and reads bytes; `cfg.py` builds an intraprocedural graph treating calls as fallthrough and does not infer behavior inside calls. Its dominance output is supplementary evidence and does not prove opaque helpers return normally or that runtime assertions are harmless.

## Follow-up: `RmDisableRegistryCaching` does not select the global reader source

The firmware recognizes `RmDisableRegistryCaching`, but its handler does **not** change the global software-registry readiness byte or direct the two SM override keys to a different reader. No definition or documented interface for this key was found in either of the existing official open-source trees (580.95.05 and main). Recognition in signed firmware establishes an implemented input, not a public support contract.

The string occurs at VA `0x1e56318`. Its direct reference is `0x1a95b8c`/`0x1a95b90`, immediately followed by a call to the same reader `0x1043100` at `0x1a95b96`/`0x1a95b9a`. If that read fails, the handler skips its update. If successful, four low bits independently set four per-GPU Boolean fields:

| DWORD bit | Per-GPU destination | Store |
|---|---|---|
| `0x1` | GPU `+0x6830` | `0x1a95bbc` |
| `0x2` | GPU `+0x6831` | `0x1a95bcc` |
| `0x4` | GPU `+0x6832` | `0x1a95bdc` |
| `0x8` | GPU `+0x6833` | `0x1a95bea` |

Unset bits leave the corresponding field alone; these four stores set a byte to 1. The handler contains no write to global readiness `0x419b3dc`, no traversal or clearing of the global key list, and no registry import/update call. The examined common reader `0x1043100` and its cache search `0x1a57cdc` do not consult these per-GPU fields.

Concrete consumers distinguish these flags from the global software-key cache:

- GPU `+0x6831` at `0x1281788`–`0x1281790` selects a branch around a read of `RmExtDeviceCache` (`0x12817a6`–`0x12817b4`).
- The `+0x6832` field is consumed in a thermal initialization path at `0x1865744`–`0x186574c`, immediately before the `RmThermalCacheDisable` option at `0x1865758`–`0x186576a`.
- GPU `+0x6833` at `0x17affe8`–`0x17afff6` clears a field in an I2C-related initializer, next to `RMI2cRevalidateDdcPortWAR` and other I2C options.

The precise private names of all four Booleans, and the complete consumer set for bit `0x1`, are not established. They must not be inferred from another object's field at the same numeric offset. The proven distinction is that these are four per-GPU flags with device-cache consumers, whereas the key lookup uses a separate global list and global readiness state.

The global import lifecycle is independently identifiable. Firmware dispatch entry at `0x1dcc398` is `{id = 0x49, metadata = 6, handler = 0x1a57f24}`; the official RPC enum names ID 73 (`0x49`) `SET_REGISTRY` (`src/nvidia/inc/kernel/vgpu/rpc_global_enums.h:83`). In that handler:

1. `0x1a57f24` receives and validates the registry RPC buffer.
2. `0x1a57f8e`/`0x1a57f92` sets **global** readiness `0x419b3dc` to 1.
3. It iterates packed entries. The type-1 branch calls the global DWORD cache update at `0x1a58064`/`0x1a58068` (`0x1a57d60`); that helper updates a matching node or allocates a new one.
4. Type-2 input reaches the global binary update `0x1a57e0c`. Both normalized cache formats match the reader already traced.

The matching teardown at `0x1b89e02`–`0x1b89e4a` removes the global list at `0x419b4c0`, frees node payloads and nodes, then clears global readiness at `0x1b89e52`/`0x1b89e56`. This demonstrates a registry import/teardown lifecycle separate from `RmDisableRegistryCaching`.

The official host path explicitly queues `SET_REGISTRY` in early boot before OBJGPU creation (`kgspQueueAsyncInitRpcs_IMPL`, `src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c:3516`–`3546`). The key's per-GPU handler is read later from that imported configuration. Its presence does not retroactively alter how its own input or the SM override keys entered the global table.

**Consequence for the existing override keys:** the examined implementation does not support using `RmDisableRegistryCaching` to force an already imported `RMOverrideSmSpeedSelect` or `RMOverrideSmSpeedSelect1` to refresh from an alternate source. Those keys are still read by `0x1043100` during Graphics ConstructEngine, then saved into their existing presence/value fields. Changing unrelated device-cache flags does not rerun that constructor, update its fields, invalidate those normalized software-key nodes, or suppress an existing type-1 cache hit. An unrelated indirect behavioral effect is not exhaustively ruled out, but there is no affirmative dataflow or source-selection evidence for such a diagnostic experiment.

New receipts: `cache-disable-key.dis`, `registry-import.dis`, and `registry-teardown.dis`. This follow-up remained static and read-only with respect to the firmware and host/device state.

## Follow-up: raw NVLOG fingerprints for the consumer

The two consumer sites have precise raw-record fingerprints in this firmware. Full text decoding is unavailable from the supplied signed image, but the packed record can be recognized and its DWORD extracted without inventing a format string.

Official `libos_log.h:63` onward defines packed metadata as low bits 47:0 metadata VA, bits 55:48 total record words, and bits 63:56 task ID. The same header defines `libosLogMetadata` as filename pointer at offset 0, format pointer at 8, aligned 32-bit line number at 16, argument count at 20, print level at 21, and special type at 22 (24 bytes including padding). Its documentation explicitly says that logging metadata and strings are stripped from the final image. None of the eleven ELF images found in the existing official `.fwimage` has a PT_LOAD covering `0x202971f0` or `0x20297208`; consequently the actual filename, text format, line number, print level, and special-type bytes cannot be read from this artifact.

The firmware's raw emitter supplies stronger information about the on-buffer encoding:

- Emitter `0x1a86372` receives `a0 = number of tokens including metadata`, `a1 = token array`.
- It writes value arguments first, metadata next, and a `rdtime` timestamp last.
- At `0x1a86418`–`0x1a8642c`, it subtracts `0x20000000` from the metadata address before masking to 48 bits. The recorded low 48 bits are therefore **offsets relative to the logging base**, rather than the complete displayed metadata VAs.
- It packs `(a0 + 1)` into bits 55:48: this count includes value arguments, metadata, and timestamp.
- Logging initialization at `0x1aa7a32`–`0x1aa7a38` sets the emitter's task byte `0x419b570` to 3, matching `LIBOS_LOG_TASK_GSP_RM` in the official header.

For an enabled logger, the relevant raw 64-bit word sequences are:

| Site | Value word | Packed metadata word | Final word |
|---|---|---|---|
| `0x14ac456`, metadata VA `0x202971f0` | zero-extended Graphics DWORD `+0xe60` | `0x03030000002971f0` | timestamp |
| `0x14ac498`, metadata VA `0x20297208` | zero-extended Graphics DWORD `+0xe64` | `0x0303000000297208` | timestamp |

Their little-endian metadata bytes are respectively `f0 71 29 00 00 00 03 03` and `08 72 29 00 00 00 03 03`. `a0 = 2` at these call sites denotes one value argument plus metadata; it is **not a severity level**. The `lwu` instructions at `0x14ac438` and `0x14ac47a` establish the zero extension. A zero override will therefore have a preceding eight-byte zero value word.

A valid record from either site proves that the corresponding presence check passed and execution reached the point immediately before the selected HAL writer. It does not prove that the following HAL call completed or that its hardware write occurred. No additional severity test occurs between these presence checks and the emitter calls in the shown instruction path. The emitter itself returns without recording if buffer capacity global `0x419b580` or buffer pointer global `0x419b578` is zero (`0x1a86380`–`0x1a86392`).

Official `liblogdecode.c:1193`–`1206` extracts the packed count/task ID and restores the logging base. Its reverse ring traversal reads timestamp, metadata, then arguments (`:1263`–`1368`) and explicitly handles overwritten/truncated records (`:1293` onward). A raw scanner must respect the v2 header, packed-metadata flag, task ID, put pointer, ring boundaries, and complete record length. A byte-pattern hit in unvalidated data is weaker than a correctly bounded record. These same constraints mean that absence of the fingerprints alone is not proof of nonexecution: recording must have been enabled throughout the relevant interval, that interval must still be retained, and the captured buffers must cover the task and records in question. The stripped print-level byte cannot establish an independent threshold from this artifact.

### Reader diagnostics do not identify a particular absent key

Ordinary successful cache reads in `0x1043100` copy the DWORD and return with no log record. Failed key reads in the Graphics parser simply skip setting that key's fields and proceed; there is no per-key success/failure log at `0x1478778`–`0x14787b6`.

The generic reader does contain these fingerprints, all **zero value arguments**, so each has total record length two words (metadata and timestamp):

| Metadata VA | Packed metadata word | Proven branch condition |
|---|---|---|
| `0x2020de98` | `0x030200000020de98` | Key pointer is null |
| `0x2020deb0` | `0x030200000020deb0` | Output pointer is null |
| `0x2020dec8` | `0x030200000020dec8` | Registry readiness byte is zero; lookup is retried afterward |
| `0x2020dee0` | `0x030200000020dee0` | Cache lookup fell through and GPU `+0x5bb` is set |
| `0x2020def8` | `0x030200000020def8` | Same branch, second diagnostic |
| `0x2020df10` | `0x030200000020df10` | Fallback's inner result equals `-2` |

None carries a key name, key pointer, hash, requested DWORD, or caller PC. Since the reader is shared by many keys, these records alone cannot establish that either specific SM override key was absent. In particular, the readiness diagnostic does not itself establish read failure, and the private meaning of fallback status `-2` is not assigned an unsupported symbolic name here.

`nvlog-fingerprints.json` contains the exact tokens, argument counts, conditions, and call sites for the raw-parser owner. `log-emitter.dis`, `log-init-task3.dis`, and `consumer-log-sites.dis` retain the instruction evidence. This follow-up did not inspect or operate the live device.

## Follow-up: positive consumer records and downstream diagnostics

An independent offline read of the trial's raw files confirms the two consumer records. This check decoded the v2 header, put pointer and ring words directly rather than relying on the other agent's `records.json`. In `raw-overrides-early/0007-50534735.bin`, metadata file offsets 1744 and 1768 (ring counters 208 and 211, with put 213 and 8191 ring words) contain the exact fingerprints above. Their preceding DWORD arguments are `0x0000000088888888` and `0x0000000000000008`. The `raw-overrides-postcompute` capture has the same fingerprint/value matches. Files `0008-50534736.bin` are byte-identical duplicates of their respective `0007` snapshots, not independent extra occurrences. Details and input hashes are retained in `independent-consumer-record-check.json`.

This evidence establishes that the relevant Graphics object contained both values and reached both pre-HAL consumer log sites. The remaining question is downstream execution and hardware effect.

### All ordinary log sites in the selected writer

Trusting the established method bindings, callback `0x14a9350` delegates to `0x1400500`, and resolver `0x13faddc` resolves the direct addresses. The complete callback and resolver contain no logging calls. The selected writer `0x1400500`–`0x14007e4` has exactly two ordinary logging call sites:

| Condition | Metadata VA | Packed token | User arguments | Emitter call |
|---|---|---|---|---|
| Window table exists and unsigned supplied index is at least its count | `0x2023ae30` | `0x030200000023ae30` | None | `0x1400640` |
| Conditional object's predicate returns nonzero | `0x20282320` | `0x0302000000282320` | None | `0x1400724` |

The invalid-window-index branch is from `0x140054a` to `0x140062a`. Its diagnostic/assertion recovery continues into additional logic and may reach the direct store; the record is therefore evidence of a violated window-index invariant, not proof that every possible continuation skipped the write. The callback supplies index zero, so this branch would require a present table with a zero entry count.

Predicate suppression branches at `0x14005d4`, `0x1400626`/`0x1400628`, and `0x140070a` converge on the second diagnostic. It has no selector offset, value, object address, or call-site argument. Since `0x1400500` is used for other writes, a positive occurrence cannot by itself be attributed to either selector; matching temporal context may narrow the inference. This is a pre-write suppression diagnostic, not a readback.

### Silent paths and what cannot be observed here

The established address filter controlled by GPU `+0x498c` remains incapable of suppressing offsets `0x381c`/`0x3820` on the selected resolver path: both pass the first relevant bound and reach the conditional-predicate/write portion. Other addresses can be silently excluded by this shared filter, but that is not the proven behavior for these two inputs.

With no window table, and provided the conditional predicate does not deny the operation, the writer calls the selected resolver at `0x1400688`, aligns its returned address and performs `sw s3, 0(s1)` at **`0x1400692`**. There is no log record at or after that store and no readback. The remaining instructions check the stack canary and return. The stack-canary failure branch calls `0x1a89862`; it is not an ordinary selector-policy diagnostic.

With a valid window table, the path at `0x14005e8` loads the register-access object at window entry `+0x50` and tail-calls its `+0x40` method at `0x1400610`. No ordinary writer record identifies which mapping route was taken. The follow-up below resolves the standard window implementation to `IoAperture` and identifies further access-sanity and register-filter gates; the indirect call alone still does not prove a hardware store.

Thus the selected callback→writer→direct-resolver chain supplies **pre-write consumer records and two error/suppression records, but no positive register-store, value-validation, mirror-acceptance, or readback record**. Absence of the two downstream diagnostics cannot alone prove execution of `0x1400692` or success of a dynamic window write. The distinction between the window and direct paths remains material.

### Conditional object and bounded setter search

Official `generated/g_eng_desc_nvoc.h:872` identifies class `0xd73cf9` as **Jtag**, while `:859` identifies class `0x95ba71` as **OBJFUSE**. This identifies the classes without assigning an unsupported security-policy meaning to their bytes.

The selected Jtag predicate for GB202, `0x1454838`, reads the bit at mapped register `0x1381e4[3]`, inverts it and returns that single bit. It has no logs. The register writer invokes it only when Jtag `+0x108` is nonzero. The constructor's store at `0x19a344a` supplies zero for GB202 and AD102, as already established. Its adjacent chip-group logic can initialize the byte differently for some other chips; those defaults must not be generalized to GB202.

A bounded scan for direct `sb ..., 0x108(...)` in the existing code region found 21 candidate instructions. The validated Jtag write is the constructor store. Inspected alternatives include unrelated object fields, array entries, and diagnostic logger state; none was established as a later Jtag setter. This is not a proof against writes through aliases, adjusted pointers, bulk copies, or other store widths. Consequently the later runtime value of Jtag `+0x108` remains unobserved, and it would be premature to remove the predicate branch from consideration solely from the constructor default.

The other agent reports no occurrences of either downstream diagnostic token in the captured trial buffers. Combined with the positive consumer records this narrows the evidence, but the limitations above remain: the records contain no affirmative post-store acknowledgment, and the concrete mapping route is not logged.

New receipts: `selector-writer-complete.dis`, `jtag-gb202-predicate.dis`, `jtag-constructor.dis`, and the two added records in `nvlog-fingerprints.json`. All work for this follow-up used local existing artifacts; this agent did not access the device or VM.


## Follow-up: resolved IoAperture window, filters, and final stores

The earlier dynamic-window uncertainty can be narrowed substantially. The standard table constructors for both chips install the same concrete `IoAperture` write implementation. The final store remains unacknowledged in NVLOG, and a dynamically registered filter is an additional possible route that cannot be eliminated from missing logs.

### Concrete binding and the initialization difference

A restricted synthetic traversal starting after the OBJFUSE creator's ancestry discovery at `0x19a0816`, with its constructor canary state initialized, reaches the normal return at `0x19a0b34` for both established chip indices. It preserves these final assignments:

| Chip | OBJFUSE `+0x268` assignment | Method |
|---|---|---|
| GB202, 69 | `0x19a0df4` | `0x1406098` |
| AD102, 52 | `0x19a18a4` | `0x1404d00` |

The traversal is assignment/branch interpretation, not firmware execution; `aperture-binding-receipts.json` records its scope. GB202 method `0x1406098` supplies OBJFUSE `+0x2e4` (count), `+0x2e8` (table), and `+0x2f0` to helper `0x1b03974`. Its first call selects device-info type `0x22` and span `0x6000`; the second selects type `0x33` and span `0x1000` for a separate table. Helper `0x1b03974` scans the device-info table and builds `0x88`-byte entries; no matches clears count/table. AD102 method `0x1404d00` allocates one `0x88`-byte entry and obtains its offset/span from the selected `+0x270` callback. It then uses the same entry creator. This is a concrete initialization difference; it does not establish differing selector values or write semantics.

Both methods call creator `0x19af83c`, which installs metadata `0x1dc0458`. Its class descriptor at `0x1dc0708` has size `0x88` and class ID `0x40549c`, exactly the official `IoAperture` class (`generated/g_gpu_access_nvoc.h:480`). Creator instructions `0x19af8a6`–`0x19af8cc` set entry `+0x50` to its embedded `RegisterAperture` at `+0x38`, and install interface metadata `0x1dc0488` there. Thus:

1. `0x1400610` calls interface metadata `+0x40`, whose qword at `0x1dc04c8` is `0x199b62c`.
2. Thunk `0x199b62c` subtracts `0x38` from `this`, loads the root metadata, and calls its `+0xb0` entry.
3. Qword `0x1dc0508 = 0x1dc0458 + 0xb0` is `0x1434648`.
4. `0x1434648` fixes width to 32 bits and tail-calls the shared writer `0x14343c8`.

The metadata layout and method sequence agree with official `IoAperture` and `RegisterAperture` declarations and generated thunks. The copied aperture fields are GPU `+0x60`, device index `+0x68`, instance `+0x6c`, mapping pointer `+0x70`, mapping start address `+0x78`, and base address `+0x7c`.

### Further runtime control flow

The shared writer `0x14343c8` calculates `regAddr = aperture.baseAddress + suppliedOffset` and the mapped offset `regAddr - aperture.mappingStartAddr`. For the fixed width-32 route:

- GPU byte `+0x5d3` selects whether to skip the access-sanity/filter block. The matching official source condition is the Tegra SoC display property (`gpu_access.c:329`); this report relies on the actual firmware byte/branches rather than assuming host and GSP object offsets are interchangeable.
- If that byte is zero, call `0x1b3a33c` at `0x1434470` must return zero. Any nonzero return exits through `0x1434476` before the filter and store. The helper's only shown failure is `0x11`, accompanied by metadata `0x202169b8`.
- After a successful sanity check, `0x1b39f88` at `0x1434498` processes the mapping's register-filter list. If its accumulated flags have bit `0x2`, `0x14344a2` exits without the base store. This is `REGISTER_FILTER_FLAGS_WRITE`, whose official contract says the callback is expected to perform the write (`g_gpu_access_nvoc.h:86`–`97`). The flag is not by itself evidence of a denied operation.
- Otherwise the width-32 branch reaches `0x1434506`. A nonzero GPU byte `+0x651` logs/asserts, but its recovery can still continue. At `0x143450c` it loads `mapping->gpuNvAddr`, adds the aligned mapped offset, then performs **`sw s5, 0(a5)` at `0x1434518`**. No readback follows.

The access-sanity helper's concrete success predicate is useful without guessing private field names. Let `G` be GPU, `P = *(u64 *)(G+0x1fe0)`, and `h = P ? *(u8 *)(P+0x100) : 0`. It returns zero if any of these conditions hold:

- `(*(u64 *)(G+0x5b8) & 0x00ffff00) != 0` **and** `(*(u32 *)(G+0x64cc) & ~2) == 1`;
- byte `G+0x615` is nonzero;
- `h` or byte `G+0x5fb` is nonzero;
- byte `G+0x5bc` is nonzero.

Otherwise it emits the access-sanity diagnostic and returns `0x11`. The official source's related helper concerns safe register access during power-state transitions (`gpu_access.c:1505`–`1595`), but its open-host implementation is not byte-for-byte identical to this GSP build. No synthetic values are substituted for the tested GPU's unobserved runtime fields.

### Register filter semantics and remaining dynamic boundary

`0x1b39f88` structurally matches `_gpuHandleWriteRegisterFilter` (`gpu_access.c:1114` onward). It obtains a device mapping through `0x14348dc`; an absent mapping, empty filter list, or lockless-ISR thread flag can return without adding flags. **Those returns do not suppress the base write**: flags started at zero. A matching entry has matching device index and instance and includes `regAddr` within an inclusive start/end range. Entries marked invalid (`flags & 4`) are skipped. The callback, when nonnull, is called at `0x1b3a054` with GPU, entry parameter, `regAddr`, value, width 32, and accumulated flags. Entry flags are ORed into the result at `0x1b3a05a`–`0x1b3a062`.

There is no ordinary wrapper log when a filter matches or sets `WRITE`. The runtime filter list and callback identity are not captured by the consumer records and have not been resolved to a selector-specific installed entry. Therefore no claim is made that a filter definitely suppressed, redirected, or accepted either write. Equally, missing wrapper diagnostics cannot eliminate the filter route. Arbitrary dynamically installed callback bodies are outside this bounded static fingerprint set.

### Complete bounded downstream NVLOG fingerprint set

These add to the two direct-writer diagnostics above. All counts and packed words are derived from the actual call setup and emitter, not from absent metadata text:

| Branch | Metadata VA | Packed token | Value arguments | Emitter call |
|---|---|---|---|---|
| Window access-sanity failure, then return `0x11` | `0x202169b8` | `0x03020000002169b8` | None | `0x1b3a3dc` |
| Register-filter helper cannot resolve device mapping | `0x20346f70` | `0x0302000000346f70` | None | `0x1b3a0da` |
| Device-mapping index/instance invariant failure | `0x20287a28` | `0x0303000000287a28` | Unsigned device index | `0x1434978` or `0x1434998` |
| Width-32 mapped-store assertion, GPU `+0x651` set | `0x20213508` | `0x0302000000213508` | None | `0x14345aa` |

The last two assertion families and missing-mapping diagnostic can recover and reach a store; they must not be treated as guaranteed write-denial acknowledgments. Metadata and print-level bytes remain stripped, and each generic record can arise from unrelated register accesses. The fixed32-bit thunk cannot take the shared writer's width-8 or width-16 diagnostic branches, so their tokens are not relevant to these selectors.

The two concrete store instructions are now established: `0x1400692` for the no-window direct-resolver path, and `0x1434518` for the standard window path after its checks/filter processing. **Neither has a positive store or readback log.** The consumer record is a pre-HAL attempt; the downstream records describe particular failures/assertions. No NVLOG token in this bounded chain confirms hardware acceptance, retained register contents, mirror acceptance, or Tensor throughput effect.

New receipts: `aperture-binding-receipts.json`, `aperture-metadata-qwords.txt`, `gb202-aperture-init.dis`, `ad102-aperture-init.dis`, `aperture-table-builder.dis`, `aperture-creator.dis`, `aperture-write-thunk.dis`, `aperture-shared-writer.dis`, `aperture-access-sanity.dis`, `aperture-register-filter.dis`, `aperture-device-mapping.dis`; four new records in `nvlog-fingerprints.json`. No live machine or device was accessed.


## Follow-up: actual GB202 FUSE base is discovered, not fixed by the legacy resolver

The previous direct-resolver result `0x820000 + offset` does **not** establish the runtime address when a GB202 window table exists. The standard GB202 table initializer is data-driven. Until the actual type-`0x22` entry is observed, a read at `0x82381c` cannot be assumed to address the register written by the normal window path.

The exact construction dataflow is:

1. `0x1b039de`–`0x1b039e2` ensures the GPU device-info table is constructed. The table pointer is GPU `+0x3de0`, count `+0x3de8`, and internal entry stride `0x34`.
2. At `0x1b03a36`–`0x1b03a3a`, entry `+8` must match requested type `0x22`. Entry `+4` is the instance ID; values above five take an assertion/error path.
3. The **base value comes directly from entry `+0x10`**, loaded at `0x1b03a56` and saved into a per-instance array at `0x1b03a6e`. The accompanying per-instance presence byte is set at `0x1b03a88`.
4. The second loop visits that presence array in increasing instance order (`0x1b03afc`–`0x1b03b0c`). For each present instance it loads the saved base into `a4` at `0x1b03b08`, writes it as the constructor's offset argument at stack `+8` (`0x1b03b2c`), and passes span `0x6000` at stack `+0x10` (`0x1b03b30`). The physical output entry index starts at zero and increments only when an aperture is created.
5. Creator `0x19af83c` restores that offset at `0x19af862` and forwards it in `a7` at `0x19af8ec` to body `0x1434228`. The body copies the parent's base address and then adds the supplied offset (`0x14342cc`, `0x14342da`–`0x14342de`).

Therefore the consumer's **window index zero selects the lowest present instance ID**, rather than blindly selecting a device-info entry whose instance ID is zero. Under the normal unique-instance invariant, its aperture base is that selected type-`0x22` entry's `devicePriBase`. If malformed duplicate instances existed, the per-instance saved base would be overwritten by the last matching table entry; this is not an assumed hardware condition.

### The parent does not add the legacy FUSE base

The parent supplied by the builder is `*(IoAperture **)(GPU+0x19d8)` (`0x1b03b20`), the GPU's index-zero register aperture. Its creation is visible at `0x1a95142`–`0x1a95202`: the constructor destination starts at GPU `+0x19d8`; parent is null; GPU is supplied; instance, mapping start and offset are zero. The non-SoC branch at `0x1a97956` sets the maximum device index to zero and rejoins this same construction block. This agrees with official `_gpuInitIOAperture` (`gpu_access.c:757`–`777`). The root aperture consequently contributes no `0x820000` offset.

For a standard successfully constructed window with selected base **B**, the ordinary register offset is thus:

- selector zero: **B + `0x381c`**;
- selector one: **B + `0x3820`**;
- relative location `0x3804`: **B + `0x3804`**.

The final mapped store still has the access-sanity/filter qualifications described above. This address formula is about routing and does not prove the write occurs or sticks.

### A documented read-only API exposes the same base field

Official control `NV2080_CTRL_CMD_INTERNAL_GET_DEVICE_INFO_TABLE = 0x20800a40` is documented to parse `DEVICE_INFO2_TABLE` on the physical side and return it to the kernel (`ctrl2080internal.h:742`–`770`). The parameter size is `0x6004` (24580): a U32 count followed by up to 512 entries of 48 bytes. Each public entry consists of twelve U32s: faultId, instanceId, typeEnum, resetId, **devicePriBase**, isEngine, rlEngId, runlistPriBase, groupId, ginTargetId, deviceBroadcastPriBase, groupLocalInstanceId.

This is tied directly to the examined GSP build: export descriptor at `0x1c001f8` names handler `0x1442f28`; its method/size qword at `0x1c00208` is `0x0000600420800a40`. Handler `0x1442f28` loads the same GPU table pointer/count. It copies internal entry `+0x10` at `0x1442faa` to the returned entry's `devicePriBase` at `0x1442fd8`. The internal private stride is 52 bytes; the exported stride is 48 and skips the private field at internal `+0x20`. A decoder must use the public 48-byte ABI, not the internal stride.

The official host `gpuConstructDeviceInfoTable_FWCLIENT` (`gpu_gspclient.c:208`–`265`) requests this control through its physical RM API and copies these public fields into its own device table. A caller may still encounter the control's normal privilege/context restrictions; no unsupported direct interface is assumed.

### Raw read-only table alternative from official GB202 definitions

Existing official `gpu-admin-tools` includes GB202 register definitions and the exact chained-row parser in `gpu/units/top.py:66`–`94`:

- `NV_PTOP_DEVICE_INFO_CFG` is `0x224fc`; `numRows = (value >> 20) & 0xfff`.
- `NV_PTOP_DEVICE_INFO2(i)` is `0x22800 + 4*i`, for `i < numRows`. The published GB202 initialization value is 152 rows; the runtime count should govern.
- Row bit 31 indicates continuation. Consecutive rows are concatenated in increasing-order 32-bit chunks until continuation clears. Leading empty rows are skipped.
- From a complete entry, `typeEnum = (entry >> 24) & 0x7f`, `instanceId = (entry >> 16) & 0xff`, and `devicePriBase = ((entry >> 40) & 0x3ffff) << 8`.

Type `0x22` is obfuscated in the public GB202 symbolic enum, but its use by the selected OBJFUSE constructor is independently established above. The raw parser and exported API are suitable ways to observe the actual base without assuming relocation. No read/write of the live GPU was performed by this agent. Runtime table results, when supplied by the device owner, can resolve whether B equals `0x820000`.

Receipts: `device-info-api-handler.dis`, `aperture-field-constructor.dis`, `gpu-parent-aperture-init.dis`, `gpu-parent-aperture-nonsoc.dis`, plus the existing table-builder and creator disassembly.


## Runtime follow-up: aperture address uncertainty resolved

The device owner subsequently captured the PTOP table. Independent decoding by the firmware-audit agent found one type-`0x22` instance, instance 0, at base `0x820000`. Its rows 102–103 are `0xa2000000`, `0x008200ff`. The one type-`0x33` instance has base `0x1000`. Thus the normal window route and legacy resolver address the same `0x82381c`/`0x823820` locations on this captured GPU. This is a runtime table observation, not a generally hardcoded GB202 guarantee. Source captures and independent verification are owned by the other agent at `work/firmware-config-audit/fsp-state-report/device-info.md` and `device-info-capture-verification.json`.

## Follow-up: proposed global-enable and privilege-mask labels are not established

The labels **FUSE_EN_SW_OVERRIDE** for relative `+0x40`, **FUSE_FEAT_OVR_DIS** for `+0x3f0`, and **FEAT_OVR_PLM** for `+0x3804` were not found in the existing official 580.95.05 open-source headers, its source, or the official gpu-admin-tools tree. They also do not appear as strings in this signed GSP image. The existing main-tree GB202 `dev_fuse_zb.h` publishes GSP/SEC2 firmware-version fuse definitions but does not define these three locations. Labels appearing in previous local experiment scripts or captured JSON are not independent register-specification evidence.

Consequently this audit cannot confirm those names, their bitfields, reset values, privilege-level rules, or whether writing one would enable a later software override. A zero read at either of the first two addresses is currently only a value at a known relative location; `0x80842bcf` at `+0x3804` is not sufficient to decode or certify a privilege mask. No modification to these locations is proposed.

### Normal construction does not contain the hypothesized enable write

OBJFUSE metadata `0x1c5bce8` embeds its OBJENGSTATE base metadata. The first inherited engine method is thunk `0x19998a8`, which subtracts 8 from the base pointer and tail-calls root metadata `+0xb8`. That qword is `0x14046ac`, proving the FUSE **ConstructEngine** implementation.

`0x14046ac` reads `RMRunFub` and `RMFubUseCaseMask`, sets the corresponding software state when appropriate, then invokes the chip-selected OBJFUSE `+0x268` method at `0x1404726` or `0x1404762`. For GB202 this is `0x1406098`, the aperture-table initializer already resolved above. The examined constructor and selected initializer do not issue register writes to relative `+0x40`, `+0x3f0`, or `+0x3804`. The initializer constructs the type-`0x22` and type-`0x33` aperture tables. The selector callback `0x14a9350` separately issues only the two proven selector writes, `+0x381c` and `+0x3820`.

The region `0x13f9d54` through `0x1406a54`, covering the adjacent FUSE method implementations and their selected GB202/AD102 bindings, was disassembled for a bounded check. No fixed relative `+0x40` or `+0x3f0` register-read/write call was identified. The textual occurrences of `0x40` are mainly stack slots, virtual-method slots or masks; occurrences of `0x3f0` include software-object fields. Generic read/write methods accept caller-supplied offsets, so this bounded result does not prove that no other caller can ever access those locations.

A nearby unselected descriptor getter at `0x13fccb8` returns relative offset **`0x3c04`**, zero, and an all-ones mask through its output pointers. This is neither `0x3804` nor evidence of a GB202 privilege-mask specification. It is included to avoid conflating a nearby constant with the proposed label.

**Practical conclusion:** the static evidence establishes no software step setting a global enable in the normal FUSE constructor or selector callback, but it also establishes no requirement for such a step. The hypothesis that a zero at `+0x40` caused the ineffective override remains unproven. Hardware register semantics cannot be inferred from a familiar name reused in earlier experimental scripts.

Receipts: `fuse-construct-engine.dis`, `fuse-construct-thunk.dis`, `fuse-selected-methods.json`, and `fuse-method-region.dis`. These are bounded local disassembly/metadata checks, with no firmware execution or device write.


## Independent check of the held-client trial

The later trial in `work/rtx5090-unlock/fuse-gsp-override-trial-1/overrides` retains identical RM buffer bytes before and after compute, SHA-256 `dbec461d73d968f9c6aae5b25801e411df87e6915e9f0da281aac900d488e828`. An independent direct ring decode finds the two consumer tokens at counters 208/211 with arguments `0x88888888` and `8`, timestamps `1912455202737760` and `1912455202750304`. Both captures retain those exact records.

Independent unpacking of the saved request/response hex, using official `NV2080_CTRL_GPU_REG_OP` layout, confirms all ten operations are `READ_32` / `GLOBAL` (opcode/type zero), and all response status bytes are zero. The five values are unchanged between stages: `0x820040=0`, `0x8203f0=0`, `0x823804=0x80842bcf`, `0x82381c=0x73776045`, `0x823820=0x5007`. This is a stronger same-initialization observation; it does not create a positive store acknowledgment or supply missing register semantics. Receipt: `held-client-trial-independent-check.json`.


## Follow-up: `RmAssertOnPostedRegAccessErrors` is an assertion policy, not an error-capture enable

The string at `0x1e50d50` is read by `0x15937d4` through `0x1043100` at `0x159380c` into object `+0x1dc`; a failed read writes zero (`0x1593814`). The object is `PrivRing`, class `0x4c57c4`, established by metadata `0x1c56c30` and class descriptor `0x1c5c548`. No matching source definition is exposed by the existing open drivers, whose `RMCFG_MODULE_PRIV_RING` is disabled.

The GB202 constructor's bounded HAL assignment sequence selects method `+0x1d0 = 0x1590c70`. That method tests bits of the stored DWORD against numeric error-code classes and emits assertion diagnostics. It does not enable the syndrome capture hardware, select a write privilege, or change the selector write path. The option was not changed during this analysis.

For that selected method, the following policy-bit conditions are visible (numeric error codes are deliberately not assigned unsupported names): bit0 codes `0x11`–`0x14`; bit1 code `0x15`; bit2 codes `0x30`–`0x37`; bit3 codes `0x70`–`0x7f`; bit4 codes `0x2d`–`0x2f`; bit5 code `0x16`. This is assertion-policy evidence, not a declaration that any such code denotes privilege failure on GB202.

### Concrete firmware status paths and effects

The selected PrivRing routines directly read interrupt/status locations `0x120058` and `0x12005c`. The selected error walker `0x1598024` invokes `0x1597948` and separately checks `0x120058` bit10. Its secondary block reads `0x123120` and `0x123128`, and conditionally `0x123124`. The syndrome extraction includes type bits21:20, a six-bit code in bits29:24, and low six bits. These numeric fields follow from the instructions, while their full public names and error enum meanings are not provided by existing GB202 headers.

The interrupt service path at `0x1596c60` checks `0x120058` bit3 and calls `0x15965f8`. After collecting state and invoking the selected handler, `0x15965f8` explicitly modifies `0x12004c`: it clears low six bits and sets value2 (`0x159669e`–`0x15966ac`), then polls those bits for zero. This proves a separate state-changing command is used in the firmware's handling cycle. It does not, by itself, certify all related reads as non-clearing.

No authoritative GB202 definition for `0x120058`, `0x123120`, `0x123124`, or `0x123128` was found in the existing source/header/tool trees. A numerically identical `0x120058` in an NVSwitch header has a different register context and is not treated as proof. Public RISC-V `PRIV_ERR_STAT/INFO/ADDR` definitions are another block and have not been shown to be the selected PrivRing capture path. Therefore this report does not recommend adding a raw before/after register batch whose read-clear behavior is unknown, and it does not infer W1C semantics from the firmware's command write.

### Existing raw logs offer non-MMIO evidence

The system error walker has ordinary record metadata `0x202b4788` with five arguments, packed token `0x03070000002b4788`. The arguments include the raw address latch and syndrome word. Its decoded-field companion at `0x202b47a0` has four arguments, packed token `0x03060000002b47a0`: `[0, (syndrome >> 24) & 0x3f, (syndrome >> 20) & 3, syndrome & 0x3f]`.

A new retained record containing an exact selector address, within the same controlled write interval, could provide positive evidence of an access error associated with that address. It would still require a verified error-code definition to classify it specifically as a privilege failure. Existing stock/override boot rings already contain these records for address `0x137200`; those predate the direct selector trials and cannot be attributed to them. The device owner confirmed that limitation. Missing records also cannot establish absence of an error without retained interval and logging coverage.

This analysis used only local official artifacts and did not enable the assertion option or access hardware.


The asynchronous interrupt handler can collect and clear errors between a proposed before/after sample. Therefore even a future confirmed non-destructive status read returning zero would not rule out an intervening rejected write. The raw-log approach likewise needs a retained interval covering the operation. The field-reporting helper `0x1af30ac` reads a corresponding data-latch register chosen by GPU getters; it does not itself clear the latch in the examined body. Clearing in the broader interrupt path remains explicit and separate.

Posted-error receipts: `privring-constructor.dis`, `posted-error-key-reader.dis`, `posted-error-assert-policy.dis`, `posted-error-syndrome-walker.dis`, `posted-error-secondary-walker.dis`, and `posted-error-interrupt-service.dis`.
