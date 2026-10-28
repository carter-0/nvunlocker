"""Two exact GB202-native cache-policy changes, each followed by restoration."""
import ctypes as C,json,mmap,os,subprocess
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
mm=mmap.mmap(fd,0xc00000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
def read(a):return C.c_uint32.from_buffer(mm,a).value
def values():return [read(a) for a in (0xb0047c,0xb0067c)]
original=0x1ac00001
allowed={original,original&~(1<<25),original&~(1<<22)}
def write(v):
    assert v in allowed
    C.c_uint32.from_buffer(mm,0xb0027c).value=v
    actual=values()
    print(json.dumps({'requested':hex(v),'slices':[hex(x) for x in actual]}),flush=True)
    assert actual==[v,v]
child=None;touched=False
def wait_until(end):
    while True:
        line=child.stdout.readline()
        if not line:raise RuntimeError(('probe exit',child.poll()))
        if line.strip()==end:return
        print(line,end='',flush=True)
try:
    assert [read(a) for a in (0xb00390,0xb00590,0xb00790)]==[0xffffffdf]*3
    assert values()==[original]*2
    for cached in (False,True):
        env={**os.environ,'LD_PRELOAD':'/root/tensor-unlock/libowned_host_cache_next.so'}
        if cached:env['HOST_CACHE_ENABLE']='1'
        child=subprocess.Popen(['/root/tensor-unlock/host_cache_quota_probe_next'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1,env=env)
        wait_until('READY')
        for name,v in [('baseline',original),('native_clear25',original&~(1<<25)),('restored25',original),('native_clear22',original&~(1<<22)),('restored22',original)]:
            touched=True;write(v)
            stage=f'{name}_cached{int(cached)}'
            child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE')
            assert values()==[v]*2
        child.stdin.write('quit\n');child.stdin.flush()
        assert child.wait(timeout=20)==0;child=None
finally:
    if touched:write(original)
    if child is not None:
        if child.poll() is None:
            try:child.stdin.write('quit\n');child.stdin.flush()
            except BrokenPipeError:pass
        assert child.wait(timeout=20)==0
    mm.close();os.close(fd)
