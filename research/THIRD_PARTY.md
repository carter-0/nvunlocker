# Third-party provenance

The original experiments build on public GPU reverse engineering, NVIDIA source/interfaces and existing numerical/graphics libraries. Existing headers and notices were retained. This file is an attribution index, not a replacement license.

Important preceding work includes [bendy2/cmp90hx](https://github.com/bendy2/cmp90hx), [WildFlash1st/cmp90hx-unlock](https://github.com/WildFlash1st/cmp90hx-unlock), [CMPunlocker](https://github.com/amoghmunikote/cmpunlocker), [170hx-rir-tool](https://github.com/lixiangwuxian/170hx-rir-tool), [GA100 fuse research](https://github.com/ahnguyen17/ga100-fuse-re), NVIDIA open GPU modules/docs/gpu-admin-tools/GDRCopy/CUTLASS, envytools/Nouveau/Nova, tinygrad and the VBIOS research projects listed below. Other licensing/feature work mentioned in the original repository includes tinygrad P2P, GeForce GPUDirect RDMA, vgpu_unlock and keylase/nvidia-patch. Mention is not a claim that every project supplied code to every experiment.

Exact revisions below are the local checkouts collected, not assertions about current upstream HEAD. Multiple revisions of the same upstream are deliberately listed. Full remotes/status and patch paths are in [upstreams.json](inventory/upstreams.json). Retained [license/notice texts](evidence/upstream-licenses/) are indexed by original SHA-256 in [upstream-licenses.json](inventory/upstream-licenses.json).

| Local source identity | Revision | Upstream |
|---|---|---|
| `oct18:work/rtx5090-next/optix-dev` | `fff65c2a7c592f1ea5f1661ad7d2381cf965f9bd` | [source](https://github.com/NVIDIA/optix-dev) |
| `oct18:work/arch-source-audit/gpu-admin-tools` | `44f261a7ebff96559488230b420e4a3035b30d58` | [source](https://github.com/NVIDIA/gpu-admin-tools) |
| `oct18:work/arch-source-audit/open-gpu-main` | `ca2d03e6fafd4d4b56b383497d931c25b283bfcf` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/arch-source-audit/open-gpu-580.95.05` | `2b436058a616676ec888ef3814d1db6b2220f2eb` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/rtx4090-unlock/vix-audit/nvidia-linux-vbios-vix-loader` | `a181f1aa27834480036fca29aa52a311824e2b46` | [source](https://github.com/Panchovix/nvidia-linux-vbios-vix-loader) |
| `oct18:work/rtx4090-unlock/vix-audit/nvidia-vbios-vix-editor` | `b06e28babe89640b5f574f0be307f64ba0b6b813` | [source](https://github.com/Panchovix/nvidia-vbios-vix-editor) |
| `oct18:work/rtx4090-unlock/source-580.159.03` | `no committed HEAD / container` | See local identity/manifest |
| `oct18:work/rtx4090-unlock/official-open-gpu-doc` | `9fdf5c4062007929d9f4e6cbad9c9771fe61b880` | [source](https://github.com/NVIDIA/open-gpu-doc) |
| `oct18:work/rtx4090-unlock/official-580.159.03` | `4dbb564094c7a73fe222b9b010d7782638643c65` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/tensor-research/cmp50hx-unlock` | `df2fe11b370bb52cc314576d0f2f5ae47ce908f8` | [source](https://github.com/xrip/cmp50hx-unlock) |
| `oct18:work/tensor-research/ga102-unlock` | `76940ae583281daa2b883518a2e89b56c11d3a46` | [source](https://github.com/WildFlash1st/cmp90hx-unlock) |
| `oct18:work/tensor-research/cmp90hx_pwner` | `73bc5ea40aeaf910eaba8860f29fdbd72f216ecf` | [source](https://github.com/iatethelogs/cmp90hx_pwner) |
| `oct18:work/tensor-research/bendy2-cmp90hx` | `ca62a90451b2166f87b1c833f19ec8da4703bed5` | [source](https://github.com/bendy2/cmp90hx) |
| `oct18:work/tensor-research/cmpunlocker` | `9ed7d31c2f56ddc17078477ed282fce70883f5c0` | [source](https://github.com/d3dx9/cmpunlocker) |
| `oct18:work/nv-launch-route/tinygrad` | `ae0d6439cd82fbfd7b6e67a915d134f6b0869b73` | [source](https://github.com/tinygrad/tinygrad) |
| `oct18:work/root-analysis/nvidia-linux-vbios-vix-loader` | `a181f1aa27834480036fca29aa52a311824e2b46` | [source](https://github.com/Panchovix/nvidia-linux-vbios-vix-loader) |
| `oct18:work/root-analysis/cmp170hx` | `d923a25fb2ecb6ee3d62654983f453194b66485f` | [source](https://github.com/Consensus-Protocol/cmp170hx) |
| `oct18:work/root-analysis/nvidia-vbios-vix-editor` | `b06e28babe89640b5f574f0be307f64ba0b6b813` | [source](https://github.com/Panchovix/nvidia-vbios-vix-editor) |
| `oct18:work/root-analysis/envytools` | `f102b82381f3f11cee113d16374c87091db039d9` | [source](https://github.com/envytools/envytools) |
| `oct18:work/h100-hbm/edk2-nvidia` | `e1d1a17337c6331c71ba12aeb4928dbddaf0add6` | [source](https://github.com/NVIDIA/edk2-nvidia) |
| `oct18:work/h100-hbm/upstream-gpu-admin-tools` | `44f261a7ebff96559488230b420e4a3035b30d58` | [source](https://github.com/NVIDIA/gpu-admin-tools) |
| `oct18:work/h100-hbm/open-gpu-kernel-modules` | `455d4b8b75f56d7483489c255705d064fdedf3c6` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/h100-hbm/cmpunlocker` | `2d10f891a58824f0591c3332c4eccf37ff36b086` | [source](https://github.com/amoghmunikote/cmpunlocker) |
| `oct18:work/h100-hbm/OpenSMA` | `0c220c3a2d1de8cdc93804f1d86892814ef8a1ca` | [source](https://github.com/NVIDIA/OpenSMA) |
| `oct18:work/a100-hbm-sixth/third-party` | `no committed HEAD / container` | See local identity/manifest |
| `oct18:work/5090-rollback-research/nsmd` | `7e66f2dd002ab40fe8fad3b75c8d0eef2bcca27e` | [source](https://github.com/NVIDIA/nsmd) |
| `oct18:work/ad102-topology/source-580.159.03-bypass` | `no committed HEAD / container` | See local identity/manifest |
| `oct18:work/ad102-topology/envytools-clean` | `f102b82381f3f11cee113d16374c87091db039d9` | [source](https://github.com/envytools/envytools) |
| `oct18:work/ad102-topology/driver-history` | `no committed HEAD / container` | See local identity/manifest |
| `oct18:work/ad102-topology/Atmosphere` | `6b0c077b4c608a3a2ee712b8dc35fee87ceb62e8` | [source](https://github.com/Atmosphere-NX/Atmosphere) |
| `oct18:work/ad102-topology/source-580.95.05-clean` | `2b436058a616676ec888ef3814d1db6b2220f2eb` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/ad102-topology/source-580.95.05` | `2b436058a616676ec888ef3814d1db6b2220f2eb` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/ad102-topology/envytools` | `f102b82381f3f11cee113d16374c87091db039d9` | [source](https://github.com/envytools/envytools) |
| `oct18:work/ad103-topology/source-580.95.05` | `2b436058a616676ec888ef3814d1db6b2220f2eb` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct20:work/envytools-reference` | `f102b82381f3f11cee113d16374c87091db039d9` | [source](https://github.com/envytools/envytools) |
| `oct20:work/170hx-rir-tool` | `b79a8c956c1ad03ed504fded68313b2fec5c27ee` | [source](https://github.com/lixiangwuxian/170hx-rir-tool) |
| `oct20:work/cmpunlocker-latest-reference` | `aa33ddc680010ae4e5e8bbce204c5db516f1824d` | [source](https://github.com/sekkit/cmpunlocker-latest) |
| `oct20:work/open-gpu-580.126.09` | `455d4b8b75f56d7483489c255705d064fdedf3c6` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct20:work/d3dx9-cmpunlocker` | `9ed7d31c2f56ddc17078477ed282fce70883f5c0` | [source](https://github.com/Aiaminm/d3dx9-cmpunlocker) |
| `oct20:work/envytools-registers` | `f102b82381f3f11cee113d16374c87091db039d9` | [source](https://github.com/envytools/envytools) |
| `oct20:work/cmpunlocker-current` | `2d10f891a58824f0591c3332c4eccf37ff36b086` | [source](https://github.com/amoghmunikote/cmpunlocker) |
| `oct20:work/cmp170hx-wiki` | `d923a25fb2ecb6ee3d62654983f453194b66485f` | [source](https://github.com/Consensus-Protocol/cmp170hx) |
| `oct20:work/cmp170hx-gsp-research` | `2a201eb8d9ce2be60afc155692215ff1c01a5b52` | [source](https://github.com/HalfVulpes/CMP170HX-GPU) |
| `oct20:work/CMP170HX-GPU-followup` | `2a201eb8d9ce2be60afc155692215ff1c01a5b52` | [source](https://github.com/HalfVulpes/CMP170HX-GPU) |
| `oct20:work/open-gpu-a100-port` | `455d4b8b75f56d7483489c255705d064fdedf3c6` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct20:work/clee-cmpunlocker` | `8fd67c9467a0c18b40d14b56a9b458ea1d3475fd` | [source](https://tangled.org/clee.sh/cmpunlocker) |
| `oct20:work/cmpunlocker-upstream-current` | `2d10f891a58824f0591c3332c4eccf37ff36b086` | [source](https://github.com/amoghmunikote/cmpunlocker) |
| `oct20:work/open-gpu-a100-dmem` | `455d4b8b75f56d7483489c255705d064fdedf3c6` | [source](https://github.com/NVIDIA/open-gpu-kernel-modules) |
| `oct18:work/a100-hbm-sixth/third-party/ga100-fuse-re` | `7a101722bfd8ebe0672026362162ff9e1c5ae2d3` | [source](https://github.com/ahnguyen17/ga100-fuse-re) |

Modified imported R580.159.03 driver trees without a committed HEAD were compared to the saved official checkout and their changed source files/diffs retained under [driver-source-variants](evidence/driver-source-variants/). Complete vendor binaries and upstream trees are outside the public payload.

The repository originally had no distribution license, and this collection does not choose one. Newly authored material and copied third-party material should retain distinct licensing provenance when a release is assembled.
