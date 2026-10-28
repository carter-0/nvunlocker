"""Test whether one PMU VFE SET executes three existing type-7 slots."""
import mmap
import os
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

ASSIGN = ((4,0x148c,0x14),(5,0x1490,0x15),(9,0x1494,0x19))
if '--order' in sys.argv:
    ASSIGN = ((4,0x148c,0x14),(5,0x148c,0x15),(9,0x148c,0x19))
if '--order45' in sys.argv:
    ASSIGN = ((4,0x148c,0x14),(5,0x148c,0x15),(9,0x1494,0x19))

def rpc(arg):
    for _ in range(4):
        cmd=[sys.executable,'pmu_raw_rpc.py',arg]
        if '--raw' in sys.argv:cmd.append('--no-heap')
        r = subprocess.run(cmd,
                           capture_output=True,text=True,timeout=15)
        if r.returncode == 0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)

def replace_entry(saved, slot, addr, value):
    b=bytearray(saved)
    off=0x30+slot*0x1e0
    e=bytearray(b[off:off+0x1e0])
    assert e[0]==7
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5)
    e[0x15c:]=bytes(0x1e0-0x15c)
    for s in (0x160,0x1a0):
        e[s]=1
        e[s+4]=1
        e[s+8:s+10]=bytes((0,31))
        struct.pack_into('<I',e,s+12,addr)
    e[0x164]=2
    struct.pack_into('<II',e,0x170,addr,value)
    b[off:off+0x1e0]=e
    return b

p=PmuAccess()
saved=ss=None
original={a:p.read_reg(a) for _,a,_ in ASSIGN}
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
try:
    heap_query(p)
    saved=read_fb(p,SET,SIZE)
    ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    b=saved
    for slot,addr,value in ASSIGN:
        b=replace_entry(b,slot,addr,value)
    write_fb(SET,b)
    rpc('--vfe-set')
    print('after-set',[(hex(a),hex(p.read_reg(a))) for _,a,_ in ASSIGN],flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if p.read_reg(0x10a7b0)==0:
            try:rpc('--vfe-set')
            except Exception as exc:print('restore RPC failed:',exc,flush=True)
        if ss is not None:write_fb(STATUS,ss)
    for addr,value in original.items():
        struct.pack_into('<I',bar,addr,value)
    print('scratch-restored',[(hex(a),hex(p.read_reg(a))) for _,a,_ in ASSIGN],flush=True)
    bar.close();os.close(fd)
    try:heap_query(p)
    finally:p.close()
