# Static libcuda check: CEC0 throttle and performance settings

**No ordinary CEC0 `THROTTLE_SM` default programming was established by this static audit. No value of 0 or 1 can be assigned as the NVIDIA driver default from these results.** The adjacent `ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT` check likewise recovered no verified emitter or default.

This result excludes the examined byte/instruction candidates. It is not a proof that the full driver never constructs or emits either method, and it says nothing by itself about the observed Tensor throughput limit.

## Artifact

- File: libcuda.so.580.95.05 (source: `oct18/work/gr-issue-controls/proprietary-defaults/libcuda.so.580.95.05`; not bundled here)
- Size: 96,276,264 bytes.
- SHA-256: `f27223c58d4c0d2ead3c2d747eb30a530c449f89c42e16b23e9bef04f3e6dc2e` (locally recomputed after the transfer-complete notification).
- ELF: 64-bit, little-endian, x86-64 shared object, stripped.
- GNU build ID: `b21cc51b8b73433abb27468d0d2ed55a0135ee44`.
- Host `.text`: virtual address `0x166f00`, size `0xf80d64`. `.rodata`: address `0x10e8000`, size `0x48383d8`.

The binary was read and disassembled locally. It was not loaded, executed, changed, or sent to a VM.

## THROTTLE_SM candidate results

The primary packet format and CEC0 method definitions are linked in [audit-plan.md](audit-plan.md). Raw values were treated as candidates until instruction or embedded-object context was established.

1. **Raw little-endian `0x000007fc`: 130 occurrences.** Fifteen lie in host `.text`; all 115 `.rodata` occurrences lie inside validated embedded ELF objects with `e_machine = 190` (CUDA). Their actual embedded sections include relocation tables, symbol tables, debug-frame relocations, and GPU instruction text. They are not host method-initialization tables simply because their enclosing outer section is `.rodata`.
2. **The 15 host `.text` matches do not establish method emission.** At virtual addresses `0x30fce1`, `0x30fe61`, `0xffbc61`, and `0xffc5d1`, `0x7fc` is an RM control parameter size, adjacent to the control IDs `0x2080123c`/`0x2080123d`, not a method address. Other matches are object/array offsets, arithmetic, or a coincidental branch displacement. Representative instruction decodes are retained in [throttle-text-literals.disasm.txt](throttle-text-literals.disasm.txt). Nearest exported symbol labels in a stripped binary were not treated as true internal function names.
3. **No exact `0x07fc`-starting INCR, NONINCR, or ONEINC header with count 1–8 was found for subchannels 0–7.** No immediate-data value-1 header was found. The only immediate-data value-0-shaped constant was `0x800001ff`, occurring 54 times: 48 host-code matches cross the end of a `0x1ffff` mask and the next x86 `cmp` opcode; six are in embedded CUDA ELFs. They do not identify 54 GPU commands.
4. **Broader header-window scan:** all decoded host instruction constants were checked for INCR headers whose ranges include `0x07fc`, using counts 1–128, plus NONINCR/ONEINC forms and immediate values 0/1. The 63 resulting numeric candidates are in the `0x208001xx` RM-control-ID family, passed as control arguments. Examples resolve to public RM controls such as `GPU_GET_ACTIVE_PARTITION_IDS`, `GPU_GET_COMPUTE_POLICY_CONFIG`, `GPU_GET_COMPUTE_PROFILES`, and `GET_GPU_FABRIC_PROBE_INFO`; the packet interpretation is not supported by their call context. See [constructed-packet-candidates.json](constructed-packet-candidates.json).
5. **Compact-table check:** no raw 16-bit little-endian `0x07fc` occurrence was found in the outer `.rodata`, `.data.rel.ro`, or `.data` after excluding validated embedded CUDA ELF ranges. The normalized address `0x01ff` is common in masks, relative tables, and compiler data, so its presence is not evidence of a method. Inspected `mov esi, 0x1ff` paths call a general property/enum lookup or generic control handling, without a demonstrated push-buffer store. Examples are retained in [throttle-word-address-candidates.disasm.txt](throttle-word-address-candidates.disasm.txt).

The underlying [candidate inventory](throttle-candidate-inventory.json), [embedded-ELF classification](throttle-embedded-elf-classification.json), and complete host CPU disassembly (source: `oct18/work/gr-issue-controls/proprietary-defaults/libcuda.text.disasm.txt`; not bundled here) are saved for review. The complete disassembly is approximately 152 MB; its existence does not imply every internal path was reconstructed.

## Matching-class evidence and adjacent method

CEC0 is actually present in this binary's class dispatch. A load from `[rdi + 0xd70]` is compared with CDC0 and then CEC0, with the CEC0 comparison at `0x1d8f6c` branching to `0x1d9e08`. A second CEC0 branch at `0x1f28b8` reaches `0x1f2a76`, where the observed packets are MME instruction-RAM programming. These facts help identify class-specific code, but do not identify a throttle default.

The independently inspected `0x12a8` performance-settings candidates have the same evidence limit: two host-code occurrences are ordinary object-offset accesses and all 80 `.rodata` occurrences are in embedded CUDA ELF objects. No verified performance-settings emitter, default, or dependency on `THROTTLE_SM` was recovered. Exact addresses and the CEC0 dispatch details are in [perf-settings-notes.md](perf-settings-notes.md).

## Boundary of the conclusion

The audit found neither an ordinary constant `THROTTLE_SM = 0/1` initialization nor an evidence-backed reason to submit `ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT` with it. Dynamic construction, larger or indirect table-driven sequences, another driver dependency, and firmware-provided context initialization remain outside what these candidates prove. Neither missing literals nor false-positive elimination establishes the golden-context default. No byte sequence was promoted to a behavioral claim without instruction/table and class context.
