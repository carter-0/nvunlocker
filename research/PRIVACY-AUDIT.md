# GitHub publication privacy audit — 28 October 2026

The normal Git publication payload was checked, including decoded compressed
history streams and byte-level checks of binary snapshots. Raw VM backups,
deduplicated large artifacts and pre-cleanup copies remain under `local-only/`
and are excluded from normal Git adds.

The full Gitleaks 8.30.1 scan produced 201 generic-key candidates: public kernel
X.509 certificate identifiers and a third-party website's publishable key.
These were not account credentials. The unnecessary identifiers/key parameters
were removed, and the changed evidence was rescanned with no findings.

The path audit found no original account home path. It did find historical
workspace-location metadata, third-party example/build paths and private app
links in the CLI catalog. The workspace locations were replaced with aliases,
personal/example home paths were anonymized, and catalog evidence now points to
the included public notes. Generic VM reproduction paths such as
`/root/tensor-unlock`, `/opt/l40-unlock` and `/home/Ubuntu` remain intentionally.
Public author/copyright contact addresses remain in upstream notices.

All 24 published images were inspected; no image EXIF metadata was present.
The existing Go tests pass. Source hashes remain available in the inventories;
current publication hashes are in `SHA256SUMS.txt`.

Recheck the exact Git publication payload from the repository root:

```sh
python3 research/tools/check_publication.py
python3 research/tools/verify_archive.py
```

This checks the normal Git workflow. `local-only/` is an unfiltered private
archive and should remain excluded when assembling an upload or release ZIP.
