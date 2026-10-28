"""One read-only FSP capability query through PMU-accessible channel 4.

Run only on an idle disposable VM. Perform a PCIe FLR immediately afterward
to clear the channel's command buffer and any unsolicited reply.
"""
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
PACKET = (0xc0001000, 0x1610de7e, 0x13)

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def make_table(saved, steps):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1e0
    e = bytearray(b[off:off+0x1e0])
    assert e[0] == 7 and 1 <= len(steps) <= 3
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    e[0x160] = len(steps)
    for i, (addr, value) in enumerate(steps):
        s = 0x164 + i * 20
        e[s] = 1 if value is None else 2
        e[s+4:s+6] = bytes((0, 31))
        struct.pack_into('<III', e, s+8, addr,
                         0 if value is None else addr,
                         0 if value is None else value)
    e[0x1a0] = 1
    e[0x1a4] = 1
    e[0x1a8:0x1aa] = bytes((0, 31))
    struct.pack_into('<I', e, 0x1ac, 0x148c)
    b[off:off+0x1e0] = e
    return b

p = PmuAccess()
saved = ss = None
def queue(): return [p.read_reg(a) for a in (QH,QT,MH,MT)]
def run(steps):
    write_fb(SET,make_table(saved,steps))
    rpc('--vfe-set')
    rpc('--vfe-status')
    st=read_fb(p,STATUS+0x30+9*0x30,0x30)
    return struct.unpack_from('<I',st,0x18)[0]
def emem_word(offset): return run([(EC,offset),(ED,None)])

try:
    heap_query(p)
    assert p.read_reg(0x200bc)==0xff
    assert queue()==[BASE,BASE,MSG,MSG],queue()
    saved=read_fb(p,SET,SIZE)
    ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    original=[emem_word(BASE+i*4) for i in range(3)]
    prior_msg=[emem_word(MSG+i*4) for i in range(6)]
    print(json.dumps({'before-queue':[hex(v) for v in queue()],
                      'original-command':[hex(v) for v in original],
                      'original-msg':[hex(v) for v in prior_msg]}),flush=True)
    assert queue()==[BASE,BASE,MSG,MSG],queue()
    for i,word in enumerate(PACKET):
        got=run([(EC,BASE+i*4),(ED,word),(ED,None)])
        assert got==word,(i,hex(got),hex(word))
        assert queue()==[BASE,BASE,MSG,MSG],queue()
        print(json.dumps({'staged':i,'value':hex(got)}),flush=True)
    write_fb(SET,make_table(saved,[(QT,BASE+8),(QH,BASE)]))
    rpc('--vfe-set')
    print(json.dumps({'submitted-queue':[hex(v) for v in queue()]}),flush=True)
    deadline=time.monotonic()+1.5
    while queue()[2]==queue()[3] and time.monotonic()<deadline:
        time.sleep(.005)
    print(json.dumps({'after-queue':[hex(v) for v in queue()]}),flush=True)
    current_msg=[emem_word(MSG+i*4) for i in range(6)]
    print(json.dumps({'after-msg':[hex(v) for v in current_msg],
                      'changed':current_msg!=prior_msg,
                      'pmu-error':hex(p.read_reg(0x10a7b0))}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if p.read_reg(0x10a7b0)==0:
            try:rpc('--vfe-set')
            except Exception as exc:print('restore RPC failed',exc,flush=True)
        if ss is not None:write_fb(STATUS,ss)
    try:heap_query(p)
    finally:p.close()
