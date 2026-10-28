#!/usr/bin/env python3
"""Extract NVIDIA generated bindata arrays and inflate compressed entries."""

from __future__ import annotations

import argparse
import re
import zlib
from pathlib import Path


def extract(source: Path, output: Path) -> None:
    text = source.read_text()
    output.mkdir(parents=True, exist_ok=True)
    blocks = re.split(r"// FUNCTION:", text)[1:]
    for block in blocks:
        name_match = re.search(r"\(\"([^\"]+)\"\)", block)
        size_match = re.search(r"// DATA SIZE \(bytes\):\s*(\d+)", block)
        compressed_match = re.search(
            r"// COMPRESSED SIZE \(bytes\):\s*(\d+|N/A)", block
        )
        if not (name_match and size_match and compressed_match):
            continue
        array_start = block.find("{")
        array_end = block.find("};", array_start)
        if array_start < 0 or array_end < 0:
            continue
        raw = bytes(
            int(value, 16)
            for value in re.findall(
                r"0x([0-9a-fA-F]{2})", block[array_start + 1 : array_end]
            )
        )
        expected = int(size_match.group(1))
        compressed = compressed_match.group(1) != "N/A"
        if compressed:
            decoded = None
            for window_bits in (15, -15, 31, 47):
                try:
                    candidate = zlib.decompress(raw, window_bits)
                except zlib.error:
                    continue
                if len(candidate) == expected:
                    decoded = candidate
                    break
            if decoded is None:
                raise RuntimeError(
                    f"could not inflate {name_match.group(1)}: "
                    f"compressed={len(raw)} expected={expected}"
                )
            raw = decoded
        elif len(raw) != expected:
            raise RuntimeError(
                f"size mismatch for {name_match.group(1)}: "
                f"got={len(raw)} expected={expected}"
            )
        path = output / f"{name_match.group(1).lower()}.bin"
        path.write_bytes(raw)
        print(f"{path}: {len(raw)} bytes")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    extract(args.source, args.output)


if __name__ == "__main__":
    main()
