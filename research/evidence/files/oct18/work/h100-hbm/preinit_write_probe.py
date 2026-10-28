"""Bounded volatile mirror probe before NVIDIA driver initialization; no OTP commands."""
import json,mmap,os,struct
from pathlib import Path
BDF='0000:01:00.0';root=Path('/sys/bus/pci/devices')/BDF
assert not Path('/sys/module/nvidia').exists(),'driver already loaded'
assert (root/'vendor').read_text().strip()=='0x10de' and (root/'device').read_text().strip()=='0x2331'
fd=os.open(root/'resource0',os.O_RDWR|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
R=lambda a:struct.unpack_from('<I',bar,a)[0]
def W(a,v):
    assert a in (0x820040,0x820814)
    struct.pack_into('<I',bar,a,v);return R(a)
def snapshot(label):
    print(json.dumps({'stage':label,'registers':{hex(a):hex(R(a)) for a in (0x820000,0x820040,0x820084,0x820814,0x820c14)}}),flush=True)
old={a:R(a) for a in (0x820040,0x820814)}
try:
    assert old=={0x820040:0,0x820814:0} and R(0x820c14)==0xc03000,old
    snapshot('before')
    W(0x820814,0xc03000);snapshot('control mirror same disable mask')
    W(0x820040,1);snapshot('request candidate override enable')
    if R(0x820040)==1:
        W(0x820814,0xc00000);snapshot('request enable one disabled controller pair')
        W(0x820814,0xc03000)
finally:
    W(0x820040,old[0x820040]);W(0x820814,old[0x820814]);snapshot('restored')
    bar.close();os.close(fd)
