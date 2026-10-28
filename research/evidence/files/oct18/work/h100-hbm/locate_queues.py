import ctypes as C,json,struct
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb
p=PmuAccess();base=0x13daa80000
try:
    old=read_fb(p,base,0x50000)
    for trial in range(3):
        hb=[p.read_reg(a) for a in (0x10a800,0x10a820,0x10a4c8,0x10a4cc)]
        b=(C.c_uint32*3)(0x29,0,0);status=p.s.control(0x20803101,b)
        ha=[p.read_reg(a) for a in (0x10a800,0x10a820,0x10a4c8,0x10a4cc)]
        new=read_fb(p,base,len(old))
        changes=[]
        for off in range(0x200,len(old),0x800):
            a,z=old[off:off+0x800],new[off:off+0x800]
            if a!=z:changes.append({'address':hex(base+off),'old_header':a[:16].hex(),'new_header':z[:16].hex(),'heap': [struct.unpack_from('<I',z,k)[0] for k in [0x214,0x414]]})
        print(json.dumps({'trial':trial,'status':status,'heads_before':hb,'heads_after':ha,'changes':changes}),flush=True)
        old=new
    Path('pmu-queues-live.bin').write_bytes(new)
finally:p.close()
