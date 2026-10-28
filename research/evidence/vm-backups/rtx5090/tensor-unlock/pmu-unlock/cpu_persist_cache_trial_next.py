"""Test bounded host-MMIO L2 quota changes after PMU helper has been removed."""
import ctypes as C,json,mmap,os,subprocess,argparse
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query

ap=argparse.ArgumentParser();ap.add_argument('--ways',type=int,choices=(12,14,15),default=14)
ways=ap.parse_args().ways;candidate=0x04000305|(ways<<16)
p=PmuAccess();child=None;original=None;mm=None;fd=None;touched=False
unicast=[0x1402ac+0x2000*i for i in range(16)]
def write(value):
    assert value in (0x040a0305,candidate)
    C.c_uint32.from_buffer(mm,0x17e2ac).value=value
    actual=C.c_uint32.from_buffer(mm,0x17e2ac).value
    print(json.dumps({'cpu_write':hex(value),'readback':hex(actual)}),flush=True)
    return actual
def wait_until(end):
    while True:
        line=child.stdout.readline()
        if not line:raise RuntimeError(('benchmark exited',child.poll()))
        if line.strip()==end:return
        print(line,end='',flush=True)
def snapshot(stage):
    values=[p.read_reg(a) for a in unicast]
    print(json.dumps({'stage':stage,'set_mgmt0':hex(p.read_reg(0x17e2ac)),
                     'unicast':[hex(v) for v in values],
                     'helper_type':read_fb(p,0x7f4dc13e0,4).hex()}),flush=True)
    return values
def benchmark(stage):
    child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE');snapshot(stage+'-after')
try:
    heap_query(p)
    assert read_fb(p,0x7f4dc13e0,4)==bytes.fromhex('0d000000')
    masks=[p.read_reg(0x140390+i*0x2000) for i in range(16)]
    print(json.dumps({'plm_after_stock_reload':[hex(v) for v in masks]}),flush=True)
    assert all(v==0xffffffdf for v in masks),'PL0 permission did not persist through stock reload'
    fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
    mm=mmap.mmap(fd,0x180000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
    child=subprocess.Popen(['/root/tensor-unlock/persist_cache_probe_next'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1)
    wait_until('READY');original=p.read_reg(0x17e2ac);assert original==0x040a0305
    assert all(v==original for v in snapshot('baseline-before'))
    benchmark('cpu-baseline-60MiB')
    touched=True;write(candidate)
    if all(v==candidate for v in snapshot('candidate-before')):
        benchmark(f'cpu-candidate-{ways}-ways')
    else:print(json.dumps({'cpu_control_worked':False}),flush=True)
    write(original);assert all(v==original for v in snapshot('restored-before'));touched=False
    benchmark('cpu-restored-60MiB')
finally:
    if touched:write(original)
    if child is not None:
        if child.poll() is None:child.stdin.write('quit\n');child.stdin.flush()
        assert child.wait(timeout=20)==0
    if mm is not None:mm.close()
    if fd is not None:os.close(fd)
    heap_query(p);p.close()
