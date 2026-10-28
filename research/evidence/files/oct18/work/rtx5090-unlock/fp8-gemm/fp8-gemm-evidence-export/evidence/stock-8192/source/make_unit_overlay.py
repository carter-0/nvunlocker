#!/usr/bin/env python3
"""Generate a CUTLASS header overlay changing only E4M3/E4M3/F32 MMA.

The dense CUTLASS mainloop continues to load and tile A/B exactly as before.
The replacement emits the block-scaled instruction with UE8M0 scale bytes 0x7f
(2**(0x7f-127) == 1) and zero selectors.  This deliberately avoids scale
tensor traffic: it isolates the instruction-family effect described in
NVIDIA/cutlass#3732.
"""

from __future__ import annotations

import argparse
import hashlib
from pathlib import Path


PINNED_SHA256 = "4848512808aa9c1c461445ff4b35f5a02f25ce734f81a5994176e0a46e57c37a"
STRUCT_MARKER = "struct SM120_16x8x32_TN<float_e4m3_t, float_e4m3_t, float>"
NEXT_MARKER = "// MMA 16x8x32 TN E4M3 x E5M2"

OLD_ASM = '''    asm volatile(
      "mma.sync.aligned.kind::f8f6f4.m16n8k32.row.col.f32.e4m3.e4m3.f32 "
      "{%0,  %1,  %2,  %3},"
      "{%4,  %5,  %6,  %7},"
      "{%8,  %9},"
      "{%10, %11, %12, %13};\\n"
      : "=f"(d0), "=f"(d1), "=f"(d2), "=f"(d3)
      :  "r"(a0),  "r"(a1),  "r"(a2),  "r"(a3),
         "r"(b0),  "r"(b1),
         "f"(c0),  "f"(c1),  "f"(c2),  "f"(c3));'''

NEW_ASM = '''    // UE8M0 0x7f is exactly unit scale.  Packing four copies mirrors
    // NVIDIA/cutlass#3732 and permits every selector position to read 0x7f.
    uint32_t const sfa = 0x7f7f7f7fu;
    uint32_t const sfb = 0x7f7f7f7fu;
    uint16_t const selector = 0;
    asm volatile(
      "mma.sync.aligned.kind::mxf8f6f4.block_scale.scale_vec::1X.m16n8k32.row.col.f32.e4m3.e4m3.f32.ue8m0 "
      "{%0,  %1,  %2,  %3},"
      "{%4,  %5,  %6,  %7},"
      "{%8,  %9},"
      "{%10, %11, %12, %13},"
      "{%14}, {%15, %16}, {%17}, {%18, %19};\\n"
      : "=f"(d0), "=f"(d1), "=f"(d2), "=f"(d3)
      :  "r"(a0),  "r"(a1),  "r"(a2),  "r"(a3),
         "r"(b0),  "r"(b1),
         "f"(c0),  "f"(c1),  "f"(c2),  "f"(c3),
         "r"(sfa), "h"(selector), "h"(selector),
         "r"(sfb), "h"(selector), "h"(selector));'''


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--allow-unpinned", action="store_true")
    args = parser.parse_args()

    raw = args.source.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != PINNED_SHA256 and not args.allow_unpinned:
        raise SystemExit(
            f"unexpected mma_sm120.hpp SHA256 {digest}; expected {PINNED_SHA256}; "
            "audit the new CUTLASS header before using --allow-unpinned"
        )
    text = raw.decode("utf-8")
    start = text.index(STRUCT_MARKER)
    end = text.index(NEXT_MARKER, start)
    section = text[start:end]
    if section.count(OLD_ASM) != 1:
        raise SystemExit("expected plain E4M3/E4M3/F32 asm block exactly once")
    patched = section.replace(OLD_ASM, NEW_ASM)
    output = text[:start] + patched + text[end:]
    if output.count("mxf8f6f4.block_scale.scale_vec::1X.m16n8k32.row.col.f32.e4m3.e4m3.f32.ue8m0") != text.count("mxf8f6f4.block_scale.scale_vec::1X.m16n8k32.row.col.f32.e4m3.e4m3.f32.ue8m0") + 1:
        raise SystemExit("patched header did not gain exactly one unit-scale encoding")
    args.destination.parent.mkdir(parents=True, exist_ok=True)
    args.destination.write_text(output, encoding="utf-8")
    print(f"source_sha256={digest}")
    print(f"output_sha256={hashlib.sha256(output.encode()).hexdigest()}")


if __name__ == "__main__":
    main()

