"""Compare FSP CAPS_QUERY through PMU PL2 with the known host request."""
import json
import mmap
import os
import struct
import subprocess
import sys
import time

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

EC, ED = 0x8f2ad0, 0x8f2ad4
QH, QT, MH, MT = 0x8f2c10, 0x8f2c14, 0x8f2c90, 0x8f2c94
BASE = 0x800
PACKET = (0xc0000000, 0x1610de7e, 0x21)

def rpc(arg):
    for _ in range(4):
        r=subprocess.run([sys.executable,'pmu_raw_rpc.py',arg,'--no-heap'],
                         capture_output=True,text=True,timeout=15)
        if r.returncode==0:return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)

def replace(saved,slot,steps):
    b=bytearray(saved);off=0x30+slot*0x1e0
    e=bytearray(b[off:off+0x1e0])
    assert e[0]==7 and 1<=len(steps)<=3
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5)
    e[0x15c:]=bytes(0x1e0-0x15c)
    e[0x160]=len(steps)
    for i,(addr,value) in enumerate(steps):
        s=0x164+i*20
        e[s]=2;e[s+4:s+6]=bytes((0,31))
        struct.pack_into('<III',e,s+8,addr,addr,value)
    e[0x1a0]=1;e[0x1a4]=1;e[0x1a8:0x1aa]=bytes((0,31))
    struct.pack_into('<I',e,0x1ac,0x148c)
    b[off:off+0x1e0]=e
    return b

p=PmuAccess()
saved=ss=None
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
def rd(a):return struct.unpack_from('<I',bar,a)[0]
def wr(a,v):struct.pack_into('<I',bar,a,v);return rd(a)
def queue():return [rd(a) for a in (QH,QT,MH,MT)]
try:
    heap_query(p)
    assert p.read_reg(0x200bc)==0xff
    assert queue()==[BASE]*4,queue()
    saved=read_fb(p,SET,SIZE);ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    b=saved
    b=replace(b,4,[(EC,BASE),(ED,PACKET[0]),(EC,BASE+4)])
    b=replace(b,5,[(ED,PACKET[1]),(EC,BASE+8),(ED,PACKET[2])])
    b=replace(b,9,[(QT,BASE+8),(QH,BASE)])
    write_fb(SET,b)
    rpc('--vfe-set')
    print(json.dumps({'after-pmu-set':[hex(x) for x in queue()],
                      'pmu-error':hex(p.read_reg(0x10a7b0))}),flush=True)
    deadline=time.monotonic()+2
    while rd(MH)==rd(MT) and time.monotonic()<deadline:
        time.sleep(.005)
    q=queue()
    print(json.dumps({'after-wait':[hex(x) for x in q]}),flush=True)
    if q[2]!=q[3]:
        n=(q[3]-q[2]+4)//4
        assert 2<=n<=32,n
        old=rd(EC)
        try:
            wr(EC,BASE|(1<<25))
            reply=[rd(ED) for _ in range(n)]
        finally:wr(EC,old)
        print(json.dumps({'reply':[hex(x) for x in reply],
                          'word_count':n}),flush=True)
        wr(MT,q[2])
        print(json.dumps({'acknowledged':[hex(x) for x in queue()]}),flush=True)
    else:
        old=rd(EC)
        try:
            wr(EC,BASE|(1<<25))
            staged=[rd(ED) for _ in range(3)]
        finally:wr(EC,old)
        print(json.dumps({'staged-or-stale':[hex(x) for x in staged]}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if p.read_reg(0x10a7b0)==0:
            try:rpc('--vfe-set')
            except Exception as exc:print('restore RPC failed',exc,flush=True)
        if ss is not None:write_fb(STATUS,ss)
    bar.close();os.close(fd)
    try:heap_query(p)
    finally:p.close()
