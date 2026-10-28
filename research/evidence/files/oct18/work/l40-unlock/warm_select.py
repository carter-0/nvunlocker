import ctypes as C,mmap,os,sys,json
from pathlib import Path
base=Path('/sys/bus/pci/devices/0000:01:00.0')
assert (base/'device').read_text().strip()=='0x26b5'
lib=C.CDLL('libcuda.so.1')
def check(rc):
 if rc: raise RuntimeError('CUDA '+str(rc))
check(lib.cuInit(0)); context=C.c_void_p(); check(lib.cuCtxCreate_v2(C.byref(context),0,0))
ptx=b".version 8.0\n.target sm_89\n.address_size 64\n.visible .entry warm(){ret;}\n"
module=C.c_void_p(); function=C.c_void_p()
check(lib.cuModuleLoadData(C.byref(module),C.c_char_p(ptx)))
check(lib.cuModuleGetFunction(C.byref(function),module,C.c_char_p(b'warm')))
check(lib.cuLaunchKernel(function,1,1,1,32,1,1,0,None,None,None))
check(lib.cuCtxSynchronize())
fd=os.open(base/'resource0' ,os.O_RDWR|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as m:
 def rd(a):return C.c_uint32.from_buffer(m,a).value
 print('before',*[hex(rd(a)) for a in [0x823804,0x82381c,0x823820]],flush=True)
 assert rd(0x823804)==0xffffffff
 for a,v in [(0x823820,int(sys.argv[2],0)),(0x82381c,int(sys.argv[1],0))]: C.c_uint32.from_buffer(m,a).value=v
 print('written',*[hex(rd(a)) for a in [0x82381c,0x823820]],flush=True)
 import subprocess
 r=subprocess.run(['/tmp/precision_cycles_probe','8','8191','1'],stdout=open(sys.argv[3],'w'))
 print('after',*[hex(rd(a)) for a in [0x82381c,0x823820]],'probe_exit',r.returncode,flush=True)
 if r.returncode: raise SystemExit(r.returncode)
os.close(fd)
check(lib.cuCtxDestroy_v2(context))
