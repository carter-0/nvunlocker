#!/usr/bin/env python3
"""Offline, descriptive audit of saved precision_cycles_probe output.

Reads only saved evidence. Does not invoke CUDA, change hardware, or connect
to any host. Writes the JSON summary and report beside this file.
"""
from collections import Counter
from pathlib import Path
import csv
import hashlib
import json
import math
import re
import statistics

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
EVIDENCE = ROOT / "work/ada-volatile/first-stages/evidence"
STOCK = ROOT / "work/rtx4090-unlock/remote/crossgen-evidence/evidence/stock"
SOURCE = ROOT / "work/crossgen-validation/precision_cycles_probe.cu"
MODES = ("f16_f16", "f16_f32", "bf16_f32", "tf32_f32")
RATE = "observed_sm_span_flops_per_cycle"
PROBE_SHA = "cfb4b93175f3ef7f18ae145a98f9d908c04d0984779042ec9629808d9bd9f6c8"


def stats(values):
    values = list(values)
    return {"n": len(values), "median": statistics.median(values),
            "min": min(values), "max": max(values)}


def get_json(path):
    return json.loads(path.read_text())


def get_lines(path):
    return [json.loads(line) for line in path.read_text().splitlines() if line]


def fields(sample):
    sample = list(sample)
    return {field: stats(row[field] for row in sample)
            for field in (RATE, "tflops_dense", "milliseconds", "median_block_cycles")}


def ratio(a, b):
    return a / b


summary = {
    "scope": "Offline audit of local saved evidence; no hardware/VM access or changes",
    "method": {
        "phase_medians": "Drop first f16_f16/f16_f32 warmup pair; retain every BF16/TF32 sample",
        "stock_reference": "Pool before and restored samples within the same stage",
        "paired_f16": "Per ABBA group: mean(two f16_f32 rates)/mean(two f16_f16 rates); median groups",
        "uncertainty": "Ranges are descriptive repeats, not confidence intervals or independent-device replication",
    },
    "operation_count": {
        "blocks": 1024, "threads_per_block": 128, "warps_per_block": 4,
        "chains": 4, "iterations": 8191,
        "flop_per_mma_f16_or_bf16": 2 * 16 * 8 * 16,
        "flop_per_mma_tf32": 2 * 16 * 8 * 8,
        "flop_per_launch_f16_or_bf16": 1024 * 4 * 4 * 8191 * 4096,
        "flop_per_launch_tf32": 1024 * 4 * 4 * 8191 * 2048,
        "mma_per_warp": 4 * 8191,
        "formula_valid": True,
        "dense_semantics": "Dense MMA; no sparse instruction or metadata is used",
    },
    "stages": {},
    "input_sha256": {},
}
all_rows = []
resources_seen = []
for stage in ("ss1", "ss0", "both"):
    directory = EVIDENCE / stage
    result = {"phases": {}, "comparisons": {}}
    for phase in ("before", "candidate", "restored"):
        rows = get_lines(directory / f"precision-{phase}.jsonl")
        device, = (r for r in rows if r["test"] == "device")
        assert device == {"test": "device", "name": "NVIDIA GeForce RTX 4090", "cc": "8.9",
                          "sms": 128, "driver": 12090, "runtime": 12080}
        direct = [r for r in rows if r["test"] == "direct_sample"]
        assert direct[0]["mode"] == "f16_f16" and direct[1]["mode"] == "f16_f32"
        warm = direct[2:]
        f16 = [r for r in warm if r["mode"] in ("f16_f16", "f16_f32")]
        paired = []
        for i in range(0, len(f16), 4):
            group = f16[i:i+4]
            assert [r["mode"] for r in group] == ["f16_f16", "f16_f32", "f16_f32", "f16_f16"]
            paired.append(statistics.mean(r[RATE] for r in group[1:3]) /
                          statistics.mean(r[RATE] for r in (group[0], group[3])))
        sentinel, = (r for r in rows if r["test"] == "precision_sentinel")
        assert sentinel["elements"] == 512
        assert sentinel["f32_observed"] == 1025.00390625
        assert sentinel["f16_observed"] == 1024
        assert sentinel["f32_max_abs_error"] == 0
        assert sentinel["min_f16_separation"] == 1.00390625
        resource = [r for r in rows if r["test"] == "kernel_resources"]
        resources_seen.append(resource)
        for row in direct:
            assert row["blocks"] == 1024 and row["iters"] == 8191
            assert row["used_sms"] == 128
            assert row["min_blocks_per_used_sm"] == row["max_blocks_per_used_sm"] == 8
            assert row["checked_elements"] == 2097152
            flops = summary["operation_count"]["flop_per_launch_tf32" if row["mode"] == "tf32_f32"
                                                else "flop_per_launch_f16_or_bf16"]
            assert abs(row["tflops_dense"] - flops/(row["milliseconds"]*1e9)) < 0.0002
        all_rows.extend(direct)
        result["phases"][phase] = {
            "sample_count_including_warmup": len(direct), "sentinel": sentinel,
            "modes_after_warmup": {mode: fields(r for r in warm if r["mode"] == mode)
                                   for mode in MODES},
            "paired_f16_f32_over_f16_f16_per_clock": stats(paired),
            "_rows": warm, "_pairs": paired,
        }
    for mode in MODES:
        candidate = [r for r in result["phases"]["candidate"]["_rows"] if r["mode"] == mode]
        stock = [r for phase in ("before", "restored") for r in result["phases"][phase]["_rows"]
                 if r["mode"] == mode]
        cr, sr = statistics.median(r[RATE] for r in candidate), statistics.median(r[RATE] for r in stock)
        result["comparisons"][mode] = {
            "candidate_per_clock": stats(r[RATE] for r in candidate),
            "bracketing_stock_per_clock": stats(r[RATE] for r in stock),
            "candidate_over_stock_per_clock": cr / sr,
            "candidate_vs_stock_percent": 100 * (cr/sr - 1),
            "candidate_over_before_per_clock": cr/result["phases"]["before"]["modes_after_warmup"][mode][RATE]["median"],
            "candidate_over_restored_per_clock": cr/result["phases"]["restored"]["modes_after_warmup"][mode][RATE]["median"],
            "restored_over_before_per_clock": result["phases"]["restored"]["modes_after_warmup"][mode][RATE]["median"] /
                                                  result["phases"]["before"]["modes_after_warmup"][mode][RATE]["median"],
            "candidate_tflops": stats(r["tflops_dense"] for r in candidate),
            "bracketing_stock_tflops": stats(r["tflops_dense"] for r in stock),
        }
    cp = result["phases"]["candidate"]["_pairs"]
    sp = result["phases"]["before"]["_pairs"] + result["phases"]["restored"]["_pairs"]
    result["paired_control_normalized_uplift"] = statistics.median(cp) / statistics.median(sp)
    for phase in result["phases"].values():
        del phase["_rows"], phase["_pairs"]
    snapshots = {phase: get_json(directory / f"{phase}.json")
                 for phase in ("before", "candidate", "restored")}
    result["register_snapshots"] = {phase: {name: r["value"] for name, r in snap["registers"].items()}
                                    for phase, snap in snapshots.items()}
    result["restored_registers_equal_before"] = snapshots["before"]["registers"] == snapshots["restored"]["registers"]
    assert result["restored_registers_equal_before"]
    result["identity_unchanged"] = len({json.dumps(snap["identity"], sort_keys=True) for snap in snapshots.values()}) == 1
    assert result["identity_unchanged"]
    result["module_hashes_equal_before_after"] = (directory / "modules-before.sha256").read_bytes() == (directory / "modules-after.sha256").read_bytes()
    assert result["module_hashes_equal_before_after"]
    result["probe_hash_matches_stock"] = (directory / "probe-sha256.txt").read_text().split()[0] == PROBE_SHA
    assert result["probe_hash_matches_stock"]
    result["candidate_stderr_empty"] = not (directory / "precision-candidate.err").read_bytes()
    telemetry = list(csv.DictReader((directory / "telemetry.csv").open()))
    result["telemetry"] = {
        "n": len(telemetry),
        "sm_mhz": stats(float(r[" clocks.current.sm [MHz]"].split()[0]) for r in telemetry),
        "power_w": stats(float(r[" power.draw [W]"].split()[0]) for r in telemetry),
        "temperature_c": stats(float(r[" temperature.gpu"]) for r in telemetry),
        "caution": "Only four samples, about 100 ms apart; inadequate for kernel-level power or sustained thermal claims",
    }
    dmesg = (directory / "dmesg-final.txt").read_text()
    result["dmesg"] = {"xid_line_count": len(re.findall(r"^.*\bXid\b.*$", dmesg, re.M)),
                        "contains_earlier_initialization_failures": "RmInitAdapter failed" in dmesg,
                        "caution": "Historical log includes prior experiments; not a clean stage-delimited health record"}
    summary["stages"][stage] = result

assert all(r == resources_seen[0] for r in resources_seen)
summary["all_resources_unchanged"] = resources_seen[0]
summary["validation"] = {
    "launches_including_warmups": len(all_rows),
    "total_reported_exact_checked_elements": sum(r["checked_elements"] for r in all_rows),
    "sentinel_runs": 9, "sentinel_elements_per_run": 512,
    "all_device_records": "RTX 4090, cc 8.9, 128 SM; driver API 12090, runtime 12080",
    "actual_output_arrays_saved": False,
    "precision_limit": "Exact check validates these dyadic inputs. Dedicated precision-sensitive sentinel covers FP16 inputs with FP32 accumulation only, not BF16 or TF32.",
}
sass = (STOCK / "precision_cycles_probe.sass").read_text()
functions = re.split(r"\s+Function : ", sass)[1:]
summary["sass"] = {f.splitlines()[0].strip(): dict(Counter(re.findall(r"\bHMMA\.[A-Z0-9.]+", f)))
                   for f in functions}
summary["sass_caveat"] = "SASS is saved stock disassembly tied to the same recorded binary hash; no separate candidate disassembly or candidate binary bytes were supplied in these stage folders. Static instruction occurrences are not dynamic operation counts."
summary["limitations"] = [
    "One physical GPU in a passthrough environment; one short before/candidate/restored sequence per stage, not independent replication.",
    "This is register-only repeated MMA throughput with periodic result consumption, not a GEMM/application benchmark or long duration stability test.",
    "Per-SM rate includes barrier/scheduling/loop/reset overhead. It measures delivered dense mathematical FLOPs per SM clock, not an isolated hardware peak.",
    "BF16 and TF32 use exact dyadic throughput checks but lack a dedicated precision-sensitive accumulation sentinel; FP32 accumulation is additionally evidenced by SASS.",
    "No raw per-block timings or output arrays are saved, so the auditor can verify source logic and summary consistency but cannot recompute every timing span or element result.",
    "Unchanged on-disk kernel module hashes do not prove that every runtime state, firmware byte, or loaded module memory was unchanged.",
    "Restoration demonstrates saved selector/readout equality and baseline throughput after restoration; it is not a power-cycle persistence test.",
    "The evidence does not establish the sole causal mechanism of the selector/readout relationship.",
]
paths = [SOURCE, STOCK/"BINARY_SHA256SUMS", STOCK/"precision_cycles_probe.sass", STOCK/"precision_cycles_probe.resources.txt"]
paths += sorted(path for path in EVIDENCE.rglob("*") if path.is_file())
for path in paths:
    summary["input_sha256"][str(path.relative_to(ROOT))] = hashlib.sha256(path.read_bytes()).hexdigest()
(OUT / "precision_audit.json").write_text(json.dumps(summary, indent=2) + "\n")

lines = [
    "# Offline RTX 4090 precision/throughput audit", "",
    "The saved evidence supports approximately 1.887× (+88.7%) higher delivered dense FP16/BF16 MMA throughput with FP32 accumulation for `ss0` and `both`, while preserving the tested outputs. The FP16 accumulation control is unchanged. `ss1` alone leaves those modes unchanged and raises TF32 throughput instead. This is evidence for the tested short microbenchmark, not a general application or stability claim.", "",
    "Warmup samples are excluded below. Each stock reference pools the before and restored samples from the same stage. Rates are mathematical FLOP per SM clock, counting each multiply-add as two operations.", "",
    "| Stage | Mode | Stock median | Candidate median | Candidate/stock | Candidate dense TFLOP/s |",
    "|---|---|---:|---:|---:|---:|",
]
for stage, data in summary["stages"].items():
    for mode in MODES:
        c = data["comparisons"][mode]
        lines.append(f"| {stage} | {mode} | {c['bracketing_stock_per_clock']['median']:.3f} | {c['candidate_per_clock']['median']:.3f} | {c['candidate_over_stock_per_clock']:.6f}× | {c['candidate_tflops']['median']:.3f} |")
lines += ["", "## What the checks establish", "",
    "- The source uses dense `mma.sync` with 16×8×16 tiles for FP16/BF16 and 16×8×8 for TF32. 1,024 blocks × 4 warps × 4 chains × 8,191 iterations × 4,096 FLOP gives 549,688,705,024 FLOP per FP16/BF16 launch; TF32 has exactly half. Reported TFLOP/s agrees with these counts and event times. Saved SASS contains the corresponding HMMA formats and loop instructions; no sparse path is involved.",
    "- All 156 launches report 2,097,152 exactly checked finite outputs each (327,155,712 checks total). Source compares every result to `iters × 2^chain / 256` (or `/512` for TF32), using exact equality. The chosen powers of two and 256-MMA reset cadence keep the exercised arithmetic exact and finite. The output arrays themselves were not saved.",
    "- Every one of nine FP32 precision sentinel runs checked 512 outputs: FP32 produced exactly 1,025.00390625 while the FP16 accumulator produced 1,024. The 1.00390625 separation rules out accidental FP16 accumulation for that FP16-input test. BF16/TF32 do not have an equivalent dedicated sentinel in this probe.",
    "- The first FP16 pair is warmup. Subsequent samples use ABBA groups (two groups in each stock phase, three candidate groups). Normalizing each group against the FP16 control gives the same uplift as the direct per-clock comparison. BF16/TF32 each have three samples per phase, collected afterward rather than ABBA-paired against the control.",
]
for stage, data in summary["stages"].items():
    lines.append(f"- `{stage}` paired FP16+FP32/control uplift: {data['paired_control_normalized_uplift']:.6f}×. Restored/before rates: " + "; ".join(f"{mode} {data['comparisons'][mode]['restored_over_before_per_clock']:.6f}×" for mode in MODES) + ".")
lines += [
    "- Every launch used all 128 SMs with eight blocks each. Kernel resources are identical across all phases: FP16 accumulation uses 40 registers, other modes 46, all use 512 bytes shared memory. Reported occupancy maxima are 12/10 blocks per SM, above the requested eight.",
    "- All three probe hashes match saved stock SHA-256 `" + PROBE_SHA + "`. All four on-disk NVIDIA module hashes match before/after in each stage. Device identities and driver/runtime records remain consistent.",
    "- Each restored snapshot equals its before snapshot for all recorded registers, and all four throughput modes return to their corresponding baseline. Saved NVIDIA status reports the same driver (575.51.03), VBIOS (95.02.3C.00.4E), and GPU UUID. Recovery logs include intermediate cleanup attempts followed by explicit successful stock checks.",
    "", "## Limits", "",
] + ["- " + x for x in summary["limitations"]] + [
    "- Telemetry has only four samples per candidate stage, all at 2,520 MHz, with 37–44°C recorded. Power is sampled too coarsely to quantify energy efficiency or prove sustained behavior. The clock-derived throughput and unchanged FP16 control are stronger checks against a clock-only explanation.",
    "- Final dmesg snapshots contain earlier initialization failures from prior experiments; no Xid line is present, but these are not clean, stage-delimited health logs.",
    "", "The JSON summary records sample ranges, pairing, restoration/integrity checks, and SHA-256 of every input used. Reproduce with `python3 work/ada-volatile/audit/audit_precision.py` from the workspace.", "",
]
(OUT / "precision_audit.md").write_text("\n".join(lines))
print(json.dumps({stage: {mode: round(c["candidate_over_stock_per_clock"], 6)
                          for mode, c in data["comparisons"].items()}
                  for stage, data in summary["stages"].items()}, indent=2))
print("Wrote", OUT / "precision_audit.json", "and", OUT / "precision_audit.md")
