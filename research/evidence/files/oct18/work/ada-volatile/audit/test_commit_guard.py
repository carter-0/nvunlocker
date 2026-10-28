#!/usr/bin/env python3
"""Exercise the commit wrapper with inert command shims; no GPU/remote access."""
from pathlib import Path
import hashlib
import json
import os
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "restore_unless_committed.sh"
results = []
source = SOURCE.read_text()
with tempfile.TemporaryDirectory(prefix="commit-guard-", dir=HERE) as tmp:
    root = Path(tmp)
    (root / "committed").mkdir()
    (root / "committed/mock-invocation.ok").write_text("mock evidence\n")
    (root / "restore.sh").write_text("#!/bin/bash\necho RESTORE_CALLED\n")
    wrapper = root / "wrapper.sh"
    wrapper.write_text(source.replace("root=/root/rtx4090-unlock/volatile-selectors", f"root={root}"))
    shims = root / "bin"
    shims.mkdir()
    commands = {
        "cat": "printf '%s\\n' 575.51.03",
        "timeout": "case \"$*\" in *nvidia-smi*) printf '%s\\n' GPU-147ee936-c7a6-9291-e31b-a100c9b275e5;; esac",
        "python3": ":",
        "modprobe": ":",
        "systemctl": ":",
    }
    for name, body in commands.items():
        p = shims / name
        p.write_text("#!/bin/bash\n" + body + "\n")
        p.chmod(0o755)
    for service_result, exit_code, exit_status in (("success", "exited", "0"), ("timeout", "killed", "15"), ("exit-code", "exited", "1")):
        env = {**os.environ, "PATH": str(shims) + ":/usr/bin:/bin", "INVOCATION_ID": "mock-invocation",
               "SERVICE_RESULT": service_result, "EXIT_CODE": exit_code, "EXIT_STATUS": exit_status}
        run = subprocess.run(["/bin/bash", str(wrapper)], env=env, capture_output=True, text=True, timeout=5)
        results.append({"service_result": service_result, "exit_code": exit_code, "exit_status": exit_status,
                        "returncode": run.returncode, "stdout": run.stdout.strip(), "stderr": run.stderr.strip()})
record = {"source": str(SOURCE), "source_sha256": hashlib.sha256(source.encode()).hexdigest(), "results": results}
print(json.dumps(record, indent=2))
(HERE / "commit_guard_test.json").write_text(json.dumps(record, indent=2) + "\n")
