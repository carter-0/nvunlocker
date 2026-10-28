#!/usr/bin/env python3
"""Find semantically similar Falcon disassembly windows across Booter builds."""

from __future__ import annotations

import argparse
import difflib
import re
from dataclasses import dataclass
from pathlib import Path


LINE_RE = re.compile(r"^([0-9a-fA-F]{8}):\s+(?:(?:[0-9a-fA-F]{2})\s+)+\s*(.*)$")
HEX_RE = re.compile(r"(?<![A-Za-z0-9_])[-+]?0x[0-9a-fA-F]+")
DEC_RE = re.compile(r"(?<![A-Za-z0-9_$])[-+]?\d+(?![A-Za-z0-9_])")


@dataclass(frozen=True)
class Instruction:
    address: int
    text: str
    normalized: str


def normalize(text: str, keep_immediates: bool) -> str:
    text = text.strip()
    if text.startswith("C  ") or text.startswith("B "):
        text = text[3:].lstrip()
    if text.startswith("C "):
        text = text[2:].lstrip()
    if keep_immediates:
        return " ".join(text.split())
    text = HEX_RE.sub("IMM", text)
    text = DEC_RE.sub("IMM", text)
    return " ".join(text.split())


def load(path: Path, keep_immediates: bool) -> list[Instruction]:
    instructions: list[Instruction] = []
    for line in path.read_text().splitlines():
        match = LINE_RE.match(line)
        if not match:
            continue
        text = match.group(2)
        instructions.append(
            Instruction(int(match.group(1), 16), text, normalize(text, keep_immediates))
        )
    return instructions


def index_at_or_after(instructions: list[Instruction], address: int) -> int:
    for index, instruction in enumerate(instructions):
        if instruction.address >= address:
            return index
    raise ValueError(f"address {address:#x} is outside the disassembly")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("address", type=lambda value: int(value, 0))
    parser.add_argument("--before", type=int, default=8)
    parser.add_argument("--after", type=int, default=16)
    parser.add_argument("--results", type=int, default=8)
    parser.add_argument("--keep-immediates", action="store_true")
    args = parser.parse_args()

    source = load(args.source, args.keep_immediates)
    destination = load(args.destination, args.keep_immediates)
    source_index = index_at_or_after(source, args.address)
    source_start = max(0, source_index - args.before)
    source_end = min(len(source), source_index + args.after + 1)
    needle = [instruction.normalized for instruction in source[source_start:source_end]]

    candidates: list[tuple[float, int]] = []
    window = len(needle)
    for start in range(0, len(destination) - window + 1):
        candidate = [
            instruction.normalized for instruction in destination[start : start + window]
        ]
        ratio = difflib.SequenceMatcher(None, needle, candidate, autojunk=False).ratio()
        candidates.append((ratio, start))

    candidates.sort(reverse=True)
    print(
        f"source_address={args.address:#x} source_window="
        f"[{source[source_start].address:#x},{source[source_end - 1].address:#x}] "
        f"instructions={window} keep_immediates={args.keep_immediates}"
    )
    for ratio, start in candidates[: args.results]:
        mapped_index = start + (source_index - source_start)
        mapped = destination[mapped_index].address
        print(
            f"ratio={ratio:.4f} mapped={mapped:#x} destination_window="
            f"[{destination[start].address:#x},{destination[start + window - 1].address:#x}]"
        )


if __name__ == "__main__":
    main()
