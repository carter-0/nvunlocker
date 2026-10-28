import argparse
import ctypes as C
import mmap
import os
import struct
from pathlib import Path
from ss1_api import Session
from read_gsp_regops import q, RegOp, RegParams


class PmuAccess:
    def __init__(self):
        self.s = Session()
        self.fd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', os.O_RDONLY | os.O_SYNC)
        self.bar = mmap.mmap(self.fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)

    def read_reg(self, addr):
        return struct.unpack_from('<I', self.bar, addr)[0]

    def batch(self, specs):
        ops = (RegOp * len(specs))()
        for op, (addr, value) in zip(ops, specs):
            op.regOffset = addr
            if value is not None:
                assert addr == 0x8f41c0, hex(addr)
                op.regOp = 1
                op.regValueLo = value
                op.regAndNMaskLo = 0xffffffff
        params = RegParams(regOpCount=len(ops), regOps=C.addressof(ops))
        req = q.NVOS54_PARAMETERS(hClient=self.s.root, hObject=self.s.sub, cmd=0x20800122,
            params=C.addressof(params), paramsSize=C.sizeof(params))
        q.ioctl_struct(self.s.fd, q.NV_ESC_RM_CONTROL, req)
        if req.status or any(op.regStatus for op in ops):
            raise RuntimeError((req.status, [op.regStatus for op in ops]))
        return [op.regValueLo for op in ops]

    def read_dmem(self, offset, size):
        assert offset % 4 == size % 4 == 0 and 0 <= offset < offset + size <= 0x3b000
        assert size <= 0x400
        old = self.read_reg(0x8f41c0)
        assert old >> 16 != 0xbadf
        try:
            vals = self.batch([(0x8f41c0, 0x02000000 | offset)] +
                [(0x8f41c4, None)] * (size // 4) + [(0x8f41c0, old)])
            return struct.pack('<' + 'I' * (size // 4), *vals[1:-1])
        finally:
            # A live driver may subsequently move the cursor; do not overwrite it twice.
            pass

    def close(self):
        self.bar.close()
        os.close(self.fd)
        self.s.close()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('offset', type=lambda s: int(s, 0))
    ap.add_argument('size', type=lambda s: int(s, 0))
    ap.add_argument('output', type=Path)
    a = ap.parse_args()
    p = PmuAccess()
    try:
        data = p.read_dmem(a.offset, a.size)
        a.output.write_bytes(data)
        for i in range(0, len(data), 16):
            print(f'{a.offset+i:05x}: ' + ' '.join(f'{x:08x}' for x in struct.unpack('<4I', data[i:i+16])))
    finally:
        p.close()
