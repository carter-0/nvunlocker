#!/usr/bin/env python3
"""Audit complete output files and arithmetic counts before reporting timings."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import statistics
from pathlib import Path


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("jsonl", type=Path)
    parser.add_argument("--kind", choices=("correctness", "performance"), required=True)
    args = parser.parse_args()
    rows = [json.loads(line) for line in args.jsonl.read_text().splitlines() if line.strip()]
    order = [row["mode"] for row in rows]
    if args.kind == "correctness":
        if order != ["plain", "unit_scale"]:
            raise SystemExit("correctness requires exactly plain then unit_scale")
    elif not rows or len(rows) % 4 or order != ["plain", "unit_scale", "unit_scale", "plain"] * (len(rows) // 4):
        raise SystemExit("performance requires complete ABBA rounds")

    identity_fields = (
        "test", "device", "cc", "sms", "driver", "runtime", "m", "n", "k",
        "seed", "warmup", "iterations", "flops_per_gemm",
        "input_a_fnv1a64", "input_b_fnv1a64", "output_elements_checked",
        "host_reference_kind", "host_reference_elements_checked",
    )
    baseline = rows[0]
    for row in rows[1:]:
        for field in identity_fields:
            if row[field] != baseline[field]:
                raise SystemExit(f"incomparable {field}: {row[field]} != {baseline[field]}")

    expected_elements = baseline["m"] * baseline["n"]
    expected_flops = 2 * expected_elements * baseline["k"]
    if baseline["test"] != "fp8_gemm" or baseline["cc"] != "12.0":
        raise SystemExit("expected the SM120 FP8 GEMM test")
    if any(not isinstance(baseline[key], int) or baseline[key] <= 0 or baseline[key] % 128 for key in ("m", "n", "k")):
        raise SystemExit("invalid problem dimensions")
    if baseline["flops_per_gemm"] != expected_flops:
        raise SystemExit("incorrect dense FLOP count (expected 2*M*N*K)")
    if baseline["output_elements_checked"] != expected_elements:
        raise SystemExit("not every output element was checked")

    output_hashes = {row["output_fnv1a64"] for row in rows}
    if len(output_hashes) != 1:
        raise SystemExit("plain/unit output FNV hashes differ")
    sha256_hashes: set[str] = set()
    for row in rows:
        if row["nonfinite_outputs"]:
            raise SystemExit("non-finite output found")
        if row["iterations"] <= 0 or not math.isfinite(row["total_event_ms"]) or row["total_event_ms"] <= 0:
            raise SystemExit("invalid timing or iteration count")
        average_ms = row["total_event_ms"] / row["iterations"]
        tflops = expected_flops / (average_ms * 1e9)
        if not math.isclose(row["average_ms"], average_ms, rel_tol=1e-9):
            raise SystemExit("inconsistent event average")
        if not math.isfinite(row["tflops_dense"]) or not math.isclose(row["tflops_dense"], tflops, rel_tol=1e-9):
            raise SystemExit("inconsistent dense throughput")
        if row["timed_end_unix_ns"] <= row["timed_start_unix_ns"]:
            raise SystemExit("invalid host timing interval")
        if not row["output_file"]:
            raise SystemExit("a complete output file is required")
        # Resolve by basename within the evidence directory so saved evidence
        # remains independently auditable after copying to another machine.
        output = args.jsonl.parent / Path(row["output_file"]).name
        if output.stat().st_size != expected_elements * 4:
            raise SystemExit(f"incorrect output byte count: {output}")
        sha256_hashes.add(sha256(output))
        expected_reference_kind = "full" if args.kind == "correctness" else "tile_sample"
        expected_reference_count = expected_elements if args.kind == "correctness" else expected_elements // (128 * 128)
        if not row["host_reference_enabled"] or row["host_reference_kind"] != expected_reference_kind or row["host_reference_elements_checked"] != expected_reference_count:
            raise SystemExit("host reference kind or element coverage is incorrect")
        if row["host_reference_bit_mismatches"] or row["host_reference_max_abs_error"] != 0:
            raise SystemExit("host-reference mismatch found")
    if len(sha256_hashes) != 1:
        raise SystemExit("plain/unit complete output SHA256 hashes differ")

    modes = {mode: [row for row in rows if row["mode"] == mode] for mode in ("plain", "unit_scale")}
    plain = [row["tflops_dense"] for row in modes["plain"]]
    unit = [row["tflops_dense"] for row in modes["unit_scale"]]
    summary = {
        "test": f"fp8_gemm_{args.kind}_summary", "runs": len(rows),
        "runs_per_mode": {key: len(value) for key, value in modes.items()},
        "mode_order": order,
        "m": baseline["m"], "n": baseline["n"], "k": baseline["k"],
        "seed": baseline["seed"], "iterations": baseline["iterations"],
        "flops_per_gemm": expected_flops,
        "output_fnv1a64": next(iter(output_hashes)),
        "output_sha256": next(iter(sha256_hashes)),
        "output_elements_checked_per_run": expected_elements,
        "host_reference_kind": baseline["host_reference_kind"],
        "host_reference_elements_checked_per_run": baseline["host_reference_elements_checked"],
        "plain_tflops_median": statistics.median(plain),
        "plain_tflops_min": min(plain), "plain_tflops_max": max(plain),
        "unit_scale_tflops_median": statistics.median(unit),
        "unit_scale_tflops_min": min(unit), "unit_scale_tflops_max": max(unit),
        "unit_over_plain_ratio_of_medians": statistics.median(unit) / statistics.median(plain),
        "claim_scope": "CUDA-event kernel execution, including launch gaps; allocation, initialization, H2D, D2H, hashing, and host reference excluded",
    }
    print(json.dumps(summary, sort_keys=True))


if __name__ == "__main__":
    main()
