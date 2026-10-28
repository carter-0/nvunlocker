# Local recovery/commit review

Scope: read the seven requested local scripts; do not change them or access a GPU/VM. Existing open mask is a precondition. No claim is made about restoring that mask.

## Actionable findings

1. **Failed service can be accepted as committed** (`restore_unless_committed.sh:5–9`, `run_stage.sh:57`). The wrapper tests only the invocation marker and the current GPU snapshot/identity. It ignores `SERVICE_RESULT`, `EXIT_CODE`, and `EXIT_STATUS`. A timeout or kill after the marker has been created can therefore take the success path and retain the candidate state. The marker redirection creates the file before writing, and its contents are not checked. Require a successfully exited service before honoring the marker; all other outcomes should invoke restoration. The inert local test in `test_commit_guard.py` records the audited source SHA and demonstrates the behavior for success, timeout/killed/15, and exit-code/exited/1. It replaces all GPU/system commands with local shims.

2. **Recovery and the next run are not mutually excluded** (`run_stage.sh:14–15`, `restore.sh:6–7`). A stage holds `run.lock`; restoration holds a different `recovery.lock`. After the main process exits, another stage can acquire `run.lock` while the previous unit's `ExecStopPost` restores the device. Likewise a manual restore can overlap an active stage. Either guarantee at the service/orchestrator layer that a previous unit, including its stop hook, has fully finished before another run begins, or arrange shared/reentrant locking. Merely observing the main PID's exit is insufficient.

3. **The final commit snapshot precedes final module/service actions** (`restore_unless_committed.sh:8–16`). The wrapper verifies the selector state, then loads three modules and starts persistence, then prints `COMMIT_PASS`. A final snapshot after these actions would make the committed-state assertion current at the point of success. This is a verification gap; no mutation from those operations is demonstrated by the saved evidence.

## Invariants and limitations

- Hardware identity, known preimages, driver-unloaded state, open-mask precondition, aligned offsets, and readback all gate selector writes. Stock restoration intentionally accepts an unknown preimage. No explicit write targets the mask or firmware.
- Once the stage can mutate GPU state, an EXIT handler is installed. Failed validation does not create a commit marker. The handler calls restoration, and the stop hook supplies an independent retry. A failed write/readback is therefore followed by a restoration attempt.
- Restoration is fail-closed if the NVIDIA module cannot be removed: it exits before the selector writer. That protects against concurrent driver access, but it also means recovery is not guaranteed while a client pins the driver.
- `restore.sh` contains bounded retries, but its aggregate worst-case timeout is over 200 seconds (lock, three unload attempts, reset, four reloads, persistence startup, health query). The systemd service's `TimeoutStopSec` must accommodate the recovery hook. No unit definition was supplied in the reviewed files, so this bound cannot be confirmed here.
- `verify_snapshot.py` verifies identity and both words, not derived feature readout or throughput. `verify_rates.py` supplies a useful threshold guard for `both`, and the hashed precision probe itself enforces numerical correctness. Its assertions can be disabled by `PYTHONOPTIMIZE`/`python -O`; the service environment should keep optimization off or the verifier should use explicit checks.
- Hashing `modinfo` paths checks the on-disk modules selected by the current lookup. It does not independently hash already loaded module memory. This is consistent with an on-disk integrity claim.
- Full validation compares the runtime/library fingerprint against the chosen baseline before running the sustained work. A rejected historical baseline therefore does not lead to a commit, and replacing it with a fresh matching baseline is supported by the pipeline.

The first two findings can affect recovery/commit semantics. The other items bound the reproducibility claims or suggest stricter final verification.
