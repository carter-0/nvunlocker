"""Read-only BAR0 timeline after a PCI function reset by the shell wrapper.

Run only with the NVIDIA modules unloaded. This script makes no MMIO or
sysfs writes; the wrapper performs reset before opening BAR0.
"""
import json
import mmap
import os
import struct
import time

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"
assert not os.path.exists("/sys/module/nvidia")

fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0xA00000, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ) as bar:
        def snapshot():
            return tuple(struct.unpack_from("<I", bar, address)[0] for address in
                         (0x118234, 0x820D38, 0x120074, 0x930204))

        print(json.dumps({"phase": "after_reset_before_driver", "values":
                          [f"0x{v:08x}" for v in snapshot()]}), flush=True)
        returned = time.monotonic_ns()
        last = None
        count = 0
        deadline = time.monotonic() + 2.0
        while time.monotonic() < deadline:
            values = snapshot()
            if values != last:
                print(json.dumps({"phase": "sample", "ms_after_reset_return":
                                  round((time.monotonic_ns() - returned) / 1e6, 3),
                                  "values": [f"0x{v:08x}" for v in values]}),
                      flush=True)
                last = values
            count += 1
            time.sleep(0.0005 if count < 200 else 0.005)
        print(json.dumps({"phase": "summary", "samples": count}), flush=True)
finally:
    os.close(fd)
