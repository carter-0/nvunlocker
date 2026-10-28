# Local recovery/commit review, version 2

The revised local scripts address the prior false-commit and overlap findings. The inert post-stop tests pass all 17 cases: only a clean, successful service with a matching active invocation and valid marker commits; failed owned runs restore; stale or missing owners exit before GPU commands. No blocking issue was found in the reviewed revision. This is a local control-flow review, not a hardware recovery test.

## Checks and changes

| Prior issue | Reviewed result |
|---|---|
| Marker accepted after service timeout/failure | The wrapper requires `SERVICE_RESULT=success`, `EXIT_CODE=exited`, and `EXIT_STATUS=0`. Timeout, failed exit, and missing service result all enter restoration. |
| Recovery and stages used independent locks | Stage, restore, and post-stop now use `run.lock`. The stage exports `AD102_RUN_LOCKED=1` with fd 8 inherited by its restore child. The post-stop wrapper reacquires the lock and checks active ownership after acquisition. |
| Old stop hook could affect a newer run | `active-invocation` is written while holding the run lock. A mismatched/missing owner is skipped before GPU checks/actions in the post-stop wrapper. Restore performs the same ownership check after acquiring or validating its lock. |
| Final commit check preceded module/persistence startup | The wrapper rereads and verifies both selectors, and runs a final `nvidia-smi -L`, after normal modules and persistence startup. Failure at startup or either final verification enters restoration. |
| Some service operations were unbounded | Stop and mask now use 20-second timeouts. The specified 600-second stop timeout accommodates the run-lock wait plus ordinary bounded recovery commands. It does not guarantee recovery from a kernel/hardware hang. |
| Rate assertions could be optimized away | The verifier uses explicit `require` checks. Under `python -O`, saved good evidence passes and a low-rate fixture fails with `RATE_FAIL`. |

All seven scripts pass syntax compilation. Source hashes and optimized-verifier outcomes are recorded in `recovery_review_v2.json`.

## Inert test coverage

`test_commit_guard_v2.py` runs the actual revised wrapper with a temporary root and local command shims. The restoration stub verifies the exported lock flag and inherited fd 8. Tests cover clean success; timeout; nonzero exit; missing service result; absent marker; stale/missing ownership; module/persistence startup failure; initial read/verification failure; final read/verification failure; final health failure; driver mismatch; and UUID mismatch. The full call traces and source hash are in `commit_guard_test_v2.json`.

The flock shim checks descriptor inheritance but does not exercise real Linux mutual exclusion or contention. Restoration is stubbed, so no GPU, driver, systemd service, or remote host is touched. The v1 failure results remain in `commit_guard_test_v1.json` and the initial review is preserved as `recovery_review_v1.md`.

## Remaining boundaries

- Existing open mask remains a precondition; the scripts neither open it nor claim to restore it. The selector writer still checks physical identity, a known non-stock preimage, driver-unloaded state, aligned offsets, and write readback.
- The expected transient service must actually install this post-stop wrapper, retain normal control-group cleanup, and use the specified stop timeout. The reviewed script files do not include that service unit definition.
- Driver unload failure is reported rather than followed by writes with a loaded driver. Recovery may therefore require external intervention if a client keeps the driver pinned; this is preferable to violating the writer's precondition.
- The already-stock fast path in `restore.sh` checks the words before loading missing modules/starting persistence. The main stage checks stock again after its restore call; the standalone fast path itself has no second snapshot after startup. No state change from these startup operations is established by current evidence.
- Module hashes describe on-disk files returned by `modinfo`, not loaded module memory. The hardware writer and broader runtime controls are otherwise unchanged by this revision.

Re-run the inert suite with `python3 work/ada-volatile/audit/test_commit_guard_v2.py`. Review the source hash in the JSON when comparing later revisions.
