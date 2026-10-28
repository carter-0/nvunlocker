#!/usr/bin/env python3
"""Fail closed unless both compiled images contain the intended MMA families."""

from __future__ import annotations

import argparse
import collections
import json
import re
from pathlib import Path

PLAIN = "QMMA.16832.F32.E4M3.E4M3"
UNIT = "QMMA.SF.16832.F32.E4M3.E4M3.E8"


def mma_counts(path: Path) -> collections.Counter[str]:
    # cuobjdump emits instruction mnemonics after /* address */. Restricting the
    # match to that position avoids counting comments, symbol names, and hex.
    return collections.Counter(re.findall(
        r"/\*\s*[0-9a-fA-F]+\s*\*/\s+(?:@!?P\d+\s+)?(QMMA(?:\.[A-Za-z0-9_]+)+)\s",
        path.read_text(),
    ))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("plain", type=Path)
    parser.add_argument("unit", type=Path)
    args = parser.parse_args()
    plain, unit = mma_counts(args.plain), mma_counts(args.unit)
    if set(plain) != {PLAIN}:
        raise SystemExit(f"plain image must contain only {PLAIN}; found {dict(plain)}")
    if set(unit) != {UNIT}:
        raise SystemExit(f"unit image must contain only {UNIT}; found {dict(unit)}")
    if plain[PLAIN] != unit[UNIT]:
        raise SystemExit(f"static MMA counts differ: {plain[PLAIN]} != {unit[UNIT]}")
    print(json.dumps({
        "test": "fp8_gemm_sass_audit", "status": "pass",
        "plain_mma_counts": dict(plain), "unit_mma_counts": dict(unit),
        "logical_flops_per_warp_mma": 2 * 16 * 8 * 32,
        "count_scope": "static SASS instructions across the image; not a runtime execution count",
    }, sort_keys=True))


if __name__ == "__main__":
    main()
