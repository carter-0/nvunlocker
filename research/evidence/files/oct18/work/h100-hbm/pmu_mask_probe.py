"""Use the established VFE index write to test one fuse read-access mask."""
import argparse, json, struct, subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

ap = argparse.ArgumentParser()
ap.add_argument('target',type=lambda x:int(x,0),nargs='?',default=0x8200d4)
ap.add_argument('--write0',action='store_true')
a=ap.parse_args(); target=a.target
assert target in (0x8200d4,0x8200d8,0x8200e0,0x8200e4,0x8200e8,0x8200ec,0x8200f0,0x8200f4,0x8200f8)
p = PmuAccess()
saved = ss = None
def rpc(arg):
    for attempt in range(4):
        r=subprocess.run(['python3', 'pmu_raw_rpc.py', arg],
                         capture_output=True,text=True,timeout=15)
        if r.returncode==0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)
def write(addr, value):
    b = bytearray(saved); off = 0x30 + 9 * 0x1e0
    e = bytearray(b[off:off+0x1e0]); assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5); e[0x15c:] = bytes(0x1e0-0x15c)
    for s in (0x160, 0x1a0):
        e[s] = 1; e[s+4] = 1; e[s+8:s+10] = bytes((0,31))
        struct.pack_into('<I', e, s+12, addr)
    e[0x164] = 2; struct.pack_into('<II', e, 0x170, addr, value)
    b[off:off+0x1e0] = e; write_fb(SET,b); rpc('--vfe-set')
    print(json.dumps({'phase':'after-set','address':hex(addr),'readback':hex(p.read_reg(addr))}),flush=True)
    rpc('--vfe-status')
try:
    heap_query(p); saved = read_fb(p,SET,SIZE); ss = read_fb(p,STATUS,0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    original = p.read_reg(target); assert original == (0xffffff8f if a.write0 else 0xfffffffc)
    watch=list(range(0x820000,0x820800,4))
    before={x:p.read_reg(x) for x in watch}
    try:
        write(target, original | (0x10 if a.write0 else 1))
        changed=[x for x in watch if p.read_reg(x)!=before[x]]
        print(json.dumps({'changed_addresses':[hex(x) for x in changed],
                          'memory_related':{hex(x):hex(p.read_reg(x)) for x in
                              (0x820040,0x820084,0x820368,0x82036c,0x82038c,0x8203f0,0x820618,0x82074c)}}),flush=True)
    finally:
        print(json.dumps({'target':hex(target),'after':hex(p.read_reg(target)),
                          'error':hex(p.read_reg(0x10a7b0))}),flush=True)
        if p.read_reg(target) != original:
            write(target, original)
        assert p.read_reg(target)==original,hex(p.read_reg(target))
finally:
    # Restore the table even if the attempted register restoration failed.
    try:
        if saved is not None:
            write_fb(SET,saved)
            if p.read_reg(0x10a7b0) == 0: rpc('--vfe-set')
        if ss is not None: write_fb(STATUS,ss)
    finally: p.close()
