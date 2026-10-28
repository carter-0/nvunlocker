"""GB202 private clock-domain inspection; decoded layout cross-checked at runtime."""
import ctypes as C
import json
import struct
from ss1_api import Session
from read_gsp_regops import q

class Clocks:
    def __init__(self):
        self.s = Session()
        # R580 sizes verified in the supplied GSP dispatch table at 0x1c04748/788.
        self.info = self.call(0x20809019, bytes(0x2a30))
        self.mask = struct.unpack_from('<I', self.info, 4)[0]
        assert self.mask
        self.domains = {}
        for i in range(32):
            if not self.mask & (1 << i): continue
            offset = 0x30 + i * 0x150
            kind, mask = struct.unpack_from('<II', self.info, offset)
            assert mask and not mask & (mask-1)
            self.domains[mask] = (i, kind & 255)

    def call(self, cmd, data):
        buf = (C.c_ubyte * len(data)).from_buffer_copy(data)
        r = q.NVOS54_PARAMETERS(hClient=self.s.root, hObject=self.s.sub,
            cmd=cmd, params=C.addressof(buf), paramsSize=len(data))
        q.ioctl_struct(self.s.fd, q.NV_ESC_RM_CONTROL, r)
        assert not r.status, (hex(cmd),hex(r.status),len(data))
        return bytes(buf)

    def control(self):
        data = bytearray(0x7bc)
        struct.pack_into('<I', data, 4, self.mask)
        return self.call(0x2080901b, data)

    def measure(self):
        return {hex(mask): struct.unpack('<II', self.call(0x20809006,struct.pack('<II',mask,0)))[1]
                for mask in (1,2,4,16)}

    def describe(self):
        ctrl = self.control()
        out=[]
        for mask,(idx,kind) in self.domains.items():
            io=0x30+idx*0x150;co=0x3c+idx*0x3c
            rng=struct.unpack_from('<hi',self.info,io+(0x26 if kind==0x10 else 0x22)) if kind in (0x10,0xb) else None
            out.append({'index':idx,'mask':hex(mask),'type':kind,'range_mhz':rng,
                        'mode':ctrl[co+8],'offset_khz':struct.unpack_from('<i',ctrl,co+12)[0],
                        'voltage_offsets':struct.unpack_from('<4i',ctrl,co+16)})
        return out

    def close(self): self.s.close()

if __name__=='__main__':
    c=Clocks()
    try:
        print(json.dumps(c.describe(),indent=2))
        print(c.measure())
    finally: c.close()
