#!/usr/bin/env python3
"""Read LibOS v2 packed records without requiring the stripped format ELF.

Implements the documented ring layout and backward traversal in NVIDIA's
libos_log.h / liblogdecode.c.  It intentionally does not invent format text.
"""
import argparse
import hashlib
import json
import pathlib
import struct

TASKS = {1: "KRNL", 2: "INIT", 3: "RM", 4: "INTR", 5: "VGPU", 6: "MNOC", 7: "DEBUG", 8: "ROOT"}
TARGETS = {0x2971F0: "SM selector 0 consumer", 0x297208: "SM selector 1 consumer"}


def parse(path):
    data = pathlib.Path(path).read_bytes()
    if len(data) < 80 or (len(data) - 72) % 8:
        raise ValueError("invalid LibOS NVLOG size")
    arch, impl, version, build_len = struct.unpack_from("<4I", data)
    flags = struct.unpack_from("<I", data, 64)[0]
    if version != 2 or not flags & 1 or build_len > 32:
        raise ValueError(f"unsupported header: version={version}, flags={flags:x}")
    prefix = data[16:24].split(b"\0")[0].decode("ascii")
    words = struct.unpack_from(f"<{(len(data)-72)//8}Q", data, 72)
    put, ring = words[0], words[1:]
    earliest, cursor = max(0, put - len(ring)), put
    records, stop = [], None
    while cursor > earliest:
        if cursor - earliest < 2:
            stop = "partial oldest record"
            break
        timestamp = ring[(cursor - 1) % len(ring)]
        token = ring[(cursor - 2) % len(ring)]
        count, task, relative_va = (token >> 48) & 0xFF, token >> 56, token & ((1 << 48) - 1)
        if not 2 <= count <= 22 or task not in TASKS:
            raise ValueError(f"invalid packed metadata at ring counter {cursor-2}: {token:016x}")
        if cursor - count < earliest:
            stop = "partial oldest record"
            break
        args = [ring[i % len(ring)] for i in range(cursor-count, cursor-2)]
        rec = {"start_counter": cursor-count, "total_words": count,
               "task_id": task, "task": TASKS[task], "metadata_token": f"0x{token:016x}",
               "metadata_relative_va": f"0x{relative_va:x}",
               "timestamp": timestamp, "args": [f"0x{x:016x}" for x in args]}
        # The RM emitter was statically verified to use this exact base.
        if task == 3:
            rec["metadata_va"] = f"0x{relative_va + 0x20000000:x}"
        if task == 3 and relative_va in TARGETS:
            rec["known_site"] = TARGETS[relative_va]
        records.append(rec)
        cursor -= count
    records.reverse()
    return {"file": pathlib.Path(path).name, "sha256": hashlib.sha256(data).hexdigest(),
            "arch": arch, "impl": impl, "version": version, "flags": hex(flags),
            "task_prefix": prefix, "build_id": data[32:32+build_len].hex(),
            "put": put, "ring_words": len(ring), "oldest_counter": earliest,
            "stop": stop, "records": records}


def main():
    p = argparse.ArgumentParser()
    p.add_argument("directory", type=pathlib.Path)
    p.add_argument("--output", type=pathlib.Path)
    opts = p.parse_args()
    results = [parse(f) for f in sorted(opts.directory.glob("*.bin"))]
    output = json.dumps(results, indent=2) + "\n"
    (opts.output or opts.directory / "records.json").write_text(output)
    for item in results:
        targets = [r for r in item["records"] if "known_site" in r]
        print(f'{item["file"]} {item["task_prefix"]}: {len(item["records"])} records / {item["put"]} words; targets={targets}')


if __name__ == "__main__":
    main()
