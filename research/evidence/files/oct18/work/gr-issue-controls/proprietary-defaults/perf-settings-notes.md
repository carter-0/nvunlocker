# libcuda 580.95.05: bounded ACTIVATE_PERF_SETTINGS static check

Input: `libcuda.so.580.95.05`, 96,276,264 bytes. SHA-256 independently verified as
`f27223c58d4c0d2ead3c2d747eb30a530c449f89c42e16b23e9bef04f3e6dc2e`.
ELF x86-64, stripped, build ID `b21cc51b8b73433abb27468d0d2ed55a0135ee44`.
Only file reads and static disassembly were performed. No execution, loading,
hardware access, or modifications to the library.

## Result

This check did not identify a verified host instruction or table that emits
`ACTIVATE_PERF_SETTINGS_FOR_COMPUTE_CONTEXT` (byte method 0x12a8, method word
0x4aa), and did not recover an ALL=0/1 default for CEC0. It therefore provides no
evidence that the method is required for THROTTLE_SM or changes Tensor math rate.
The negative is limited to the direct constants and candidate paths checked;
it is not proof that the driver never constructs the method dynamically or
includes it within a longer incrementing packet.

## Exact byte candidates and disassembly

The host ELF sections are .text [0x166f00,0x10e7c64), .rodata
[0x10e8000,0x59203d8), .eh_frame_hdr [0x59203d8,0x596569c), and
.eh_frame [0x59656a0,0x5a92b20). File offsets equal virtual addresses in these
sections. Counts below refer to unaligned little-endian dword byte searches,
not identified instructions.

| Dword | .text | .rodata | .eh_frame |
|---|---:|---:|---:|
| 0x12a8 | 2 | 80 | 0 |
| 0x4aa | 92 | 124 | 11 |

All 80 raw 0x12a8 hits in .rodata and all 124 raw 0x4aa hits in .rodata are
contained in validated embedded EM_CUDA (machine 190) ELF images. Container
extents were calculated from each ELF section header and non-NOBITS section's
file offset and size. They are not evidence of a host pushbuffer method table.
The other 11 non-text 0x4aa hits are unwind data.

The two 0x12a8 host-text matches are displacements in ordinary object memory
accesses, with neighboring accesses stepping through 0x12c0, 0x12b8, 0x12b0,
0x12a8, 0x12a0, etc.:

```text
0x3d79b1  movq 0x57f72b0(%rip), %rdx  # 0x5bcec68
0x3d79b8  movq %rdx, 0x12a8(%r12)
0x3d79c0  movq 0x12a8(%rbx), %rdx
0x3d79c7  movq %rdx, 0x57f729a(%rip)  # 0x5bcec68
```

Two actual immediate 0x4aa setters are:

```text
0x595d70  movq 0x10(%rdi), %rdi
0x595d74  movl $0x4aa, %edx
0x595d79  movl $0xd9, %esi
0x595d7e  jmp 0xa58150

0x59aa80  movq %rsi, %rdi
0x59aa83  movl $0x4aa, %edx
0x59aa88  movl $0xd9, %esi
0x59aa8d  jmp 0xa58150
```

The callee 0xa58150 selects by the 16-bit field at object+0xc using a jump table
at 0x586a658, then selects on the key in ESI. The many actual compare-immediate
0x4aa occurrences follow queries with the same key 0xd9, for example:

```text
0x5f064d  movl $0xd9, %esi
0x5f0652  movq %rbx, %rdi
0x5f0655  callq 0xf88ab0
0x5f065a  cmpl $0x4aa, %eax
```

0xf88ab0 checks via 0xa734a0 and either returns 0xffffffff or tail-calls
0xa655f0 with the key. These observed key/value dispatch paths are not a
verified channel emitter for method word 0x4aa. Their high-level identities
were not recovered; numeric equality alone must not turn them into evidence
of performance activation.

For every subchannel 0..7, byte searches found no exact INCR count=1 or
NONINCR count=1 header for method word 0x4aa and no IMMD header with value 0/1.
A wider raw scan of packet-shaped bit patterns with count/immediate <=32
found only 0x400004aa at file offset 0x59b011d, inside .eh_frame. Such raw scans
alone do not validate packets or exclude dynamically generated packets.

## CEC0 dispatch context: verified, separate from performance activation

At 0x1d8f40 the code loads EAX from object+0xd70, compares it with CDC0 at
0x1d8f61, then with CEC0 at 0x1d8f6c. The latter branch jumps to 0x1d9e08,
which assigns a collection of function pointers into the object, including
0x1d79e0 at +0x64c0 and a pair containing 0x1fc020/0x1f1910 at +0x6528.
This is concrete class-dependent dispatch, not evidence of the performance
method's behavior.

A distinct path at 0x1f28ab loads the same +0xd70 field and compares CDC0/CEC0.
CEC0 branches from 0x1f28b8 to 0x1f2a76. After flag tests and a call to
0x25e0f0, the path writes 0x600f2046 at 0x1f2aac and copies 0x3c bytes from
0x1181000; it also prepares 0x60182046 at 0x1f2ade and a 0x60-byte copy from
0x1180fa0. These headers select method word 0x46 (byte 0x118, MME instruction
RAM), not word 0x4aa. This path cannot establish ALL=0/1 for ACTIVATE_PERF.

## Reproduction

Tool: `/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/llvm-objdump`.
Disassemble with `-d --no-show-raw-insn`; use `--start-address` and
`--stop-address` around the VAs above. The normal symbol labels emitted by
objdump are merely nearest exported symbols in this stripped binary; labels
such as `cudbgMain+...` were not taken as recovered function identities.

Header semantics were supplied by the separately audited official
`classes/compute/clcec0.h` (ACTIVATE_PERF at lines 576-579; MME instruction RAM
at 0x0118) and the A06F packet format. No link between performance activation
and a Tensor/FP32 rate restriction was established.
