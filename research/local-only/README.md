# Local original VM backups

The `original-vm-backups/` directory holds exact copies of four original experiment archives. `artifacts/` holds other inventoried large/binary files, deduplicated by content hash. Both directories are ignored by Git. They preserve original binaries, generated matrices, environments and files omitted from the sanitized publication tree.

These are unfiltered historical originals. Publish the sanitized `evidence/` tree and manifests instead. The originals' sizes/hashes and archive-member coverage are recorded in `../inventory/original-backups.json` and `../inventory/bulk-artifacts.json`.

The original source archives were read during collection and were not altered. Final installation copies them here; the copies can be verified with:

```sh
python3 ../tools/verify_archive.py --with-originals
```

Run that command from this directory, or run `python3 tools/verify_archive.py --with-originals` from the research root.
