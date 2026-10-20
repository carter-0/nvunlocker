# Design notes

## Why Go

A single binary, typed JSON, straightforward subprocess timeouts, and no runtime
package dependencies. Shell remains useful for packaging, but parsing compatibility
and device identity in shell would become difficult to maintain. C can be reserved
for independently justified low-level measurement components if needed later.

## Current boundaries

`cmd/nvunlocker` handles CLI flags and output. `internal/core` performs read-only
discovery, exact selection and plan construction. `internal/catalog` embeds the
research observations. No extension loader, arbitrary command hooks, payload
dispatch, privilege escalation or hardware mutation is implemented.

No fixture-inventory flag is exposed in the production CLI. Unit tests inject an
inventory provider, so they can exercise target-selection behavior without a GPU.

## Before publishing a supported matrix

A PCI device ID is not a complete board identity. Add subsystem vendor/device,
board and VBIOS revisions, kernel-module flavor, GSP state, OS/kernel and exact
firmware fingerprints to future qualification records. Use stable, versioned
artifact references, including baseline and post-change results with matched
clocks, power, instruction semantics and numerical checks.

Separate feature discovery, qualification, execution and verification. A successful
command or changed readback is not proof of an effective feature change. Report
partial and unknown results explicitly. Treat dependencies as validated data,
not an implication that one capability guarantees another (notably DMA-BUF,
GDRCopy, peer access and NIC RDMA).

## Persistence contract to settle

* Pin UUID, full identity and an explicit feature snapshot at installation time.
* Re-evaluate qualification after any driver or firmware change.
* Decide behavior for absent GPUs, GPU resets and an already-running CUDA workload.
* Record intended state, observed state and verification outcome separately.
* Define restoration by feature; do not assume every change is reversible through
  a driver reload or that disabling a service restores the previous GPU state.
* Support an inspectable uninstall operation that removes only owned artifacts.

These are design notes, not implemented persistence behavior.
