#!/usr/bin/env python3
"""Map selected Falcon instruction addresses between two related Booter images.

This is a byte-level aide, not a proof of gadget equivalence.  It reports the
longest exact window around each source address that occurs uniquely in the
destination, plus SequenceMatcher blocks that cover each address.
"""

from __future__ import annotations

import argparse
import difflib
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Region:
    start: int
    end: int


def occurrences(haystack: bytes, needle: bytes, start: int, end: int) -> list[int]:
    out: list[int] = []
    cursor = start
    while True:
        hit = haystack.find(needle, cursor, end)
        if hit < 0:
            return out
        out.append(hit)
        cursor = hit + 1


def unique_window(
    src: bytes,
    dst: bytes,
    address: int,
    src_region: Region,
    dst_region: Region,
    max_radius: int = 128,
) -> tuple[int, int, list[int]] | None:
    """Return (lo, hi, destinations) for the first unique symmetric window."""
    for radius in range(2, max_radius + 1):
        lo = max(src_region.start, address - radius)
        hi = min(src_region.end, address + radius)
        hits = occurrences(dst, src[lo:hi], dst_region.start, dst_region.end)
        if len(hits) == 1:
            # Convert the destination window start to the mapped address.
            return lo, hi, [hits[0] + (address - lo)]
    return None


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("addresses", nargs="+", type=lambda value: int(value, 0))
    parser.add_argument("--source-start", type=lambda value: int(value, 0), default=0x100)
    parser.add_argument("--source-end", type=lambda value: int(value, 0), required=True)
    parser.add_argument("--destination-start", type=lambda value: int(value, 0), default=0x100)
    parser.add_argument("--destination-end", type=lambda value: int(value, 0), required=True)
    args = parser.parse_args()

    src = args.source.read_bytes()
    dst = args.destination.read_bytes()
    sr = Region(args.source_start, args.source_end)
    dr = Region(args.destination_start, args.destination_end)

    matcher = difflib.SequenceMatcher(
        None, src[sr.start : sr.end], dst[dr.start : dr.end], autojunk=False
    )
    blocks = matcher.get_matching_blocks()
    print(
        f"source={args.source} [{sr.start:#x},{sr.end:#x}) "
        f"destination={args.destination} [{dr.start:#x},{dr.end:#x})"
    )
    print(f"matching_blocks={len(blocks) - 1}")

    for address in args.addresses:
        covering = []
        relative = address - sr.start
        for block in blocks:
            if block.a <= relative < block.a + block.size:
                mapped = dr.start + block.b + (relative - block.a)
                covering.append((mapped, block.size, block.a, block.b))

        unique = unique_window(src, dst, address, sr, dr)
        if unique is None:
            unique_text = "none"
        else:
            lo, hi, hits = unique
            unique_text = (
                f"src_window=[{lo:#x},{hi:#x}) len={hi-lo:#x} "
                f"mapped={','.join(hex(hit) for hit in hits)}"
            )

        if covering:
            cover_text = "; ".join(
                f"mapped={mapped:#x} block_len={size:#x} "
                f"src_block={sr.start + a:#x} dst_block={dr.start + b:#x}"
                for mapped, size, a, b in covering
            )
        else:
            cover_text = "none"
        print(f"{address:#06x}: unique={unique_text}; sequence_block={cover_text}")


if __name__ == "__main__":
    main()
