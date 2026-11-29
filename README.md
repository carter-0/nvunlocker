# nvunlocker

NVIDIA GPU feature research, with an experimental archive and a draft inventory/planning CLI.

The [research archive](research/README.md) collects the RTX 3090/4090/5090, L40,
A100/H100 and topology experiments: implementations, measured results, failed
attempts, audits, corrections and provenance. Start with its [findings](research/FINDINGS.md).

**CLI status: inventory and planning only.** The historical experimental code and
driver patches under `research/` are archived separately. The Go CLI does not run
those implementations or persist hardware changes; `apply` and `install` cannot
execute a plan.

## Main results

| Hardware / experiment | Recorded outcome | Representative measurement | Evidence |
|---|---|---|---|
| RTX 3090, GA102 | Tensor restriction removed on the tested card | FP16 input/FP32 accumulation 72.24 → 139.32 TFLOP/s; 4096³ cuBLAS 62.89 → 119.84 | [Package](research/evidence/files/oct18/outputs/rtx3090-tensor-unlock/README.txt), [notes](research/notes/consumer-ampere-ada.md) |
| RTX 4090, AD102 | Tensor restriction removed with an open selector-access mask | About 1.888× native work per clock; 4096³ cuBLAS 152.17 → 219.66 TFLOP/s | [Package](research/evidence/files/oct18/outputs/rtx4090-tensor-unlock/README.md), [notes](research/notes/consumer-ampere-ada.md) |
| L40, first card | Tensor restrictions removed across several formats | FP16/BF16→FP32 175.8 → 331.0–331.1 TFLOP/s; TF32 87.9 → 165.5 | [Package](research/evidence/files/oct18/outputs/l40-tensor-unlock/README.md), [notes](research/notes/l40.md) |
| L40, replacement card | Tensor + 350 W + verified 2520 MHz | Sustained 4096³ FP16/BF16 ~136/137 → ~164/164 TFLOP/s from power; ~1% native gain from clock | [Package](research/evidence/files/oct18/outputs/l40-power-unlock/README.md) |
| RTX 5090, GB202 | Tensor restriction removed using PMU VFE | Matched FP16/FP32 WMMA 247.561 → 491.072 TFLOP/s; 511.378 → 1021.567 FLOPs/SM-cycle | [Tensor package](research/evidence/files/oct18/outputs/rtx5090-tensor-unlock/README.md) |
| RTX 5090 workstation flag | Actual CUDA DMA-BUF export and GDRCopy integrity passed | Real 2 MiB export; ordinary and virtual-memory GDRCopy allocations validated | [Extended package](research/evidence/files/oct18/outputs/rtx5090-next-step/README.md), [notes](research/notes/rtx5090.md) |
| RTX 5090 graphics field | Specialized smooth-line restriction removed | Width 1: 195.9 → 3.55 ms; width 4: 389.3 → 7.93 ms; images identical | [Graphics sources/data](research/evidence/files/oct18/outputs/rtx5090-next-step/graphics/) |
| RTX 5090 L2 retention | Quota above CUDA's advertised 60 MiB allowance | 80 MiB synthetic stage 0.614 → 0.330 ms; tuned attention stage +12–22% | [L2 report](research/evidence/files/oct18/outputs/rtx5090-next-step/l2/README.md) |
| A100, two SXM4 80 GB cards | No additional usable memory | Both stayed at 81920 MiB; different disabled HBM sites | [A100 notes](research/notes/a100.md), [second-run checkpoint](research/evidence/files/oct20/work/a100-second-checkpoint.md) |
| H100 PCIe 80 GB | No additional usable memory | Later healthy-state checks report 81559 MiB; excluded controllers stayed inaccessible | [H100 notes](research/notes/h100.md), [checkpoint](research/evidence/files/oct18/work/h100-hbm/checkpoint.json) |
| RTX 4090 / AD102 topology expansion | No usable extra SMs demonstrated | Some expanded masks read back; initialization watchdogs/hangs prevented validation | [Topology notes](research/notes/other-attempts.md) |
| RTX 4070 Ti SUPER / AD103 topology expansion | Access primitive ported; no validated expansion | AD103-275 / 66 SMs inventoried; protected writes and WPR tests wedged the VM | [Topology notes](research/notes/other-attempts.md)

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
