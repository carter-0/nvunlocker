# Publication and integrity notes

This is a prepared local research dump, not an uploaded release. It preserves the experimental implementations and available evidence without claiming a supported universal unlocker.

## Public tree versus local originals

The Markdown notes, experimental sources/patches, small measurements, sanitized historical reports and manifests are the intended publication tree. `local-only/` contains exact original VM archives and deduplicated large artifacts for recovery/completeness. It is Git-ignored because these originals can include old endpoints, vendor binaries and unfiltered historical environment details.

Four exact backups are retained locally: 3090 final record, 4090 final record, L40 retirement, and 5090 retirement. [Their inventory](inventory/original-backups.json) records sizes and SHA-256 values. The [archive-member manifest](inventory/archive-members.jsonl.gz) records what was recovered into the public tree and what remains only in an original archive. Do not upload the local-only directory as part of the public dump.

Large generated matrix payloads, vendor modules/firmware/installers and build outputs are not duplicated into the public tree. [bulk-artifacts.json](inventory/bulk-artifacts.json) accounts for every inventoried omitted file, with an exact SHA-matched original-backup member or a content-deduplicated file under `local-only/artifacts/`. Complete third-party checkouts remain pinned by revision rather than copied wholesale. Several small experimental register/data snapshots are included publicly; identified firmware images remain in the local originals. The collection does not silently imply that a manifest entry is a public file.

## Sanitization and historical records

Known credential values/patterns, private key blocks and password-bearing SSH forms were scrubbed from text. Public machine IPs were replaced by consistent `gpu-host-NNN.invalid` labels. Local home/workspace paths were replaced by source aliases. GPU UUIDs, device IDs, firmware versions, register values, numeric results and content hashes were retained where needed to identify the actual tested hardware/data.

User prompts, injected AGENTS/environment instructions, private model reasoning, approval-review conversations and raw MCP envelopes were not exported. The history archive contains the available public assistant statements and deduplicated command/output, file-change and web-search records. Some original tool outputs were truncated before this collection; that truncation cannot be repaired by exporting them again.

Links to included local artifacts were made relative for browsing. Historical references to omitted/local-only source material remain provenance references, not promises that those paths exist in a fresh checkout.

Sanitization is a transformation: original package `SHA256SUMS` files describe the original bytes and should not be used to verify altered public text. Use the new top-level [SHA256SUMS.txt](SHA256SUMS.txt) for the publication tree. The source/member manifests keep original hashes and separate published hashes where available.

## What is verified by collection

- All files in the publication checksum manifest are present and match.
- Machine-readable inventory files and the compressed event stream parse.
- New navigation links resolve to included artifacts/directories.
- High-confidence credential/private-key patterns are absent from the publication text/event payloads.
- The four original backup hashes and additional local-blob hashes can be checked independently of their sanitized extractions.
- Existing CLI source is preserved; no archived GPU routine was executed.

Run `python3 tools/verify_archive.py` from this directory. Add `--with-originals` to hash-check the local VM backups too.

## Interpretation and remaining release gaps

The dump is evidence of the saved experiments on particular hardware/software. Cold physical power cycles, portability to arbitrary boards/driver versions, multi-GPU/NIC paths, long-duration reliability and production installation remain incomplete unless a note explicitly records a corresponding test.

The Go embedded compatibility catalog retains its original observed/candidate classifications. Its evidence references now point to the included public research notes, and no observation has been promoted to a supported release qualification.

The original repository had no distribution license. This collection does not assign one on the owner's behalf. Existing source copyright/license notices are retained, and [upstream revisions/licenses](THIRD_PARTY.md) are indexed. Choose distribution terms for newly authored code/text before releasing that material; third-party files retain their own terms.

## Final GitHub privacy check

See [the publication privacy audit](PRIVACY-AUDIT.md). From the repository root, run `python3 research/tools/check_publication.py` to check the exact Git publication payload, including compressed streams and binary data. Generic reproduction paths remain; original personal/workspace metadata and unnecessary key-like identifiers were cleaned.
