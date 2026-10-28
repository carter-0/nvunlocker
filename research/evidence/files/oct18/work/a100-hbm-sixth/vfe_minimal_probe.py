"""Isolate SET transport and then change only the unreferenced variable's register."""
import argparse,json,struct
from pmu_legacy import Pmu,SS
ap=argparse.ArgumentParser();ap.add_argument('mode',choices=['baseline','read-gate','index-gate'])
ap.add_argument('--unload',action='store_true')
args=ap.parse_args();p=Pmu();saved=None;changed=False;unloaded=False
gate_before=p.reg(0x820040)
try:
    assert gate_before==0
    print('heap_before',p.native_heap(),flush=True)
    group=p.fb(SS+0x1a23b0,0x1de50)
    assert group[:12]==bytes.fromhex('02ff19000e000000ff3f0000')
    saved=group[0x30:0x210]
    assert saved[0]==7 and int.from_bytes(saved[0xc:0x2c],'little')==1
    assert not any(saved[0x2c:0x12c])
    assert all(not (group[0x30+i*0x1e0+0xc]&1) for i in range(1,14))
    modified=bytearray(saved)
    if args.mode=='read-gate':struct.pack_into('<I',modified,0x16c,0x820040)
    elif args.mode=='index-gate':
        modified[0x164]=2
        struct.pack_into('<II',modified,0x170,0x820040,1)
    if modified!=saved:
        p.fb(SS+0x1a23e0,len(modified),bytes(modified));changed=True
    if args.unload:p.vfe_load(0);unloaded=True
    p.vfe(0)
    if args.unload:p.vfe_load(1);unloaded=False
    p.vfe(1)
    status=p.fb(SS+0x1d9570,0x30)
    print(json.dumps({'mode':args.mode,'variable_status':status.hex(),
        'gate':hex(p.reg(0x820040)),'controller_mask':hex(p.reg(0x820d38))}),flush=True)
    if args.mode=='read-gate':assert struct.unpack_from('<I',status,0x18)[0]==0,status.hex()
    if args.mode=='index-gate':assert p.reg(0x820040)==1
finally:
    try:
        if changed and saved is not None:
            p.fb(SS+0x1a23e0,len(saved),saved)
            if p.heads()[0]==p.heads()[1]:
                if args.unload and not unloaded:p.vfe_load(0);unloaded=True
                p.vfe(0)
                if unloaded:p.vfe_load(1);unloaded=False
            else:print('Descriptor bytes restored; PMU queue stalled, no further submission.',flush=True)
    finally:
        # This volatile gate was independently proven writable from RM; CPU
        # restoration is checked too. It is not an OTP programming register.
        if p.reg(0x820040)!=gate_before:
            from read_dmem import Op,Params
            import ctypes as C
            op=(Op*1)();op[0].op=1;op[0].offset=0x820040
            op[0].lo=gate_before;op[0].masklo=0xffffffff
            code=p.s.control(0x20800122,Params(count=1,ops=C.addressof(op)))
            assert code==0 and p.reg(0x820040)==gate_before
        print('final_heads',p.heads(),'gate',hex(p.reg(0x820040)),flush=True)
        if unloaded and p.heads()[0]==p.heads()[1]:p.vfe_load(1)
        if p.heads()[0]==p.heads()[1]:print('heap_after',p.native_heap(),flush=True)
        p.close()
