#!/usr/bin/env python3
"""RTX 4090 identity adapter for the read-only NVIDIA RM issue-rate query."""

from pathlib import Path
import query_rates


def verify_identity(args):
    base = Path("/sys/bus/pci/devices") / args.bdf
    actual = {
        "vendor": (base / "vendor").read_text().strip().lower(),
        "device": (base / "device").read_text().strip().lower(),
        "subsystem_vendor": (base / "subsystem_vendor").read_text().strip().lower(),
        "subsystem_device": (base / "subsystem_device").read_text().strip().lower(),
        "driver": (base / "driver").resolve().name,
    }
    expected = {
        "vendor": "0x10de",
        "device": "0x2684",
        "subsystem_vendor": "0x196e",
        "subsystem_device": "0x13b3",
        "driver": "nvidia",
    }
    if actual != expected:
        raise RuntimeError(f"GPU identity mismatch: {actual!r}")
    smi = query_rates.command_output(
        [
            "nvidia-smi",
            "--query-gpu=uuid,memory.total,driver_version",
            "--format=csv,noheader,nounits",
        ]
    )
    if len(smi.splitlines()) != 1:
        raise RuntimeError("this package requires exactly one NVIDIA GPU")
    fields = [field.strip() for field in smi.split(",")]
    if fields != [args.uuid, str(args.memory_mib), args.driver]:
        raise RuntimeError(f"nvidia-smi identity mismatch: {fields!r}")
    return {
        **actual,
        "bdf": args.bdf,
        "uuid": fields[0],
        "memory_mib": int(fields[1]),
    }


def validate_rates(rates, expectation):
    if expectation == "full":
        if not all(entry["value"] == 0 for entry in rates.values()):
            raise RuntimeError(f"not all issue rates are full: {rates!r}")
        return
    # AD102 GeForce stock profile observed through RM: FP32-accumulating
    # half MMA plus the IMLA2 and IMLA4 classes are issued at half rate.
    half_rate = {"fmla32", "imla2", "imla4"}
    for name, entry in rates.items():
        expected = 1 if name in half_rate else 0
        if entry["value"] != expected:
            raise RuntimeError(f"unexpected stock RTX 4090 rate for {name}: {rates!r}")


query_rates.verify_identity = verify_identity
query_rates.validate_rates = validate_rates
raise SystemExit(query_rates.main())
