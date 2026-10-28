# GB202 PRC read-only inventory runbook

This procedure targets only PCI ID `10de:2b85`, subsystem `1043:89e3`.  The
probe reads PRC IDs `0x0000..0x00ff`, treating FSP error `0x1e3` as an invalid
ID and stopping on every other FSP error.  It also reads BAR0 dwords
`0x00823800..0x00823840` before and after the PRC scan.

The PRC operation is read-only.  An FSP request cannot be transmitted without
MMIO writes to its transport mailbox, so the probe enforces an allowlist of
exactly two registers: FSP MNOC port-0 receive-info `0x008f1f84` and
receive-data `0x008f1f88`.  It blocks every other BAR0 write.  There is no
setting option and no call to `prc_knob_write`.

Source baseline:

- `NVIDIA/gpu-admin-tools` tag `v2026.09.29`
- commit `44f261a7ebff96559488230b420e4a3035b30d58`
- tool version string `v2026.09.29o`
- `gb202_prc_readonly.py` SHA-256
  `5a689147b4abac0bb009e71032aa609b3ddb3158d84d8c506bd52e40b6c7af98`
- `run-gb202-prc-readonly-sysfs.sh` SHA-256
  `82e4024e3ad07b31af4646e4754b899e893e0e659daed00898b41b19e3122491`

## Preferred path: sysfs BAR access

The sysfs path does not need an IOMMU or a viable VFIO group.  The helper
temporarily unbinds only the selected GPU function, leaves the NVIDIA modules
loaded, and always attempts rebind in an `EXIT`/`INT`/`TERM` trap.  It does not
stop or kill workloads itself.

1. Install the pinned official source and place the two local files together:

   ```bash
   git clone https://github.com/NVIDIA/gpu-admin-tools.git
   git -C gpu-admin-tools checkout 44f261a7ebff96559488230b420e4a3035b30d58
   sha256sum gb202_prc_readonly.py run-gb202-prc-readonly-sysfs.sh
   ```

2. While the driver is still attached, obtain the full BDF and verify that the
   board is the authorized target:

   ```bash
   nvidia-smi --query-gpu=pci.bus_id,name --format=csv,noheader
   BDF=0000:01:00.0                 # replace with the reported address
   DEV=/sys/bus/pci/devices/$BDF
   cat "$DEV/vendor" "$DEV/device" "$DEV/subsystem_vendor" "$DEV/subsystem_device"
   readlink -f "$DEV/driver"
   ```

   The four identity lines must be `0x10de`, `0x2b85`, `0x1043`, and `0x89e3`,
   in that order, and the driver must end in `/nvidia`.  The scripts repeat and
   enforce those checks.

3. Stop GPU jobs, then stop persistence if it is running.  Check for remaining
   device users rather than killing them implicitly:

   ```bash
   sudo systemctl stop nvidia-persistenced 2>/dev/null || true
   sudo fuser -v /dev/nvidia* 2>/dev/null || true
   ```

   Do not continue while a CUDA process, display server, or another management
   command is using this GPU.

4. Run the lifecycle helper.  It holds runtime power at `on`, unbinds the GPU,
   runs the query with the sysfs backend, rebinds `nvidia`, and restores the
   original runtime-power setting even if the Python probe fails:

   ```bash
   sudo env \
     BDF="$BDF" \
     GPU_ADMIN_TOOLS_DIR="$PWD/gpu-admin-tools" \
     ./run-gb202-prc-readonly-sysfs.sh > gb202-prc-readonly.jsonl
   STATUS=$?
   echo "probe status: $STATUS"
   ```

   A zero status means all 256 IDs completed.  Status 2 means the probe stopped
   at an unexpected FSP/protocol/MMIO error; the `post` dump and rebind are
   still attempted.  Each successful or invalid knob gets a JSON record.

5. Verify recovery and restart persistence if it was previously running:

   ```bash
   readlink -f "/sys/bus/pci/devices/$BDF/driver"
   nvidia-smi
   sudo systemctl start nvidia-persistenced 2>/dev/null || true
   ```

If the shell is killed in a way that cannot run traps, recover manually:

```bash
sudo modprobe nvidia
echo "$BDF" | sudo tee /sys/bus/pci/drivers_probe
readlink -f "/sys/bus/pci/devices/$BDF/driver"
nvidia-smi
```

If the GPU is unexpectedly bound to `vfio-pci` and an official VFIO restore
record exists, use the VFIO restore command below instead of deleting an
override by hand.

## Optional VFIO path, only after it is verified viable

Use this only if the device has an IOMMU group and the official tool reports
that every group member can be handled.  The sysfs procedure above is the
default for a rented full VM because a guest often lacks a usable VFIO group.

```bash
cd gpu-admin-tools
sudo python3 nvidia_gpu_tools.py --devices "$BDF" vfio status
sudo python3 nvidia_gpu_tools.py --devices "$BDF" vfio bind --dry-run
```

If either command reports no IOMMU group, a non-viable group, or unapproved
peer devices, stop and use sysfs.  If the dry run is clean, the exact sequence
is:

```bash
sudo python3 nvidia_gpu_tools.py --devices "$BDF" vfio bind
cd ..
sudo env GPU_ADMIN_TOOLS_DIR="$PWD/gpu-admin-tools" \
  python3 ./gb202_prc_readonly.py \
    --bdf "$BDF" \
    --mmio-access-type vfio > gb202-prc-readonly-vfio.jsonl
cd gpu-admin-tools
sudo python3 nvidia_gpu_tools.py --devices "$BDF" vfio restore
```

If `vfio status` names additional group members, do not invent flags: review
them first and add the tool's reported `--allow-group-member BDF` arguments to
both the dry run and actual bind.  Always run `vfio restore`, including after a
failed probe.  Avoid `--vfio-force-bind`; it does not create the managed restore
record used by this sequence.

## Why the stock query alone is insufficient

The official `--query-prc-knobs` action is a useful control test, but release
`v2026.09.29` enumerates only its named enum members `1..47`.  This probe first
requires knob `0x29` (vGPU mode, proven valid on this board) to answer, then reads every 16-bit ID in the
narrow `0x0000..0x00ff` range.  The official parser also exposes many write and
reset actions, including `--set-prc-knob`; this wrapper deliberately provides
none of them.
