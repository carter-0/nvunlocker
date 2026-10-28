import argparse
import ctypes as C
import mmap
import os
import struct
from pathlib import Path
from pmu_transport import PmuAccess
import rm_api as q


def heap_query(p):
    a = (C.c_uint32 * 3)(0x29, 0, 0)
    r = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub, cmd=0x20803101,
        params=C.addressof(a), paramsSize=C.sizeof(a))
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, r)
    print('heap', hex(r.status), list(a), 'pmu-error', hex(p.read_reg(0x10a7b0)), flush=True)
    assert r.status == 0


def read_fb(p, phys, size):
    assert phys % 4 == size % 4 == 0 and 0 <= phys < phys + size <= 0x1400000000
    assert size <= 0x200000
    fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
    mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
    v = memoryview(mm).cast('I')
    old = v[0x10fd40 // 4]
    assert old >> 16 != 0xbadf
    data = bytearray()
    try:
        while len(data) < size:
            ptr = phys + len(data)
            n = min(0x10000 - (ptr & 0xffff), size - len(data))
            v[0x10fd40 // 4] = (old & ~0x7fffff) | (ptr >> 16)
            _ = v[0x10fd40 // 4]
            offset = 0x700000 + (ptr & 0xffff)
            vals = [v[(offset+i)//4] for i in range(0, n, 4)]
            v[0x10fd40 // 4] = old
            data.extend(struct.pack('<'+'I'*len(vals), *vals))
    finally:
        v[0x10fd40 // 4] = old
        v.release()
        mm.close()
        os.close(fd)
    return bytes(data)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('phys', type=lambda x: int(x, 0))
    ap.add_argument('size', type=lambda x: int(x, 0))
    ap.add_argument('output', type=Path)
    a = ap.parse_args()
    p = PmuAccess()
    try:
        heap_query(p)
        data = read_fb(p, a.phys, a.size)
        a.output.write_bytes(data)
        print('read', hex(a.phys), len(data), 'nonzero', sum(x != 0 for x in data), flush=True)
        heap_query(p)
    finally:
        p.close()
