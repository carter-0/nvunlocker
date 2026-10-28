"""Atomically verify staged FSP PRC bytes before a PMU PL2 queue submit."""
import json
import struct
import subprocess
import sys
import time

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

EC, ED = 0x8f2ae0, 0x8f2ae4
QH, QT, MH, MT = 0x8f2c20, 0x8f2c24, 0x8f2ca0, 0x8f2ca4
BASE, MSG = 0x1000, 0x1200
PACKET = (0xc1000000, 0x1310de7e, 0x0005020c)
if '--caps' in sys.argv:
    PACKET = (0xc1000000, 0x1610de7e, 0x13)
if '--hulk-empty' in sys.argv:
    PACKET = (0xc1000000, 0x1110de7e, 0x00)
if '--gspcomm-cap' in sys.argv:
    PACKET = (0xc1000000, 0x1610de7e, 0x21)
if '--reset-cap' in sys.argv:
    PACKET = (0xc1000000, 0x1610de7e, 0x04)
if '--type-1b-cap' in sys.argv:
    PACKET = (0xc1000000, 0x1610de7e, 0x1b)

def rpc(arg):
    for _ in range(12):
        r = subprocess.run([sys.executable,'pmu_raw_rpc.py',arg,'--no-heap'],
                           capture_output=True,text=True,timeout=15)
        if r.returncode == 0: return
        if ('queue moved before submit' not in r.stderr and
                not r.stderr.rstrip().endswith('AssertionError')):
            raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)

def replace(saved,slot,steps):
    b=bytearray(saved)
    off=0x30+slot*0x1e0
    e=bytearray(b[off:off+0x1e0])
    assert e[0]==7 and 1<=len(steps)<=3
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5)
    e[0x15c:]=bytes(0x1e0-0x15c)
    e[0x160]=len(steps)
    for i,step in enumerate(steps):
        addr,value,*bit_range=step
        low,high=bit_range if bit_range else (0,31)
        s=0x164+i*20
        e[s]=1 if value is None else 2
        e[s+4:s+6]=bytes((low,high))
        struct.pack_into('<III',e,s+8,addr,
                         0 if value is None else addr,
                         0 if value is None else value)
    e[0x1a0]=1;e[0x1a4]=1;e[0x1a8:0x1aa]=bytes((0,31))
    struct.pack_into('<I',e,0x1ac,0x148c)
    b[off:off+0x1e0]=e
    return b

p=PmuAccess()
saved=ss=None
def queue():return [p.read_reg(a) for a in (QH,QT,MH,MT)]
def queue2():return [p.read_reg(a) for a in (0x8f2c10,0x8f2c14,0x8f2c90,0x8f2c94)]
def word(off):
    # The VFE result ORs all segments. Mask the cursor segment to bit 31,
    # which is zero for our bounded EMEM offsets, leaving only the data word.
    write_fb(SET,replace(saved,9,[(EC,off,31,31),(ED,None)]))
    rpc('--vfe-set');rpc('--vfe-status')
    st=read_fb(p,STATUS+0x30+9*0x30,0x30)
    return struct.unpack_from('<I',st,0x18)[0]

try:
    heap_query(p)
    assert p.read_reg(0x200bc)==0xff
    assert queue()==[BASE,BASE,MSG,MSG],queue()
    saved=read_fb(p,SET,SIZE);ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    b=saved
    b=replace(b,4,[(EC,BASE),(ED,PACKET[0]),(EC,BASE+4)])
    b=replace(b,5,[(ED,PACKET[1]),(EC,BASE+8),(ED,PACKET[2])])
    for slot,offset in ((7,BASE),(9,BASE+4),(11,BASE+8)):
        b=replace(b,slot,[(EC,offset,31,31),(ED,None)])
    b=replace(b,14,[(QT,BASE+8),(QH,BASE)])
    write_fb(SET,b)
    rpc('--vfe-set')
    rpc('--vfe-status')
    staged=[]
    for slot in (7,9,11):
        st=read_fb(p,STATUS+0x30+slot*0x30,0x30)
        staged.append(struct.unpack_from('<I',st,0x18)[0])
    print(json.dumps({'requested':[hex(x) for x in PACKET],
                      'staged-before-submit':[hex(x) for x in staged],
                      'staged-match':staged==list(PACKET),
                      'after-set':[hex(x) for x in queue()],
                      'after-set-ch2':[hex(x) for x in queue2()],
                      'pmu-error':hex(p.read_reg(0x10a7b0))}),flush=True)
    seen=[]
    deadline=time.monotonic()+1.5
    while time.monotonic()<deadline:
        q=(queue(),queue2())
        if q not in seen:seen.append(q)
        if q[0][2]!=q[0][3] or q[1][2]!=q[1][3]:break
        time.sleep(.002)
    print(json.dumps({'queue-transitions':[[[hex(x) for x in ch] for ch in q] for q in seen]}),flush=True)
    got=[word(BASE+i*4) for i in range(3)]
    msg=[word(MSG+i*4) for i in range(6)]
    print(json.dumps({'command-bytes':[hex(x) for x in got],
                      'message-bytes':[hex(x) for x in msg],
                      'final-queue':[hex(x) for x in queue()],
                      'final-ch2':[hex(x) for x in queue2()]}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if p.read_reg(0x10a7b0)==0:
            try:rpc('--vfe-set')
            except Exception as exc:print('restore RPC failed',exc,flush=True)
        if ss is not None:write_fb(STATUS,ss)
    try:heap_query(p)
    finally:p.close()
