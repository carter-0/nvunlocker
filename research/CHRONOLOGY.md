# Chronology and corrections

Dates below follow the saved October 2026 records; many workspaces were shared by several forks. Unique thread/turn IDs and artifacts are better provenance than a directory timestamp alone.

| Phase | Work and result |
|---|---|
| 18 October: initial arbitrage survey | CMP-derived feature restrictions and candidate hardware researched; 3090 selected for a real run. |
| 18 October: RTX 3090 | Booter port, measured tensor gain, restore/reapply, independent references and sustained sampling completed. |
| 18 October: Ada/Blackwell fork | 4090 tensor result validated; 5090 early direct controls and FP8 unit-scale workaround studied. Architecture/numerical audits ran in historical worker threads. |
| 18 October: L40 fork | AD102 bootstrap transferred; native tensor formats accelerated. More extensive validation exposed startup/cleanup faults and required a corrected lifetime sequence. |
| 18–19 October: 5090 PMU breakthrough | Legacy VFE descriptor supplied stock-PMU writes; matched FP16/BF16/TF32 accumulation tests, restore/reapply and BF16 workload comparisons passed. |
| 18–19 October: topology branches | AD102 and AD103 hidden-SM attempts reached privileged access/source/mask experiments but repeatedly stalled initialization; no extra operational SMs. |
| 19 October: L40 replacement | Earlier frontier failure required a replacement card. Temporary proprietary RM patch enabled 350 W; later allowance + runtime ceilings enabled 2520 MHz. |
| 19 October: 5090 feature continuation | Helper cleanup, workstation sharing, smooth-line graphics, selected GL features, sparse/ordinary FP8 coverage, OpenCL tuning and L2 retention explored. Many negative ECC/cache/shared-memory/encoding tests retained. |
| 19 October: first A100 / H100 | Extra-HBM hypotheses tested. PMU access and diagnostic/firmware routes improved; no capacity increase. |
| 19 October: retired VM closeouts | L40 and 5090 restored to stock and their full local backups verified before remote files were removed. |
| 20 October onward: second A100 | Another SXM4 sample; CMP-derived SEC2 PL3, six-site map extraction, RIR/ring/bridge/FWSEC work and successive corrections. Remained 80 GiB. |
| 20–23 October: synthesis and context | Progress summary, throttled-GPU/used-price tables, hypothetical cluster research, L40 rental research, and the Go inventory/planning scaffold. |
| 28 October: this collection | Indexed sidebar-visible and historical execution records, recovered VM backup contents, gathered code/data and wrote this consolidated archive. No GPU experiments rerun. |

## Corrections carried forward

| Earlier interpretation | Later evidence / current wording |
|---|---|
| Near-2× native tensor gain implies near-2× application gain | GEMM gains vary sharply with shape, warmup, power and library kernel; retain actual workload tables. |
| 4090 package is a universal unlocker | The curated tensor scripts assume an already-open mask. Separate bootstrap/source research exists, but cold-start qualification is not universal. |
| First L40 startup sequence is stable | Repetitions produced Xid 62. A corrected retained-active-context/lifetime harness passed its bounded run; old helper reliability stayed unresolved. |
| Correct arithmetic stress means whole-system stability | Two L40 runs faulted during cleanup despite correct outputs; only the corrected run had clean teardown/fresh-context checks. |
| 350 W adds another 20% to the L40's 331 TFLOP/s instruction result | It raised selected sustained GEMMs ~20%; original instruction loops stayed essentially unchanged. |
| L40 stale JIT cache causes startup half-rate behavior | Identical cached binaries reached full speed as selector readback settled. The cache explanation was unsupported. |
| 5090 early FP8 workaround satisfies the FP16/BF16 goal | It is a separate instruction-path optimization. The later VFE/selector result satisfied that goal. |
| Workstation attributes establish working RDMA | Actual DMA-BUF/GDRCopy checks passed; NIC and second-GPU paths were never tested. |
| GL/CL event support is another workstation unlock | It also works stock after fixing the OpenCL loader name. |
| ~1.8–1.9× attention gain is incremental over good stock tuning | Best tested ordinary hit-ratio tuning reduced the incremental L2-quota gain to 12–22% for the attention stage, under 1–3% with the streaming phase. |
| Extended persisting quota adds physical L2 | It reallocates retention priority within the same 96 MiB cache. Physical slice enablement failed. |
| Zero ECC errors means ECC is enabled | Working protection was not established; parity initialization observations and fault-free execution do not substitute for verification. |
| Raw GPC/cache write accepted by an API enables hardware | Several writes read unchanged or faulted, and some reported/topology masks booted no usable GPU. |
| H100 FSP rejections prove access is blocked | Initial sender head/tail pointers were reversed. Correct requests worked; conclusions based only on the old transport are invalid. |
| H100 `BADF5040` proves register/circuit absence | It is a client-error class that can also reflect gating/decoding. |
| H100 VBIOS gate reference writes the gate | It was a condition that reads it. |
| PL2 and L2-cache work are the same avenue | The former is access privilege; the latter is cache policy. |
| Second A100 experiment was PCIe | Both actually tested A100s were SXM4 80 GB. |
| Disabled A100 FBPs belong to separate sites | Extracted devinit pairs place FBP6/11 together at site 4 and first-card FBP1/4 at site 1. |
| A100 bridge `0x11→0x13` readback proves a blocked write | Devinit and a separate bit toggle invalidate that inference; status/forced bits need decoding. |
| A100 RIR all ones identifies safe blank slots | No validated blank slot was established. No OTP programming was attempted. |
| A100 FWSEC `0x0e` is an exposed devinit command | The real debug dispatcher trace superseded that speculative interpretation. |
| Missing sixth-site identity proves dummy HBM | Disabled routing can reject the operation before touching the device. Presence/health remained unresolved. |

Older evidence remains included so the evolution is inspectable. Consolidated notes and later corrections take precedence over an early progress message.
