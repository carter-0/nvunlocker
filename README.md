# nvunlocker

NVIDIA GPU feature research, with an experimental archive and a draft inventory/planning CLI.

The [research archive](research/README.md) collects the RTX 3090/4090/5090, L40,
A100/H100 and topology experiments: implementations, measured results, failed
attempts, audits, corrections and provenance. Start with its [findings](research/FINDINGS.md).

**CLI status: inventory and planning only.** The historical experimental code and
driver patches under `research/` are archived separately. The Go CLI does not run
those implementations or persist hardware changes; `apply` and `install` cannot
execute a plan.

## Build

Go 1.24 or later; standard library only.

```sh
make build
./bin/nvunlocker help
make test check
make linux
```

Discovery requires a machine with NVIDIA's `nvidia-smi` available. Catalog commands
work without a GPU, including on macOS. Linux amd64 is the initial deployment target.

## Commands

```sh
nvunlocker devices
nvunlocker features
nvunlocker matrix
nvunlocker apply --dry-run
nvunlocker apply --gpu GPU-EXACT-UUID --features tensor-fp32 --dry-run
nvunlocker install --gpu GPU-EXACT-UUID --features cuda-dmabuf,gdrcopy --dry-run --json
```

`apply` and `install` accept the same flags. With exactly one detected NVIDIA GPU,
selection is automatic. With multiple GPUs, selection is mandatory. `--gpu` accepts
an exact UUID, the complete PCI address shown by `devices`, or an inventory index.
The resulting plan records the resolved UUID, PCI identity and driver version.

Omitting `--features` evaluates every known feature. Unknown or unqualified items
remain visible in the plan; they are never silently treated as supported. Explicit
unknown feature names are errors. There is no `--force` option.

`--dry-run` returns a plan and exits successfully, even when compatibility is
unknown: successful planning does not mean hardware support. Without `--dry-run`,
both commands print the plan and exit **2**, explicitly reporting that execution
is unavailable. Argument, selection and discovery errors exit **1**.

`matrix` always outputs JSON; other commands support `--json`.

## Compatibility model

The embedded catalog is [`internal/catalog/matrix.json`](internal/catalog/matrix.json).
Matching uses PCI device IDs rather than marketing-name substring matching.

* `candidate`: plausible research target, no demonstrated result.
* `observed`: reported experiment, not qualified for distribution.
* `qualified`: evidence exists for an exact device ID and exact driver version.

Every initial entry is **observed or candidate**. There are no qualified entries.
Private chat references are provenance pointers, not public reproducibility
evidence. Exact driver qualification, subsystem/board revisions and firmware
identity still need auditing against original experiment artifacts.

The first catalog includes selected observations for RTX 3090, 4090, 5090 and L40,
and an explicitly untested RTX 4080 candidate. It is not an exhaustive GPU list.
In particular, no A100/H100 memory-capacity success is claimed.

## Persistence design

For a future implementation, `install` should save an explicit, expanded feature
list and stable device identity. A systemd oneshot would recheck device, board,
driver and firmware qualification after each boot before doing anything. Omitted
features must not become a wildcard that enables newly added features after an
upgrade. NVIDIA driver startup ordering and reset lifetime need measurement;
`After=multi-user.target` alone does not establish GPU readiness.

No systemd service is generated or installed in this draft. Uninstall/status,
idempotence, state verification and restoration semantics need specification
before a persistent implementation is distributed. See [design notes](docs/design.md).

## Publication preparation

Replace private provenance links with versioned benchmark artifacts and published
methods; distinguish measurement from inference and capability from end-to-end
functionality. CUDA DMA-BUF export and GDRCopy checks do not establish working NIC
RDMA. Increased cache retention does not establish additional physical cache.

Prior work to acknowledge includes [CMPunlocker](https://github.com/amoghmunikote/cmpunlocker),
[tinygrad P2P](https://github.com/tinygrad/open-gpu-kernel-modules),
[GeForce GPUDirect RDMA](https://github.com/mcornea/geforce-gpudirect-rdma),
[vgpu_unlock](https://github.com/DualCoder/vgpu_unlock), and
[NVENC/NvFBC patches](https://github.com/keylase/nvidia-patch).

No distribution license has been selected yet; choose one before publication.
