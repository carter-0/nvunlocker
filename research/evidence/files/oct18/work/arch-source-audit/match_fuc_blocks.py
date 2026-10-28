#!/usr/bin/env python3
"""Rank Fuc6 disassembly blocks by normalized instruction similarity."""

from __future__ import annotations

import argparse
import difflib
import re
from pathlib import Path


LINE_RE = re.compile(r"^([0-9a-f]{8}):(?: [0-9a-f]{2})+\s+(?:[BC]\s+)?(.*)$")


def blocks(path: Path) -> list[tuple[int, list[str], list[str]]]:
    result: list[tuple[int, list[str], list[str]]] = []
    raw: list[str] = []
    parsed: list[tuple[int, str]] = []
    for line in path.read_text().splitlines() + [""]:
        match = LINE_RE.match(line)
        if match:
            raw.append(line)
            parsed.append((int(match.group(1), 16), match.group(2).strip()))
            continue
        if parsed:
            result.append((parsed[0][0], [normalize(i) for _, i in parsed], raw))
            raw = []
            parsed = []
    return result


def normalize(instruction: str) -> str:
    instruction = re.sub(r"\s+", " ", instruction)
    instruction = instruction.replace("0x6140", "<CANARY>").replace("0x5f50", "<CANARY>")
    if instruction.startswith(("lcall ", "lbra ")):
        return instruction.split()[0] + " <TARGET>"
    if instruction.startswith("bra "):
        return re.sub(r" 0x[0-9a-f]+$", " <TARGET>", instruction)
    return instruction


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("address", type=lambda value: int(value, 0))
    parser.add_argument("target", type=Path)
    parser.add_argument("--limit", type=int, default=20)
    args = parser.parse_args()

    source_blocks = blocks(args.source)
    source = next(block for block in source_blocks if block[0] == args.address)
    ranked = []
    for candidate in blocks(args.target):
        ratio = difflib.SequenceMatcher(None, source[1], candidate[1]).ratio()
        ranked.append((ratio, candidate))
    for ratio, candidate in sorted(ranked, reverse=True)[: args.limit]:
        print(f"{ratio:.4f} 0x{candidate[0]:x} {len(candidate[1])} instructions")
        print("\n".join(candidate[2]))
        print()


if __name__ == "__main__":
    main()
