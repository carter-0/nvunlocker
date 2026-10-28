"""Compare one bounded L2 eviction-priority quota change; restore before exit."""
import json
import argparse
import struct
import subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

ap=argparse.ArgumentParser()
ap.add_argument('--ways',type=int,choices=(12,14,15),default=12)
ways=ap.parse_args().ways
candidate=0x04000305 | (ways<<16)
ADDRESS=0x17e2ac
UNICAST=[0x1402ac+0x2000*i for i in range(16)]
p=PmuAccess();saved=None;child=None;original=None;touched=False

def write(value):
    assert value in (0x040a0305,candidate)
    descriptor=bytearray(saved)
    struct.pack_into('<II',descriptor,0x30+0x170,ADDRESS,value)
    write_fb(SET,descriptor)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0

def snapshot(stage):
    values=[p.read_reg(a) for a in UNICAST]
    row={'stage':stage,'set_mgmt0':hex(p.read_reg(ADDRESS)),
         'unicast_mgmt0':[hex(x) for x in values],'set_mgmt1':hex(p.read_reg(0x17e2bc))}
    print(json.dumps(row),flush=True)
    return values

def wait_until(end):
    while True:
        line=child.stdout.readline()
        if not line:raise RuntimeError(('benchmark exited',child.poll()))
        if line.strip()==end:return
        print(line,end='',flush=True)

def benchmark(stage):
    child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE')
    snapshot(stage+'-after')

try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    assert (p.read_reg(0x823808),p.read_reg(0x82381c),p.read_reg(0x823820))==(0x900088,0x88888088,8)
    child=subprocess.Popen(['/root/tensor-unlock/persist_cache_probe_next'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1)
    wait_until('READY')
    original=p.read_reg(ADDRESS)
    assert original==0x040a0305,hex(original)
    assert all(x==original for x in snapshot('baseline-before'))
    benchmark('baseline-60MiB')
    assert p.read_reg(ADDRESS)==original
    touched=True;write(candidate)
    values=snapshot('candidate-before')
    if all(x==candidate for x in values):benchmark(f'candidate-{ways}-ways')
    else:print(json.dumps({'candidate_applied':False}),flush=True)
    write(original);assert all(x==original for x in snapshot('restored-before'))
    touched=False
    benchmark('restored-60MiB')
finally:
    if saved is not None:
        if touched:write(original)
        write_fb(SET,saved);assert rpc('--vfe-set')==0
    if child is not None:
        if child.poll() is None:
            child.stdin.write('quit\n');child.stdin.flush()
        assert child.wait(timeout=20)==0
    heap_query(p);p.close()
