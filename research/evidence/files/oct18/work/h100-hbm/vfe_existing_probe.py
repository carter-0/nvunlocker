"""Change only an existing unreferenced type-7 variable; no group/type change."""
import argparse,json,struct,subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,STATUS,SIZE,write_fb
ap=argparse.ArgumentParser();ap.add_argument('mode',choices=['clamp','scratch']);a=ap.parse_args()
p=PmuAccess();saved=status_saved=None;submitted=False;scratch=None

def rpc(action):
    subprocess.run(['/usr/bin/python3','pmu_raw_rpc.py',action],check=True)
try:
    heap_query(p)
    saved=read_fb(p,SET,SIZE);status_saved=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    slot=9;off=0x30+slot*0x1e0;entry=bytearray(saved[off:off+0x1e0])
    assert entry[0]==7 and struct.unpack_from('<I',entry,0xc)[0]==1<<slot
    assert not any(entry[0x10:0x12c])
    scratch=p.read_reg(0x148c)
    struct.pack_into('<f',entry,8,128.)
    if a.mode=='scratch':
        struct.pack_into('<ff',entry,4,0.,4294967296.)
        entry[0x14d:0x152]=bytes(5);entry[0x15c:]=bytes(0x1e0-0x15c)
        for section in (0x160,0x1a0):
            entry[section]=1;entry[section+4]=1;entry[section+8:section+10]=bytes((0,31))
            struct.pack_into('<I',entry,section+12,0x148c)
        entry[0x164]=2;struct.pack_into('<II',entry,0x170,0x148c,0x10005124)
    b=bytearray(saved);b[off:off+0x1e0]=entry
    write_fb(SET,b);submitted=True;rpc('--vfe-set');rpc('--vfe-status')
    print(json.dumps({'mode':a.mode,'scratch_before':hex(scratch),'scratch_after':hex(p.read_reg(0x148c)),
        'variable_status':read_fb(p,STATUS+0x30+slot*0x30,0x30).hex()}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if submitted:
            try:rpc('--vfe-set')
            except Exception as e:print('original table bytes restored:',repr(e),flush=True)
    if status_saved is not None:write_fb(STATUS,status_saved)
    if scratch is not None:
        import mmap,os
        fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
        with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as bar:struct.pack_into('<I',bar,0x148c,scratch)
        os.close(fd)
    try:heap_query(p)
    finally:p.close()
