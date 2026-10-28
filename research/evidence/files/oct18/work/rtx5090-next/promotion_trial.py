"""Change only the firmware-confirmed 64/128-byte promotion fields; restore."""
import ctypes as C,json,mmap,os,subprocess
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
mm=mmap.mmap(fd,0x180000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
def read(a):return C.c_uint32.from_buffer(mm,a).value
def values():return [read(0x140498+i*0x2000) for i in range(16)]
def write(v):
    assert v in (0,0x50000,0xa0000)
    C.c_uint32.from_buffer(mm,0x17e298).value=v
    print(json.dumps({'requested':hex(v),'readback':hex(read(0x17e298)),'unicast':[hex(x) for x in values()]}),flush=True)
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
    child=subprocess.Popen(['/root/tensor-unlock/promotion_probe_next'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1)
    wait_until('READY');assert values()==[0]*16
    for stage,value in [('baseline',0),('promote64',0x50000),('promote128',0xa0000),('restored',0)]:
        touched=True;write(value)
        child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE')
        print(json.dumps({'stage_after':stage,'actual_after':hex(read(0x17e298))}),flush=True)
finally:
    if touched:write(0)
    if child is not None:
        if child.poll() is None:
            try:child.stdin.write('quit\n');child.stdin.flush()
            except BrokenPipeError:pass
        assert child.wait(timeout=20)==0
    mm.close();os.close(fd)
