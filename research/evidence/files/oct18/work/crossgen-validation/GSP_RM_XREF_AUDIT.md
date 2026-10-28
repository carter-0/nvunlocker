# GSP-RM container and `RMOverrideSmSpeedSelect{,1}` cross-reference audit

This is a static, read-only audit of the NVIDIA 580.95.05 GSP-RM image.  No
GPU or remote host was accessed.  Addresses below are RISC-V virtual addresses
inside the relevant embedded executable, rather than offsets in the installed
firmware file.

## Image layers

There are three distinct layouts which are easy to conflate:

1. `gsp_ga10x.bin` is an ELF64 **outer container**.  The open RM validates
   `.fwversion`, locates `.fwimage`, selects a chip-family
   `.fwsignature_<family>`, and reads `.note.gnu.build-id`.  It does not execute
   the outer ELF.  See `kernel_gsp.c:4456-4624` and the section-name constants
   in `generated/g_kernel_gsp_nvoc.h:266-273`.
2. `.fwimage` is the flat, self-bootstrapping LibOS payload.  It starts with
   RV64 instructions rather than an ELF header and contains multiple
   page-aligned embedded RV64 ELF executables.  The open RM copies the bytes
   unchanged into radix-3-backed memory (`kernel_gsp.c:4609-4611,
   4639-4787`).
3. `GspFwWprMeta` describes the **runtime** WPR/heap/bootloader placement.  It
   is built by CPU-RM and DMA'd to the GPU.  It is not an on-disk container to
   strip before disassembly.  The official layout and
   `sysmemAddrOfRadix3Elf`/`sizeOfRadix3Elf` fields are in
   `gsp_fw_wpr_meta.h:29-120`.

The official firmware mapping also matters: `nv-firmware.h:88-104` maps
GA10X, AD10X, GH100, GB10X and GB20X to `gsp_ga10x`; NVIDIA's firmware
extractor creates AD102, GH100, GB100, and GB202 symlinks to the GA102 GSP-RM
image (`nouveau/extract-firmware-nouveau.py:590-596`).  Thus an Ada-versus-
Blackwell comparison must follow the same common application image into the
chip-dispatched handler.  Searching separate `gsp_ad10x` or `gsp_gb20x`
application files would be a dead end for this release.

## Exact 580.95.05 findings

Audited raw `.fwimage`:

```text
outer   gsp_ga10x.bin
outer sha256
        52abaead5897d71407dd552b60f469f44da6aef6f9fe6c61b92d6b5e8c30d3ee
size    74,792,960 bytes
sha256  2500975fcad0e14da3397b56273cf9aa8bb6165ef31a328462e281c6f231328c
```

It was extracted with LLVM `objcopy --dump-section .fwimage=...` from the
official 580.95.05 `firmware/gsp_ga10x.bin` above.

The keys occur once each.  Both are in the 16 MiB embedded RM executable at
`.fwimage+0x1a0000`.  This inner ELF has valid program headers and stale
section-table fields.  Its two load segments are:

```text
PT_LOAD R-X  file 0x000000..0xe63fff -> VA 0x01000000..0x01e63fff
PT_LOAD RW-  file 0xe64000..0xffffff -> VA 0x04000000..0x0419bfff
```

Always map a file offset through its containing `PT_LOAD`.  Do not add the
ELF's first virtual address blindly and do not trust its section headers.

| Item | `.fwimage` offset | Inner-ELF offset | RISC-V VA | Direct code xref |
|---|---:|---:|---:|---:|
| `RMOverrideSmSpeedSelect` | `0xfe4248` | `0xe44248` | `0x01e44248` | `0x01478766` |
| `RMOverrideSmSpeedSelect1` | `0xfe4260` | `0xe44260` | `0x01e44260` | `0x01478792` |

The exact address-materialization pairs are:

```asm
01478762  addi  a2,s0,-0x90          # output DWORD
01478766  auipc a1,0x9cc
0147876a  addi  a1,a1,-0x51e         # a1 = 0x01e44248, key 0
0147876e  c.mv  a0,s1
01478770  auipc ra,0xffbcb
01478774  jalr  ra,ra,-0x670          # target 0x01043100

0147878e  addi  a2,s0,-0x90          # output DWORD
01478792  auipc a1,0x9cc
01478796  addi  a1,a1,-0x532         # a1 = 0x01e44260, key 1
0147879a  c.mv  a0,s1
0147879c  auipc ra,0xffbcb
014787a0  jalr  ra,ra,-0x69c          # target 0x01043100
```

The common callee at `0x01043100` accepts the key in `a1` and an output pointer
in `a2`; a zero return denotes success in both call sites.  The surrounding
success blocks establish the following object fields:

| Key | present byte | value DWORD |
|---|---:|---:|
| `RMOverrideSmSpeedSelect` | object `+0x0dff` | object `+0x0e60` |
| `RMOverrideSmSpeedSelect1` | object `+0x0e00` | object `+0x0e64` |

These are not dormant strings.  A later initialization path consumes both:

```asm
014ac430  lbu  a5,-0x201(s5)          # object+0xdff: key 0 present?
014ac434  beqz a5,...
014ac438  lwu  a5,-0x1a0(s5)          # object+0xe60: key 0 DWORD
...
014ac45a  ld   a5,-0x6e8(s5)          # chip-dispatched function
014ac45e  addi a2,s3,-0x1a0
014ac462  c.li a3,0                    # (value0 pointer, null)
014ac46c  c.jalr a5

014ac472  lbu  a5,-0x200(s5)          # object+0xe00: key 1 present?
014ac476  beqz a5,...
014ac47a  lwu  a5,-0x19c(s5)          # object+0xe64: key 1 DWORD
...
014ac49c  ld   a5,-0x6e8(s5)          # same chip-dispatched function
014ac4a0  addi a3,s3,-0x19c
014ac4a6  c.li a2,0                    # (null, value1 pointer)
014ac4ac  c.jalr a5
```

Here `s5 = object + 0x1000`, so the negative displacements reduce to the
positive offsets in the table.  The shared indirect call is the next useful
reverse-engineering boundary: it proves two independent optional DWORD inputs
and routes them to an architecture-specific implementation.  It does **not**
by itself reveal each packed bitfield or prove that zero means full-rate on
every chip.

The public control header corroborates the meaning without documenting that
packed encoding.  `NV2080_CTRL_CMD_GR_GET_SM_ISSUE_RATE_MODIFIER` reports speed
selectors for IMLA0, FMLA16, DP, FMLA32, FFMA and IMLA1-4, with zero named
`FULL_SPEED` and positive values named fractional speeds
(`ctrl2080gr.h:1559-1675`).  The V2 interface adds indexed FP16, FP32, DFMA and
DMLA entries (`ctrl2080gr.h:1677-1716`).  These controls are valuable readback
evidence, but the source does not state that the two registry DWORDs have the
same order as either public structure.

## Reproduce the xrefs

From an official NVIDIA `.run` extraction:

```bash
sh NVIDIA-Linux-x86_64-580.95.05.run -x
GSP=NVIDIA-Linux-x86_64-580.95.05/firmware/gsp_ga10x.bin
readelf -h -S "$GSP"
python3 work/crossgen-validation/gsp_rm_xref.py "$GSP"
```

The tool accepts either the outer `gsp_ga10x.bin` or a raw `.fwimage`; for the
outer file it locates `.fwimage` itself.  Against the audited raw payload:

```bash
python3 work/crossgen-validation/gsp_rm_xref.py \
  work/arch-source-audit/gsp-580.95.05.fwimage
```

Expected key lines:

```text
RMOverrideSmSpeedSelect: fwimage+0xfe4248 ... key VA=0x1e44248
  xref: AUIPC VA=0x1478766, ADDI VA=0x147876a, x11, gap=4
RMOverrideSmSpeedSelect1: fwimage+0xfe4260 ... key VA=0x1e44260
  xref: AUIPC VA=0x1478792, ADDI VA=0x1478796, x11, gap=4
```

For Ghidra or a RISC-V objdump, extract the containing 16 MiB inner ELF from
the **raw `.fwimage`**.  Make an analysis copy and clear the stale section table
coordinates while keeping the program headers intact:

```bash
dd if=gsp-580.95.05.fwimage of=gsp-rm-inner.elf \
  iflag=skip_bytes,count_bytes skip=$((0x1a0000)) count=$((0x1000000))
python3 - <<'PY'
from pathlib import Path
p = Path('gsp-rm-inner.elf')
b = bytearray(p.read_bytes())
b[0x28:0x30] = b'\0' * 8   # e_shoff
b[0x3a:0x40] = b'\0' * 6   # e_shentsize/e_shnum/e_shstrndx
Path('gsp-rm-inner-noshdr.elf').write_bytes(b)
PY
```

Import as little-endian RV64 with the ELF program headers.  The image advertises
RVC, so the disassembler must accept mixed 16-bit compressed and 32-bit
instructions.  Search for the VAs above, then follow the indirect call at
`0x014ac46c/0x014ac4ac` to the chip-specific implementation.  For a different
driver version, rerun the scanner; offsets are version-specific and should
never be carried over.

## Practical limits

- Editing `.fwimage` invalidates the per-family signature selected by RM and
  is outside this audit.  The xrefs are useful for identifying runtime inputs
  and the downstream HAL, not a justification for firmware patching.
- The common image includes multiple architecture implementations.  A static
  function discovered near the common call path is not necessarily the
  GB202 or AD102 implementation until its dispatch assignment is resolved.
- Treat the public issue-rate controls as observability.  Their availability
  and permissions can differ by product/driver, and the packed override DWORD
  layout remains to be proved per architecture.
