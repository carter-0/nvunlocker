"""Bounded native-confirmed system-memory way quota; restore exact preimage."""
import ctypes as C,json,mmap,os,subprocess
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
mm=mmap.mmap(fd,0x180000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
def read(a):return C.c_uint32.from_buffer(mm,a).value
def values():return [read(0x1402ac+i*0x2000) for i in range(16)]
def write(v):
    assert v in (0x0b030a0c,0x0b030e0c)
    C.c_uint32.from_buffer(mm,0x17e2ac).value=v
    print(json.dumps({'requested':hex(v),'readback':hex(read(0x17e2ac)),'unicast':[hex(x) for x in values()]}),flush=True)
    assert values()==[v]*16
child=None;touched=False
def wait_until(end):
    while True:
        line=child.stdout.readline()
        if not line:raise RuntimeError(('probe exit',child.poll()))
        if line.strip()==end:return
        print(line,end='',flush=True)
try:
    assert [read(0x140390+i*0x2000) for i in range(16)]==[0xffffffdf]*16
    child=subprocess.Popen(['/root/tensor-unlock/host_cache_quota_probe_next'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1,env={**os.environ,"HOST_CACHE_ENABLE":"1","LD_PRELOAD":"/root/tensor-unlock/libowned_host_cache_next.so"})
    wait_until('READY');assert values()==[0x0b030a0c]*16
    for stage,value in [('sysways10',0x0b030a0c),('sysways14',0x0b030e0c),('restored10',0x0b030a0c)]:
        touched=True;write(value)
        child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE')
        print(json.dumps({'stage_after':stage,'actual_after':hex(read(0x17e2ac))}),flush=True)
finally:
    if touched:write(0x0b030a0c)
    if child is not None:
        if child.poll() is None:
            try:child.stdin.write('quit\n');child.stdin.flush()
            except BrokenPipeError:pass
        assert child.wait(timeout=20)==0
    mm.close();os.close(fd)
