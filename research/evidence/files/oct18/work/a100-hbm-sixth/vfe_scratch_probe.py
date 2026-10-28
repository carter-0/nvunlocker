"""Temporarily repoint an unreferenced fuse variable to a PBUS scratch word."""
import argparse,struct,json
from pmu_legacy import Pmu,SS
ap=argparse.ArgumentParser();ap.add_argument('--indexed',action='store_true')
args=ap.parse_args();p=Pmu();saved=None;submitted=False
SCRATCH=0x148c;MARKER=0xa10042
old_scratch=p.reg(SCRATCH)
try:
    print('heap_before',p.native_heap(),flush=True)
    group=p.fb(SS+0x1a23b0,0x1de50)
    assert group[:12]==bytes.fromhex('02ff19000e000000ff3f0000')
    saved=group[0x30:0x210]
    assert saved[0]==7 and int.from_bytes(saved[0xc:0x2c],'little')==1
    assert not any(saved[0x2c:0x12c])
    # No other variable depends on slot zero.
    assert all(not (group[0x30+i*0x1e0+0xc]&1) for i in range(1,14))
    modified=bytearray(saved)
    struct.pack_into('<ff',modified,4,0.,4294967296.)
    modified[0x14d:0x152]=bytes(5)
    modified[0x15c:]=bytes(0x1e0-0x15c)
    for off in (0x160,0x1a0):
        modified[off]=1;modified[off+4]=1
        modified[off+8:off+10]=bytes([0,31])
        struct.pack_into('<I',modified,off+12,SCRATCH)
    if args.indexed:
        modified[0x164]=2
        struct.pack_into('<II',modified,0x170,SCRATCH,MARKER)
    else:
        p.v[SCRATCH//4]=MARKER
        assert p.reg(SCRATCH)==MARKER
    p.fb(SS+0x1a23e0,len(modified),bytes(modified))
    submitted=True;p.vfe(0);p.vfe(1)
    status=p.fb(SS+0x1d9540+0x30,0x30)
    print(json.dumps({'indexed':args.indexed,'scratch':hex(p.reg(SCRATCH)),
        'expected':hex(MARKER),'variable_status':status.hex(),
        'pmu_errors':hex(p.reg(0x10a7b0))}),flush=True)
    if args.indexed:assert p.reg(SCRATCH)==MARKER,'indexed write did not take effect'
    else:assert struct.pack('<I',MARKER) in status,'marker missing from variable status'
finally:
    try:
        if saved is not None:
            p.fb(SS+0x1a23e0,len(saved),saved)
            if submitted:p.vfe(0)
        print('heap_after',p.native_heap(),flush=True)
    finally:
        p.v[SCRATCH//4]=old_scratch
        assert p.reg(SCRATCH)==old_scratch
        print('scratch_restored',hex(old_scratch),flush=True)
        p.close()
