# SS0 NVLOG replication: independent source review

No remaining blocking issue identified in the final reviewed snapshot. This is a source review only; this agent did not execute the trial or contact the VM. Source hashes are recorded in `ss0-nvlog-review-snapshot.json`.

The fixed `ss0_api.py` is byte-identical to the previously reviewed core (SHA-256 `5c4e4e7ee815bdc4844bd34b425815d38a7a7ca88af6b72bce3921eee07ca9bd`). It still restricts writes to address `0x82381c` and the two authorized test/original values.

## Ordering and attribution

The baseline precision probe and exact stock preimage READ32 precede `raw-before-request`. After that baseline capture, the program checks remaining budgets, records intent/time, and issues the single test WRITE32. `raw-immediately-after-request` begins immediately after the API-return timestamp and before the test readback or any post-request CUDA probe. Thus the explicit register operation between those capture hooks is only the test write. Snapshot collection itself remains a diagnostic operation, so it is not an assertion that a live logging ring is atomically frozen.

The final raw capture follows the guard's forced original-value restoration and the main client's confirming read, while the main RM client remains open. The restored precision probe also runs before that client closes. Capture start/end and request submit/return use the same process's monotonic clock, preserving their relative ordering.

## Lifetime and failure paths

Each capture now runs under a separate GNU `timeout --kill-after=1 4` wrapper. That wrapper retains its own timer if the main Python process is terminated. The main process additionally waits at most six seconds and has a process-group kill fallback. This fixes the initial version's detached-child lifetime gap, where only the main process owned the four-second timer.

Each native probe is bounded to three seconds. Main requires at least 25 seconds left in its conservative 40-second internal budget and 30 seconds on the guard before setting write intent. The outer main timeout remains 45 seconds with a three-second kill allowance, below the independent guard's 60-second deadline. After the request, nominal bounded capture/probe/guard-wait work totals at most 24 seconds using each capture's five-second timeout allowance; exceptional overruns fail the run and preserve the independent recovery path.

Guard state is published atomically. Its implementation matches the reviewed SS0 guard, including original-value writes after intent, recovery attempts after read errors, and refusal of an observed third value. The wrapper retains both-main-and-guard verification before skipping immediate recovery, pinned canonical probe/module hashes, live guard-property checks, unchanged-parameter checks, and bounded final diagnostics.

Capture failure stops normal measurement and enters restoration. A timed-out or incomplete capture must be interpreted as missing evidence, not an empty diagnostic ring or proof that no fault occurred.
