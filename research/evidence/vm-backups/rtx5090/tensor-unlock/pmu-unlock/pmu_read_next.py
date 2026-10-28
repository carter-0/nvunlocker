"""Read a bounded list of MMIO words through the initialized VFE helper."""
import argparse
import json
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, STATUS, write_fb, rpc

ap = argparse.ArgumentParser()
ap.add_argument('addresses', nargs='+', type=lambda s: int(s, 0))
args = ap.parse_args()
assert 1 <= len(args.addresses) <= 32
assert all(0 <= a < 0x1000000 and a % 4 == 0 for a in args.addresses)
p = PmuAccess()
saved = None
try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[:12] == bytes.fromhex('02ff19004b000000ffffffff')
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    for addr in args.addresses:
        modified = bytearray(saved)
        struct.pack_into('<III', modified, 0x30 + 0x16c, addr, 0x148c, 0x50905123)
        write_fb(SET, modified)
        assert rpc('--vfe-set') == 0
        time.sleep(.05)
        assert rpc('--vfe-status') == 0
        status = read_fb(p, STATUS + 0x30, 0x30)
        print(json.dumps({'address': hex(addr), 'cpu': hex(p.read_reg(addr)),
                          'pmu_raw': hex(struct.unpack_from('<I', status, 0x18)[0]),
                          'status': status.hex()}), flush=True)
finally:
    if saved is not None:
        write_fb(SET, saved)
        print('restore-descriptor', rpc('--vfe-set'), flush=True)
    heap_query(p)
    p.close()
