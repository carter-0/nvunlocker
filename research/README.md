# NVIDIA GPU unlock and arbitrage research archive

Collected 28 October 2026 from the GPU research conversations and their local experiment artifacts. This is an organized lab dump: working implementations, measurements, audits, failed probes, corrections, and ideas that were never tested. Collection did not run another GPU experiment.

The strongest results are tensor throughput increases on the RTX 3090, RTX 4090, L40 and RTX 5090; additional workstation and graphics capabilities on the 5090; and power/clock changes on a second L40. Neither A100 nor H100 gained usable VRAM. No experiment established additional physical SMs or L2 capacity.

## Read first

| Document | Contents |
|---|---|
| [Findings](FINDINGS.md) | Consolidated result table and the qualifications that matter |
| [3090 and 4090](notes/consumer-ampere-ada.md) | Tensor results, Booter access, numerical checks and recovery limits |
| [L40](notes/l40.md) | Tensor formats, startup faults, 350 W and 2520 MHz work, retirement |
| [5090](notes/rtx5090.md) | Tensor, FP8, sharing, graphics, OpenCL and extended retention |
| [A100](notes/a100.md) | Both SXM4 runs, SEC2 PL3, fuse/ring/HBM work and corrected interpretations |
| [H100](notes/h100.md) | PMU PL2, FSP, HBM identity, initialization and unsuccessful capacity work |
| [Topology and other attempts](notes/other-attempts.md) | AD102/AD103 expansion, ECC, SM120 experiments, research-only candidates |
| [Methods and implementation map](IMPLEMENTATIONS.md) | Where the actual code lives and how the mechanisms differ |
| [Chronology and corrections](CHRONOLOGY.md) | Order of results and conclusions superseded by later tests |
| [Sources and coverage](SOURCES.md) | Every collected conversation, historical agent and stored execution segment |
| [Publication notes](PUBLICATION.md) | Sanitization, checksums, bulky originals and remaining provenance gaps |
| [GitHub privacy audit](PRIVACY-AUDIT.md) | Final publication checks and what remains intentionally |

## Evidence layout

```text
evidence/files/oct18/outputs/   Curated experiment packages and their original READMEs
evidence/files/oct18/work/      Probe sources, disassemblies, audits and small captures
evidence/files/oct20/work/      Second A100 run and its detailed checkpoint
evidence/vm-backups/            Sanitized sources/data recovered from four VM backups
evidence/history/messages/     Historical assistant reports, including superseded reports
evidence/history/events.jsonl.gz
                              Deduplicated commands, outputs, file changes and searches
evidence/upstream-patches/     Local changes to reference/driver source trees
inventory/                    Thread, source, upstream and archive-member manifests
local-only/                   Original VM backups and large artifacts; Git-ignored
```

The archive includes 52 conversation/agent/execution records and 19,268 unique recorded experiment events. Those are provenance counts, not independent experiments: forks share history, and many events inspect the same result. Conversation titles are preserved, even where several conversations have the same title; IDs disambiguate them.

The source manifests inventory 5,316 files outside the separately recorded upstream trees. Four VM backups contribute additional recovered files. Every inventoried large/binary artifact is accounted for in the local originals: a byte-matched archive member or a deduplicated local file. Complete upstream checkouts are pinned separately. See [coverage](SOURCES.md) for the exact boundaries.

## How to use the dump

Read the consolidated notes before an older report: earlier claims about startup stability, queue direction, HBM pairing, ECC and cache gains were corrected. Follow each note's evidence links for sources and raw measurements. The archived code is pinned to specific cards, driver versions and layouts; it is historical implementation material, not the `nvunlocker` CLI's execution backend.

Run the archive's read-only integrity check from this directory:

```sh
python3 tools/verify_archive.py
```

The repository's Go CLI remains an inventory/planning scaffold. This archive supplies the missing experimental record; it does not turn `apply` or `install` into hardware-changing commands.
