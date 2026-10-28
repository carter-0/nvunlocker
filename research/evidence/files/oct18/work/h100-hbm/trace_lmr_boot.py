"""Read-only millisecond trace of H100 memory-range initialization."""
import json
import mmap
import os
import struct
import sys
import time

PATH = '/sys/bus/pci/devices/0000:01:00.0/resource0'
WATCH = {
    'lmr': 0x100CE0,
    'secure_scratch_12': 0x1180F0,
    'fb_mib_scratch': 0x1183A4,
    'gsp_mailbox0': 0x110040,
    'fsp_boot': 0x200BC,
    'fbio_mask': 0x820C14,
    'fuse_override_gate': 0x820040,
    'fuse_gate_plm': 0x8200F8,
    'ctrl_fbio': 0x820814,
    'fbpa_geometry_plm': 0x9A0148,
    'fbfalcon_cpuctl': 0x9A4100,
    'fbfalcon_mailbox0': 0x9A4040,
    'fbfalcon_hwcfg2': 0x9A40F4,
    'pmu_cmd_head': 0x10A800,
    'pmu_cmd_tail': 0x10A820,
    'pmu_msg_head': 0x10A4C8,
    'pmu_error': 0x10A7B0,
}

fd = os.open(PATH, os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                prot=mmap.PROT_READ | mmap.PROT_WRITE)
start = time.monotonic()
last = {}
events = 0
try:
    duration = float(sys.argv[1]) if len(sys.argv) > 1 else 3.0
    while time.monotonic() - start < duration:
        for name, addr in WATCH.items():
            value = struct.unpack_from('<I', bar, addr)[0]
            if last.get(name) != value:
                print(json.dumps({'t_ms': round((time.monotonic()-start)*1000, 2),
                                  'name': name, 'value': hex(value)}), flush=True)
                last[name] = value
                events += 1
        time.sleep(0.0002)
finally:
    print(json.dumps({'trace_complete': True, 'events': events}), flush=True)
    bar.close()
    os.close(fd)
