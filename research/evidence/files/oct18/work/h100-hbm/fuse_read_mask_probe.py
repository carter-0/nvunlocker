"""Temporarily add L0/L1 reads to four existing writable fuse access masks."""
import json, mmap, os, struct
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query

targets = (0x8200d4, 0x8200e8, 0x8200ec, 0x8200f0)
watch = (0x820040, 0x820084, 0x820368, 0x82036c, 0x82038c,
         0x8203f0, 0x820434, 0x820618, 0x82074c, 0x820814, 0x820c14)
p = PmuAccess()
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
def rd(a): return struct.unpack_from('<I', bar, a)[0]
def wr(a, v): struct.pack_into('<I', bar, a, v); return rd(a)
try:
    heap_query(p)
    baseline = {a: rd(a) for a in watch}
    for a in targets:
        old = rd(a)
        assert old == 0xfffffffc, (hex(a), hex(old))
        try:
            after = wr(a, old | 3)
            changes = {hex(x): [hex(baseline[x]), hex(rd(x))] for x in watch if rd(x) != baseline[x]}
            print(json.dumps({'mask': hex(a), 'before': hex(old), 'after': hex(after), 'changes': changes}), flush=True)
        finally:
            restored = wr(a, old)
            assert restored == old, (hex(a), hex(restored))
    heap_query(p)
finally:
    bar.close(); os.close(fd); p.close()
