#!/usr/bin/env python3
"""Find registry-key references in NVIDIA's nested GSP-RM firmware image.

The installed ``gsp-<version>.bin`` file is an ELF64 *container*.  Its
``.fwimage`` section is a flat LibOS image, not an ELF at offset zero.  The
flat image contains several page-aligned RV64 ELF executables.  Production
inner executables have useful program headers but may have stale section
header offsets, so this tool deliberately maps offsets through PT_LOAD.

It has no third-party dependencies and never modifies its input.
"""

from __future__ import annotations

import argparse
import dataclasses
import pathlib
import struct
import sys
from typing import Iterable


ELF_MAGIC = b"\x7fELF"
EM_RISCV = 243
PT_LOAD = 1
PF_X = 1


@dataclasses.dataclass(frozen=True)
class Segment:
    flags: int
    offset: int
    vaddr: int
    filesz: int
    memsz: int


@dataclasses.dataclass(frozen=True)
class EmbeddedElf:
    base: int
    entry: int
    segments: tuple[Segment, ...]


def u16(buf: bytes, off: int) -> int:
    return struct.unpack_from("<H", buf, off)[0]


def u32(buf: bytes, off: int) -> int:
    return struct.unpack_from("<I", buf, off)[0]


def u64(buf: bytes, off: int) -> int:
    return struct.unpack_from("<Q", buf, off)[0]


def sign_extend(value: int, bits: int) -> int:
    sign = 1 << (bits - 1)
    return (value ^ sign) - sign


def parse_elf64(buf: bytes, base: int) -> EmbeddedElf | None:
    """Parse only the trustworthy ELF header and program-header table."""
    if base < 0 or base + 64 > len(buf) or buf[base : base + 4] != ELF_MAGIC:
        return None
    ident = buf[base : base + 16]
    if ident[4] != 2 or ident[5] != 1:  # ELFCLASS64, ELFDATA2LSB
        return None
    if u16(buf, base + 18) != EM_RISCV:
        return None
    phoff = u64(buf, base + 32)
    phentsize = u16(buf, base + 54)
    phnum = u16(buf, base + 56)
    if phentsize < 56 or phnum == 0 or phnum > 128:
        return None
    if phoff > len(buf) - base or phnum * phentsize > len(buf) - base - phoff:
        return None
    segments: list[Segment] = []
    for i in range(phnum):
        off = base + phoff + i * phentsize
        p_type, p_flags, p_offset, p_vaddr, _paddr, p_filesz, p_memsz, _align = (
            struct.unpack_from("<IIQQQQQQ", buf, off)
        )
        if p_type != PT_LOAD:
            continue
        if p_offset > len(buf) - base or p_filesz > len(buf) - base - p_offset:
            return None
        segments.append(Segment(p_flags, p_offset, p_vaddr, p_filesz, p_memsz))
    if not segments:
        return None
    return EmbeddedElf(base, u64(buf, base + 24), tuple(segments))


def find_all(buf: bytes, needle: bytes) -> Iterable[int]:
    start = 0
    while True:
        off = buf.find(needle, start)
        if off < 0:
            return
        yield off
        start = off + 1


def outer_fwimage(container: bytes) -> tuple[bytes, int] | None:
    """Return (.fwimage bytes, section file offset) for an outer ELF container."""
    if len(container) < 64 or container[:4] != ELF_MAGIC:
        return None
    ident = container[:16]
    if ident[4] != 2 or ident[5] != 1:
        return None
    shoff = u64(container, 40)
    shentsize = u16(container, 58)
    shnum = u16(container, 60)
    shstrndx = u16(container, 62)
    if shentsize < 64 or shnum == 0 or shstrndx >= shnum:
        return None
    if shoff > len(container) or shnum * shentsize > len(container) - shoff:
        return None

    def shdr(i: int) -> tuple[int, int, int, int, int, int, int, int, int, int]:
        return struct.unpack_from("<IIQQQQIIQQ", container, shoff + i * shentsize)

    strings_header = shdr(shstrndx)
    strings_off, strings_size = strings_header[4], strings_header[5]
    if strings_off > len(container) or strings_size > len(container) - strings_off:
        return None
    names = container[strings_off : strings_off + strings_size]
    for i in range(shnum):
        header = shdr(i)
        name_off = header[0]
        if name_off >= len(names):
            continue
        end = names.find(b"\0", name_off)
        if end < 0:
            continue
        if names[name_off:end] != b".fwimage":
            continue
        sec_off, sec_size = header[4], header[5]
        if sec_off > len(container) or sec_size > len(container) - sec_off:
            raise ValueError("outer .fwimage section is out of file bounds")
        return container[sec_off : sec_off + sec_size], sec_off
    return None


def embedded_elfs(fwimage: bytes) -> list[EmbeddedElf]:
    result: list[EmbeddedElf] = []
    for base in find_all(fwimage, ELF_MAGIC):
        parsed = parse_elf64(fwimage, base)
        if parsed is not None:
            result.append(parsed)
    return result


def containing_mapping(
    images: Iterable[EmbeddedElf], file_offset: int
) -> tuple[EmbeddedElf, Segment, int] | None:
    candidates: list[tuple[EmbeddedElf, Segment, int]] = []
    for image in images:
        relative = file_offset - image.base
        for segment in image.segments:
            if segment.offset <= relative < segment.offset + segment.filesz:
                vaddr = segment.vaddr + relative - segment.offset
                candidates.append((image, segment, vaddr))
    # Nested payloads can technically overlap. Prefer the closest embedded ELF.
    return max(candidates, key=lambda item: item[0].base) if candidates else None


def direct_auipc_addi_xrefs(
    fwimage: bytes, image: EmbeddedElf, target_vaddr: int, lookahead: int
) -> list[tuple[int, int, int, int]]:
    """Return (auipc VA, addi VA, register, gap) direct PC-relative xrefs."""
    hits: list[tuple[int, int, int, int]] = []
    for segment in image.segments:
        if not (segment.flags & PF_X):
            continue
        start = image.base + segment.offset
        end = start + segment.filesz
        for file_off in range(start, end - 8, 2):
            first = u32(fwimage, file_off)
            if first & 0x7F != 0x17:  # AUIPC
                continue
            rd = (first >> 7) & 0x1F
            pc = segment.vaddr + file_off - start
            upper = sign_extend(first & 0xFFFFF000, 32)
            for gap in range(4, lookahead + 1, 2):
                if file_off + gap + 4 > end:
                    break
                second = u32(fwimage, file_off + gap)
                if second & 0x7F != 0x13 or (second >> 12) & 7 != 0:  # ADDI
                    continue
                if (second >> 15) & 0x1F != rd:
                    continue
                lower = sign_extend(second >> 20, 12)
                if pc + upper + lower == target_vaddr:
                    hits.append((pc, pc + gap, rd, gap))
    return hits


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=pathlib.Path, help="outer gsp-*.bin or raw .fwimage")
    parser.add_argument(
        "--key",
        action="append",
        default=None,
        help="NUL-terminated ASCII key to find (repeatable)",
    )
    parser.add_argument(
        "--lookahead",
        type=int,
        default=32,
        help="maximum bytes from AUIPC to its ADDI (default: 32)",
    )
    args = parser.parse_args()
    if args.lookahead < 4 or args.lookahead > 256:
        parser.error("--lookahead must be in [4, 256]")

    original = args.image.read_bytes()
    outer = outer_fwimage(original)
    if outer is None:
        fwimage, outer_offset = original, 0
        print(f"input: raw .fwimage ({len(fwimage)} bytes)")
    else:
        fwimage, outer_offset = outer
        print(
            f"input: outer ELF container; .fwimage file offset=0x{outer_offset:x}, "
            f"size=0x{len(fwimage):x}"
        )

    images = embedded_elfs(fwimage)
    print(f"validated embedded RV64 ELF images: {len(images)}")
    keys = args.key or ["RMOverrideSmSpeedSelect", "RMOverrideSmSpeedSelect1"]
    failed = False
    for key in keys:
        needle = key.encode("ascii") + b"\0"
        offsets = list(find_all(fwimage, needle))
        if not offsets:
            print(f"{key}: NOT FOUND")
            failed = True
            continue
        for offset in offsets:
            print(
                f"{key}: fwimage+0x{offset:x} "
                f"(outer-file+0x{outer_offset + offset:x})"
            )
            mapping = containing_mapping(images, offset)
            if mapping is None:
                print("  no containing embedded PT_LOAD segment")
                failed = True
                continue
            image, segment, vaddr = mapping
            print(
                f"  inner ELF base=fwimage+0x{image.base:x}, entry=0x{image.entry:x}; "
                f"PT_LOAD off=0x{segment.offset:x} VA=0x{segment.vaddr:x} "
                f"flags=0x{segment.flags:x}; key VA=0x{vaddr:x}"
            )
            hits = direct_auipc_addi_xrefs(
                fwimage, image, vaddr, args.lookahead
            )
            if not hits:
                print("  no direct AUIPC+ADDI xref found")
                failed = True
            for auipc, addi, rd, gap in hits:
                print(
                    f"  xref: AUIPC VA=0x{auipc:x}, ADDI VA=0x{addi:x}, "
                    f"x{rd}, gap={gap}"
                )
    return 1 if failed else 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, struct.error) as exc:
        print(f"error: {exc}", file=sys.stderr)
        raise SystemExit(2)
