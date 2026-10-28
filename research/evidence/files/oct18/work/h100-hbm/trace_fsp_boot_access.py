"""Read-only timeline of FSP host channel 2 versus FBPA policy after FLR."""
import json
import mmap
import os
import struct
import time

path = '/sys/bus/pci/devices/0000:01:00.0/resource0'
fd = os.open(path, os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)
watch = {
    'fsp_boot': 0x200bc,
    'fbpa_plm': 0x9a0148,
    'lmr': 0x100ce0,
    'ch2_ememc': 0x8f2ad0,
    'ch2_cmd_head': 0x8f2c10,
    'ch2_cmd_tail': 0x8f2c14,
    'ch2_msg_head': 0x8f2c90,
    'ch2_msg_tail': 0x8f2c94,
    'pmc_enable': 0x200,
    'pmc_device_enable': 0x600,
    'pmu_hwcfg2': 0x10a0f4,
    'pmu_cpuctl': 0x10a100,
    'pmu_cmd_head': 0x10a800,
}
start = time.monotonic()
last = {}
try:
    while time.monotonic() - start < 3.5:
        current = {name: struct.unpack_from('<I', bar, addr)[0]
                   for name, addr in watch.items()}
        changes = {name: hex(value) for name, value in current.items()
                   if last.get(name) != value and not
                   (name == 'ch2_cmd_tail' and value in (0, 0xFFFFFFFF)
                    and last.get(name) in (0, 0xFFFFFFFF))}
        if changes:
            print(json.dumps({'ms': round((time.monotonic()-start)*1000, 3),
                              'changed': changes}), flush=True)
        last = current
        time.sleep(.0005)
finally:
    print(json.dumps({'complete': True, 'last': {k:hex(v) for k,v in last.items()}}), flush=True)
    bar.close()
    os.close(fd)
