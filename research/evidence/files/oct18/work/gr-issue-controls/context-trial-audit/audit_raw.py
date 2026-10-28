#!/usr/bin/env python3
"""Independent offline reconstruction of already-saved native-probe results.

Does not import the worker's runner or open any GPU device. Writes only the
requested audit JSON; source evidence is opened read-only.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path
import statistics

import numpy as np

FLOPS = {"h16": 65536, "h32": 65536, "b32": 65536, "t32": 32768, "ffma": 4096}
TIMING = np.dtype([("start", "<u8"), ("end", "<u8"), ("sm", "<u4"), ("marker", "<u4")])


def require(condition, message):
    if not condition:
        raise ValueError(message)


def exact_float(recorded, actual, name):
    require(math.isfinite(float(recorded)), f"nonfinite reported {name}")
    require(math.isclose(float(recorded), float(actual), rel_tol=1e-12, abs_tol=1e-12),
            f"reported {name} mismatch: {recorded!r} vs {actual!r}")


def decode_sample(directory, args, sample):
    mode = sample["mode"]
    require(mode in FLOPS, "unknown mode")
    sentinel = sample["sentinel"]
    raw = (directory / (sample["name"] + ".bin")).read_bytes()
    require(hashlib.sha256(raw).hexdigest() == sample["raw_sha256"], "raw SHA-256 mismatch")
    require(raw[-64:] == bytes([0xA5]) * 64, "canary corrupt")
    seconds = sample["gpu_seconds"]
    require(isinstance(seconds, (int, float)) and math.isfinite(seconds) and seconds > 0,
            "GPU duration must be finite and positive")
    require(sample["host_end_ns"] > sample["host_start_ns"], "nonpositive host interval")

    if sentinel:
        require(mode in ("h16", "h32", "b32"), "unexpected sentinel mode")
        require(len(raw) == 2048 + 64, "sentinel byte length mismatch")
        payload = raw[:2048]
        values = np.frombuffer(payload, dtype="<f4")
        expected = np.float32(1024.0 if mode == "h16" else 1025.00390625)
        require(np.isfinite(values).all() and np.equal(values, expected).all(), "sentinel numerical failure")
        blocks, iters = 1, 257
    else:
        blocks = 1 if args.get("smoke", False) else args["blocks"]
        iters = args["iters"]
        require(len(raw) == blocks * 8216 + 64, "bench byte length mismatch")
        payload = raw[:blocks * 8192]
        values = np.frombuffer(payload, dtype="<f4").reshape(blocks, 128, 4, 4)
        chains = np.array([1, 2, 4, 8], dtype=np.float32)[None, None, :, None]
        if mode == "ffma":
            parity = (1 + (np.arange(128, dtype=np.uint32) & 1)).astype(np.float32)[None, :, None, None]
            expected = np.float32(iters / 4096.0) * chains * parity
        else:
            expected = np.float32(iters / (512.0 if mode == "t32" else 256.0)) * chains
        require(np.isfinite(values).all() and np.equal(values, expected).all(), "bench numerical failure")

    require(hashlib.sha256(payload).hexdigest() == sample["numerical_sha256"], "numerical SHA-256 mismatch")
    require(sample["values_verified"] == len(payload) // 4, "reported numerical count mismatch")
    require(sample["tail_verified"] is True, "worker did not report verified tail")
    out = {"name": sample["name"], "mode": mode, "stage": sample["stage"], "sentinel": sentinel,
           "blocks": blocks, "iters": iters, "raw_sha256": hashlib.sha256(raw).hexdigest(),
           "values_verified_independently": len(payload) // 4, "gpu_seconds": seconds,
           "host_start_ns": sample["host_start_ns"], "host_end_ns": sample["host_end_ns"],
           "all_checks_pass": True}
    if sentinel:
        return out

    timing = np.frombuffer(raw, dtype=TIMING, count=blocks, offset=blocks * 8192)
    require(np.equal(timing["marker"], 0x51A7E00D).all(), "timing marker failure")
    require(np.greater(timing["end"], timing["start"]).all(), "nonpositive CTA timing")
    records = [[int(row[n]) for n in ("start", "end", "sm", "marker")] for row in timing]
    require(records == sample["cta_timings"], "reported timing records mismatch")
    counts, spans = {}, {}
    for sm in np.unique(timing["sm"]):
        sm = int(sm)
        group = timing[timing["sm"] == sm]
        counts[str(sm)] = len(group)
        spans[str(sm)] = int(group["end"].max()) - int(group["start"].min())
    require(counts == sample["sm_blocks"], "reported SM block distribution mismatch")
    require(spans == sample["sm_spans_cycles"], "reported SM spans mismatch")
    require(len(counts) == sample["participating_sms"], "reported SM count mismatch")
    require(FLOPS[mode] == sample["flops_per_iteration_per_cta"], "reported FLOP multiplier mismatch")
    work = blocks * iters * FLOPS[mode]
    tflops = work / seconds / 1e12
    percycle = work / sum(spans.values())
    exact_float(sample["whole_grid_tflops"], tflops, "grid TFLOP/s")
    exact_float(sample["measured_flops_per_summed_sm_cycle"], percycle, "FLOPs / summed SM cycle")
    intervals = timing["end"] - timing["start"]
    out.update({"flops": work, "grid_tflops": tflops, "flops_per_summed_sm_cycle": percycle,
                "sum_sm_spans_cycles": sum(spans.values()), "participating_sms": len(counts),
                "sm_ids": sorted(int(k) for k in counts), "sm_blocks": counts, "sm_spans_cycles": spans,
                "cta_blocks_min": min(counts.values()), "cta_blocks_max": max(counts.values()),
                "cta_cycles_min": int(intervals.min()), "cta_cycles_median": float(np.median(intervals)),
                "cta_cycles_max": int(intervals.max())})
    return out


def audit(directory):
    result_path = directory / "result.json"
    recorded = json.loads(result_path.read_text())
    args = recorded["args"]
    report = {"evidence_directory": str(directory.resolve()), "result_sha256": hashlib.sha256(result_path.read_bytes()).hexdigest(),
              "args": args, "device": recorded.get("device"), "method_packet": recorded.get("method_packet"),
              "worker_completed": recorded.get("completed"), "samples": [], "errors": []}
    throttle = args.get("throttle")
    expected_packet = None if throttle is None else [0x200121FF, int(throttle)]
    packet = recorded.get("method_packet")
    normalized_packet = None if packet is None else [int(v, 0) if isinstance(v, str) else int(v) for v in packet]
    report["normalized_method_packet"] = normalized_packet
    require(normalized_packet == expected_packet, "method packet/value mismatch")
    require(recorded.get("device", {}).get("compute_class") == "0xcec0", "unexpected compute class")
    require(recorded.get("device", {}).get("arch") == "sm_120", "unexpected device architecture")
    require(recorded.get("device", {}).get("iface") == "NVKIface", "unexpected submission interface")
    names = [s["name"] for s in recorded["samples"]]
    require(len(names) == len(set(names)), "duplicate sample name")
    measured_modes = ("h32", "ffma") if args.get("smoke", False) else tuple(FLOPS)
    for mode in measured_modes:
        measure = [s for s in recorded["samples"] if s["mode"] == mode and s["stage"] == "measure" and not s["sentinel"]]
        require(len(measure) == args["samples"], f"{mode}: incomplete measurement count")
        require(sorted(s["index"] for s in measure) == list(range(args["samples"])), f"{mode}: duplicate or absent sample index")
    for mode in ("h16", "h32", "b32"):
        measure = [s for s in recorded["samples"] if s["mode"] == mode and s["stage"] == "measure" and s["sentinel"]]
        require(len(measure) == args["samples"], f"{mode}: incomplete sentinel count")
    for sample in recorded["samples"]:
        try:
            report["samples"].append(decode_sample(directory, args, sample))
        except Exception as exc:
            report["errors"].append({"name": sample.get("name"), "error": str(exc)})

    summary = {}
    for mode in FLOPS:
        ss = [s for s in report["samples"] if s["mode"] == mode and s["stage"] == "measure" and not s["sentinel"]]
        if not ss:
            continue
        summary[mode] = {"samples": len(ss), "median_grid_tflops": statistics.median(s["grid_tflops"] for s in ss),
                         "median_flops_per_summed_sm_cycle": statistics.median(s["flops_per_summed_sm_cycle"] for s in ss),
                         "median_gpu_seconds": statistics.median(s["gpu_seconds"] for s in ss),
                         "participating_sms": sorted(set(s["participating_sms"] for s in ss)),
                         "cta_blocks_min": min(s["cta_blocks_min"] for s in ss),
                         "cta_blocks_max": max(s["cta_blocks_max"] for s in ss),
                         "cta_cycles_median_of_sample_medians": statistics.median(s["cta_cycles_median"] for s in ss)}
        for key in ("samples", "median_grid_tflops", "median_flops_per_summed_sm_cycle", "median_gpu_seconds"):
            require(mode in recorded.get("summary", {}), "worker summary mode missing")
            exact_float(recorded["summary"][mode][key], summary[mode][key], f"summary {mode}/{key}")
    report["summary"] = summary
    report["all_raw_samples_pass"] = not report["errors"]
    report["all_checks_pass"] = report["all_raw_samples_pass"] and recorded.get("completed") is True
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("directories", nargs="+", type=Path)
    parser.add_argument("--output", required=True, type=Path)
    opts = parser.parse_args()
    reports = []
    for directory in opts.directories:
        try:
            reports.append(audit(directory))
        except Exception as exc:
            reports.append({"evidence_directory": str(directory.resolve()), "all_checks_pass": False, "fatal_error": str(exc)})
    opts.output.write_text(json.dumps({"reports": reports}, indent=2) + "\n")
    print(json.dumps([{k: v for k, v in r.items() if k in ("evidence_directory", "all_checks_pass", "fatal_error", "errors", "summary")}
                      for r in reports], indent=2))
