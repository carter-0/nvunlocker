"""Read the R580 primary V/F board-object bank through its private RM controls."""
import json
import struct
from pathlib import Path
from clock_domains_next import Clocks


class Curve:
    def __init__(self):
        self.c = Clocks()
        self.info = self.c.call(0x20809021, bytes(0x8208))
        self.mask = self.info[4:0x104]
        self.indices = [i for i in range(2048) if self.mask[i // 8] & (1 << (i % 8))]
        assert self.indices, self.info[:32].hex()

    def status(self):
        req = bytearray(0x98208)
        req[4:0x104] = self.mask
        return self.c.call(0x20809022, req)

    def control(self):
        req = bytearray(0x1020c)
        req[4:0x104] = self.mask
        return self.c.call(0x20809023, req)

    def rows(self, status=None, control=None):
        s = self.status() if status is None else status
        c = self.control() if control is None else control
        out = []
        for i in self.indices:
            so = 0x104 + i * 0x98
            co = 0x108 + i * 0x10
            out.append(dict(index=i, info=self.info[0x104+i*8:0x10c+i*8].hex(),
                type=c[co+1], valid=hex(struct.unpack_from('<I', s, so)[0]),
                voltage_uv=struct.unpack_from('<I', s, so+4)[0],
                frequency_mhz=struct.unpack_from('<I', s, so+8)[0],
                base_mhz=struct.unpack_from('<I', s, so+12)[0] / 65536,
                source_voltage_uv=struct.unpack_from('<I', s, so+0x18)[0],
                offset_khz=struct.unpack_from('<i', c, co+8)[0],
                total_offset_khz=struct.unpack_from('<i', s, so+0x54)[0],
                total_voltage_offset_uv=struct.unpack_from('<i', s, so+0x5c)[0]))
        return out

    def close(self):
        self.c.close()


if __name__ == '__main__':
    v = Curve()
    try:
        s, c = v.status(), v.control()
        root=Path('/root/tensor-unlock/next-vf-curve');root.mkdir(exist_ok=True)
        for name,data in [('info',v.info),('status',s),('control',c)]:
            (root/(name+'.bin')).write_bytes(data)
        rows=v.rows(s,c)
        (root/'curve.json').write_text(json.dumps(rows,indent=2))
        print('headers',v.info[:32].hex(),s[:32].hex(),c[:32].hex())
        print('count',len(rows))
        for i in [0,50,60,65,70,75,80,90,100,110,126,127,253,254,258,259,385,386,512,513,639,640,647]:
            if i<len(rows): print(rows[i])
    finally:v.close()
