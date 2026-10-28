# Methods and implementation map

The implementation record is under `evidence/`; the Go CLI in the repository root does not call these routines. No new hardware-writing code was created or executed during collection.

## Mechanisms

| Family | Working primitive | Resulting action | Lifetime demonstrated |
|---|---|---|---|
| GA102 / RTX 3090 | CMP-derived SEC2/Booter sequence opens selector access | Volatile tensor speed-select words | Tested FLR and original-driver handoff; physical power cycle untested |
| AD102 / RTX 4090 | Protected-access/Booter work; curated tensor scripts assume already-open mask | Volatile selectors and validated tensor rates | Restore/reapply and driver handoff; package is not a general cold-start bootstrap |
| AD102 / L40 | Temporary Booter module opens access | Tensor selectors; later separate proprietary RM power/clock changes | Tested controlled reset/reload paths; startup faults retained in record |
| GB202 / RTX 5090 | Shared VFE table substitution + ordinary PMU object updates | PMU-origin selectors/feature words and optional LTC access permissions | Changes survived tested driver reloads and multiple VM reboots; physical power cycle untested |
| GA100 / A100 second run | CMP-derived SEC2 Booter PL3 write | Known permission changes and bounded fuse/ring/HBM probes | Access succeeded, memory capacity did not increase |
| GH100 / H100 | PMU VFE PL2 register writer; limited PMU→FSP messaging | Scratch/read-permission/control probes | PL3 fuse/routing boundary remained; memory capacity did not increase |

PL2/PL3 denote access privilege. L2 in the 5090 retention notes denotes cache. The similarly worded old conversations refer to different things.

## Code entry points

| Purpose | Location |
|---|---|
| 3090 bootstrap / restore / selectors / benchmark | [Curated package](evidence/files/oct18/outputs/rtx3090-tensor-unlock/) |
| 4090 guarded stage runner / restore / validation | [Curated package](evidence/files/oct18/outputs/rtx4090-tensor-unlock/), [working Ada tree](evidence/files/oct18/work/ada-volatile/) |
| AD102 bootstrap candidate and full remote experiment record | [4090 VM backup extraction](evidence/vm-backups/rtx4090/) |
| L40 bootstrap and build patch | [Tensor package](evidence/files/oct18/outputs/l40-tensor-unlock/) |
| L40 corrected lifetime/reference validation | [Validation sources](evidence/files/oct18/outputs/l40-tensor-unlock/validation-source/) |
| L40 power patch / runtime ceilings / restore | [Power package](evidence/files/oct18/outputs/l40-power-unlock/) |
| 5090 VFE bootstrap / PMU transport / controller | [PMU package](evidence/files/oct18/outputs/rtx5090-tensor-unlock/pmu-unlock/) |
| 5090 combined tensor/workstation/graphics manager | [Extended package](evidence/files/oct18/outputs/rtx5090-next-step/) |
| 5090 LTC access and application retention | [L2 package](evidence/files/oct18/outputs/rtx5090-next-step/l2/) |
| 5090 stock-capability examples | [Host cache](evidence/files/oct18/outputs/rtx5090-next-step/l2/host-cache/), [fetch promotion](evidence/files/oct18/outputs/rtx5090-next-step/l2/promotion/), [access counters](evidence/files/oct18/outputs/rtx5090-next-step/access-counters/) |
| 5090 most complete final implementation snapshot | [Retired VM backup extraction](evidence/vm-backups/rtx5090/) |
| AD102 topology source rewrites / probes | [Working tree](evidence/files/oct18/work/ad102-topology/), [upstream patches](evidence/upstream-patches/) |
| AD103 topology probes | [Working tree](evidence/files/oct18/work/ad103-topology/) |
| A100 first-run primitives/probes | [First-run tree](evidence/files/oct18/work/a100-hbm-sixth/) |
| A100 second-run SEC2 variants / one-shot runners / firmware analysis | [Second-run tree](evidence/files/oct20/work/), [checkpoint](evidence/files/oct20/work/a100-second-checkpoint.md) |
| H100 FSP/PMU transport / HBM / identity / FRTS / recovery | [Working tree](evidence/files/oct18/work/h100-hbm/) |
| General disassembly and cross-generation validation | [Cross-generation work](evidence/files/oct18/work/crossgen-validation/), [architecture work](evidence/files/oct18/work/arch-source-audit/) |

## Reconstructing a run

Use the curated package README first, then its matching raw captures. Older and later packages may pin different cards/driver branches. Identity checks in the scripts are part of the implementation, not placeholders to remove.

The original READMEs record compiler commands and remote paths. Typical benchmark targets were `sm_86` on 3090, `sm_89` on Ada, and `sm_120`/`sm_120a` on 5090, with the captured CUDA/cuBLAS versions. Sources and original hashes are provided; large NVIDIA modules/libraries/firmware are normally inventoried or remain in local-only backups rather than bundled in the public tree.

For commands or file edits whose standalone artifact is absent, search `evidence/history/events.jsonl.gz`. Each record supplies a thread/turn/ordinal and the available command, exit status, output or file diff. Tool output was already truncated in some original captures; a saved zero exit code or successful RPC is not automatically a measured feature result.

```python
import gzip, json

with gzip.open('evidence/history/events.jsonl.gz', 'rt') as stream:
    for line in stream:
        record = json.loads(line)
        if record['thread_id'] == '01a15732-8390-7053-8ab4-561383bf977d':
            event = record['event']
            if event['type'] == 'commandExecution':
                print(record['ordinal'], event.get('command'))
```

This is an inspection example, not a replay runner. Collection intentionally created no aggregate command that launches all historical scripts.

## Measurement conventions

- Dense floating-point rates count multiply plus add as two operations. Integer results are TOPS; sparse “dense-equivalent” rates count the corresponding zero-containing matrix and remain labeled sparse.
- Input format, accumulator precision and output storage format are separate. FP32 scalar arithmetic is separate from FP16/BF16 tensor operations with FP32 accumulation.
- Clock-normalized instruction loops diagnose issue-rate restrictions. Complete GEMMs include kernel data movement/overhead; they need not show the same gain.
- Keep clock targets versus sampled clocks separate; boost/power droop occurred. Do not combine a short cold timing with a warm sustained result as a matched pair.
- Full-output checks, sampled CPU entries and sampled outputs during stress are different validation strengths. The notes retain the actual counts.
- Driver queries, register readbacks, advertised attributes, functional exports and end-to-end transfers are progressively different evidence. In particular DMA-BUF/GDRCopy success does not establish a network RDMA or multi-GPU path.

## Reset and persistence observations

Restoring throughput, restoring original selector words, restoring an access mask, reloading a driver, FLR, VM reboot and physical power cycling are different operations. Several permissions/selectors survived tested reset paths. Some faults survived guest reboots. A script that restores performance did not necessarily restore every security permission. The reports state which lifetime was measured; none establishes universal persistence across drivers/cards/physical power cycles.
