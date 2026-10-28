# RTX 5090 baseline after user-initiated VM reboot

The guest reboot completed and the GPU remains healthy at stock settings. It did not clear any of the seven observed selector/mailbox status words. This is evidence about a guest reboot, not proof of a physical GPU power cycle.

- Previous kernel boot ID: `9278f87008ff4a2796f50a90fb55aa79`; journal ended 2026-10-18 16:15:37 UTC.
- Current kernel boot ID: `83fbe15943324ac7b4bdf9c9ff50bdd5`; journal began 2026-10-18 16:16:33 UTC.
- GPU UUID `GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea`, driver `580.95.05`, VBIOS `98.02.2E.40.E1`, 32607 MiB: unchanged.
- Both `RegistryDwords` and `RegistryDwordsPerDevice` are empty. No driver reload, parameter change, FSP request, acknowledgement, or data-port read was performed by this baseline script.
- Full current-boot dmesg has no Xid or RM initialization failure.

## Aligned read-only status snapshots

All words are unchanged from the archived pre-reboot snapshot, and unchanged between the pre/post-CUDA reads:

| Address | Value |
|---|---|
| `0x823804` | `0x80842bcf` |
| `0x82381c` | `0x73776045` |
| `0x823820` | `0x5007` |
| `0x8f1f04` | `0x80000000` |
| `0x8f1f10` | `0x0` |
| `0x8f1f84` | `0x8600000c` |
| `0x8f1f90` | `0x85000014` |

The FSP receive control bit31 is interrupt status, not a busy bit. No host reply availability bit was present. These words do not establish that the mailboxes are stalled; see the corrected protocol analysis in `work/firmware-config-audit/fsp-state-report/REPORT.txt`.

## Exact precision and raw logs

The 512-element precision sentinel remains exactly `1025.00390625` with FP32 accumulation, compared with `1024` with FP16 accumulation. Median block cycles: FP16/FP16 37,977; FP16/FP32 69,589; BF16/FP32 69,290; TF32/FP32 69,446. The official raw instruction-rate codes remain at the known stock values.

Raw GSP capture has 61 RM records occupying 213 words, parsed cleanly back to counter zero. Neither SM override consumer record is present. All twelve buffer hashes match the raw capture manifest.

Immutable capture archive: `../post-user-reboot-1.tar.gz`

SHA256: `4b555e5bd4c6b0bc11edae5799993ef647856e03620eb4eb71b499e82f51b943`

Source script: `../post_reboot_baseline.sh`.
