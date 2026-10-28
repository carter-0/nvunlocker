#!/usr/bin/env python3
"""CPU-only negative controls for the evidence and SASS acceptance gates."""
from __future__ import annotations

import copy
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import make_unit_overlay as overlay

HERE = Path(__file__).resolve().parent


class ValidationTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.addCleanup(self.temp.cleanup)

    def run_tool(self, script: str, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run([sys.executable, str(HERE / script), *args], text=True, capture_output=True)

    def rows(self) -> list[dict]:
        result = []
        for index, mode in enumerate(("plain", "unit_scale")):
            filename = f"output-{index}.bin"
            (self.root / filename).write_bytes(bytes(128 * 128 * 4))
            result.append(dict(
                test="fp8_gemm", mode=mode, device="fixture", cc="12.0", sms=1,
                driver=12080, runtime=12080, m=128, n=128, k=128, seed=1,
                warmup=1, iterations=1, flops_per_gemm=2 * 128**3,
                input_a_fnv1a64="0x00", input_b_fnv1a64="0x00", output_fnv1a64="0x00",
                output_elements_checked=128**2, nonfinite_outputs=0,
                total_event_ms=1, average_ms=1, tflops_dense=2 * 128**3 / 1e9,
                timed_start_unix_ns=1, timed_end_unix_ns=2,
                output_file=filename, host_reference_enabled=True,
                host_reference_kind="full",
                host_reference_elements_checked=128**2,
                host_reference_bit_mismatches=0, host_reference_max_abs_error=0,
            ))
        return result

    def summarize(self, rows: list[dict], kind: str = "correctness") -> subprocess.CompletedProcess[str]:
        path = self.root / "results.jsonl"
        path.write_text("".join(json.dumps(row) + "\n" for row in rows))
        return self.run_tool("summarize.py", "--kind", kind, str(path))

    def test_complete_outputs_pass(self) -> None:
        result = self.summarize(self.rows())
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["output_elements_checked_per_run"], 128**2)

    def test_bad_flop_count_rejected(self) -> None:
        rows = self.rows()
        for row in rows:
            row["flops_per_gemm"] *= 2
        self.assertNotEqual(self.summarize(rows).returncode, 0)

    def test_incomplete_reference_rejected(self) -> None:
        rows = self.rows()
        rows[1]["host_reference_elements_checked"] -= 1
        self.assertNotEqual(self.summarize(rows).returncode, 0)

    def test_raw_corruption_rejected_with_unchanged_reported_hash(self) -> None:
        rows = self.rows()
        with (self.root / rows[1]["output_file"]).open("r+b") as stream:
            stream.write(b"\x01")
        self.assertNotEqual(self.summarize(rows).returncode, 0)

    def test_truncated_output_rejected(self) -> None:
        rows = self.rows()
        (self.root / rows[1]["output_file"]).write_bytes(b"")
        self.assertNotEqual(self.summarize(rows).returncode, 0)

    def test_fake_throughput_rejected(self) -> None:
        rows = self.rows()
        rows[1]["tflops_dense"] *= 2
        self.assertNotEqual(self.summarize(rows).returncode, 0)

    def test_performance_requires_abba(self) -> None:
        rows = self.rows()
        for row in rows:
            row["host_reference_kind"] = "tile_sample"
            row["host_reference_elements_checked"] = 1
        abba = [rows[0], rows[1], copy.deepcopy(rows[1]), copy.deepcopy(rows[0])]
        self.assertEqual(self.summarize(abba, "performance").returncode, 0)
        self.assertNotEqual(self.summarize(abba[:3], "performance").returncode, 0)
        abba[0]["host_reference_enabled"] = False
        self.assertNotEqual(self.summarize(abba, "performance").returncode, 0)

    def test_sass_mixed_or_unequal_mma_rejected(self) -> None:
        plain = self.root / "plain.sass"
        unit = self.root / "unit.sass"
        plain.write_text("/*0100*/ QMMA.16832.F32.E4M3.E4M3 R0, R1;\n")
        unit.write_text("/*0100*/ QMMA.SF.16832.F32.E4M3.E4M3.E8 R0, R1;\n")
        self.assertEqual(self.run_tool("audit_sass.py", str(plain), str(unit)).returncode, 0)
        unit.write_text(unit.read_text() * 2)
        self.assertNotEqual(self.run_tool("audit_sass.py", str(plain), str(unit)).returncode, 0)
        unit.write_text(plain.read_text() + unit.read_text())
        self.assertNotEqual(self.run_tool("audit_sass.py", str(plain), str(unit)).returncode, 0)

    def test_overlay_is_narrow_and_requires_pin(self) -> None:
        source = self.root / "source.hpp"
        target = self.root / "overlay.hpp"
        original = "before\n" + overlay.STRUCT_MARKER + "\n" + overlay.OLD_ASM + "\n" + overlay.NEXT_MARKER + "\nafter\n"
        source.write_text(original)
        self.assertNotEqual(self.run_tool("make_unit_overlay.py", str(source), str(target)).returncode, 0)
        result = self.run_tool("make_unit_overlay.py", str(source), str(target), "--allow-unpinned")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(target.read_text(), original.replace(overlay.OLD_ASM, overlay.NEW_ASM))
        self.assertEqual(source.read_text(), original)


if __name__ == "__main__":
    unittest.main()
