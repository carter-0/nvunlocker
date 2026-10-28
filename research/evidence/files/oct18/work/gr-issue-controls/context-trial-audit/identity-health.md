# Independent trial identity, ordering, and health audit

Reviewed only local files in
`work/rtx5090-unlock/cec0-context-throttle`. No GPU/VM access, loading, or
execution of the worker's source was performed. The prior source/ABI review in
`work/nv-launch-route/PROBE_AUDIT.md` was treated as authoritative as requested.
This note audits provenance, per-arm consistency, launch ordering and the raw
health snapshots. Timing/numerical recomputation is the parent auditor's scope.

## Integrity and artifact identity

The archive SHA-256 matches the expected value:
`82b65da42b3a840202b66c7f665844036f33ed135a3ba9ed93b164d059ce6ee0`.
All 464 regular archive members independently byte-match the extracted files.
No archive member was missing or mismatched.

All manifest entries verify against local bytes:

| Manifest | Entries checked | Missing | Mismatched |
|---|---:|---:|---:|
| EVIDENCE_SHA256SUMS | 411 | 0 | 0 |
| EXECUTED_SHA256SUMS | 6 | 0 | 0 |
| build/SHA256SUMS | 9 | 0 | 0 |

EVIDENCE_SHA256SUMS is not a manifest of every archive member. The remaining
archive members include the manifests themselves, TINYGRAD_COMMIT, build
metadata/SASS/resource/ELF/compiler logs, and the preserved v2 source. They are
covered by the verified archive hash and the archive-to-extraction comparison.

The four full arms preserve identical copies of `run_context.py`,
`native_cubin.py`, `native_probe.cu`, `audit_build.py`, and `build.sh`, and
identical `cubins.sha256` and `build-audit.json`. The eight cubin identities are
the final explicit-block-count v3 build in all arms. The source digest is
`c991bc42c8d84e93f3c82c78bdf2c39c28c7e14556ca735b18151c3693d3cbbd` and runner
digest is `ca9585506212906e60f88d98b962fd8c7d02932b37f5bff895190c1f4a361f0c`.
Every digest in `build/audit.json` also appears consistently in the verified
source/cubin material. This prevents mixing the earlier UFFMA or grid-builtin
build with the four final trial arms.

The retained pin is tinygrad
`ae0d6439cd82fbfd7b6e67a915d134f6b0869b73`. The wrapper supplies the same
`DEV=NVK+NV:CC`, `HCQ_RUNTIME_DEV=CPU:CLANG`, workspace clang-15, PYTHONPATH,
cache and temporary-directory selection for each invocation
(`trial_one.sh:21-27`). The runner explicitly checks DEV, the pin file, the
audit outcome and source/cubin hashes before device construction
(`run_context.py:56-75`). The full runtime environment and imported tinygrad
module hashes are not separately logged for each process; the evidence is
the common wrapper/source, pin, archived code and resulting interface checks.

## Per-arm method and geometry

| Arm | Recorded method_packet | Recorded throttle |
|---|---|---:|
| stock-full-1 | null | null |
| throttle0-full-1 | [0x200121ff, 0x0] | 0 |
| throttle1-full-1 | [0x200121ff, 0x1] | 1 |
| stock-full-2 | null | null |

The header decodes to INCR, count 1, subchannel 1, method word 0x1ff (byte
method 0x07fc). The helper supplies it to the process's CEC0 compute queue;
the retained result and audited helper agree. There is no hardware bit
readback or independent captured FIFO trace. A recorded packet plus a
fault-free run must not by itself be described as proof of hardware acceptance
or of a particular Tensor policy.

All result files report `arch=sm_120`, `iface=NVKIface`, and
`compute_class=0xcec0`. All identity/telemetry snapshots agree on:

- GPU UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`.
- PCI bus ID `00000000:00:07.0`.
- NVIDIA GeForce RTX 5090; driver `580.95.05`.
- One boot ID `83fbe159-4332-4ac7-b4bd-f9c9ff50bdd5` across all arms.

Each arm records 680 CTAs, 8191 iterations, 5 measured samples, 2 warmups,
and `smoke=false`. The common source launches `(680,1,1)` grids with
`(128,1,1)` blocks for each bench, and `(1,1,1)` grids for sentinels
(`run_context.py:79-89`). Each arm has 64 records and 64 raw files: 8 initial
loads, 16 warmups, and 40 measured launches. Each of the eight mode/sentinel
combinations occurs once at load, twice at warmup and five times at measure.

All 256 raw file lengths and raw SHA-256 fields agree with their records, and
all 256 trailing 64-byte canaries contain the expected A5 pattern. Numerical
payload digests are constant by mode across every arm and stage. Numerical
values and cycle/timing aggregation remain the separate arithmetic audit.

In both explicit arms, the method-start timestamp is later than the final
load-launch end; the method-end timestamp is earlier than the first warmup
start. All within-arm host launch intervals are ordered and nonoverlapping.
Each later arm starts after the previous arm's final telemetry. Thus the
recorded chronology agrees with load-all-programs, submit optional method,
warm, measure; it does not mix a pre-method load with the measured samples.

## Fresh process and teardown evidence

The retained wrapper starts a new `.venv/bin/python run_context.py` command
for each arm, under a 180-second shell timeout with a kill-after grace period
(`trial_one.sh:21-30`). All four exit-status files contain 0. Each run.log is
one completed JSON record whose output path and summary agree with its
result.json. There are no retained exceptions in the full-arm logs.

All before/after compute-app listings contain only the CSV header, and each
full nvidia-smi snapshot reports `Processes: None`. The source synchronizes
before completion and again in `finally`; process exit supplies ordinary OS
resource teardown. This is consistent evidence for separate process/context
arms and no residual compute workload.

The records do not include each runner PID, process start token, or context
handle, nor an explicit context-destroy acknowledgement. Consequently the
strongest precise wording is that the wrapper starts separate processes,
each exits successfully, and no residual compute process is reported. The
evidence is not a direct low-level context-lifecycle trace.

## Raw health consistency

Every before/after driver-parameter snapshot is byte-identical, both within
each arm and across all arms. SHA-256:
`d0c9e317f4f64289c08a8aa257e6ebe0d586f9c0be602051d7ae71232e68644a`.
The final-health parameter snapshot has the same bytes.

Every dmesg-after is an exact extension of dmesg-before; its appended bytes
equal the retained dmesg-new file. Each full arm adds four lines containing
`NVRM: kbifInitLtr_GB202: LTR is disabled in the hierarchy`. These lines also
occur before the method arms. Each next arm's before-log extends the previous
after-log by two more such lines. The final dmesg extends the last after-log
by five such lines. No newly added Xid, error, fault, assertion or timeout
line appears in these raw deltas. The health.json assertions agree with the
raw files; this finding is not based solely on the health.json flags.

All nvidia-smi before/after snapshots report the same identity, driver,
`GPU Recovery Action: None`, default compute mode, disabled persistence mode,
and no processes. Measurement telemetry consistently reports SM clock
2580 MHz, memory clock 14001 MHz and P0; temperatures progress from 41 to
43 C. Startup snapshots have other instantaneous clock readings, so the
experiment must not be described as using fixed clocks. No clock locking is
recorded by this wrapper.

The final-health snapshot likewise reports the same GPU/driver, no recovery
action and no processes. Its canonical-precision log reports zero FP32
sentinel error and the expected FP16 separation, with all direct sample
records present. The canonical executable digest is preserved as
`e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0`.
The executable itself and a separate canonical-run exit-status record are
not in this archive, so that digest and successful output are retained
reports rather than independently rehashed executable bytes here.

## Scope of supported claims

No identity, manifest, per-arm geometry, packet-recording, ordering, teardown
snapshot or raw health inconsistency was found for the four full trials.
The evidence supports comparing these identical-cubin trial arms. It does
not, without the independent functional/timing analysis, prove that hardware
accepted a method, reveal a default bit value, show intrinsic issue cadence,
or establish that all possible firmware/module/system-library state was
unchanged. The ordinary recorded driver parameters and status remained
consistent, with the LTR messages explicitly accounted for.
