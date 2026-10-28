"""Read GPU topology before NVIDIA driver initialization; no MMIO writes."""
import json,mmap,os,struct
from pathlib import Path
BDF='0000:01:00.0';root=Path('/sys/bus/pci/devices')/BDF
assert not Path('/sys/module/nvidia').exists(),'driver already loaded'
assert (root/'vendor').read_text().strip()=='0x10de' and (root/'device').read_text().strip()=='0x2331'
fd=os.open(root/'resource0',os.O_RDONLY|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
        addresses=(0,0x820000,0x820040,0x820084,0x8200f8,0x82013c,0x820814,0x820c14,0x820c18,0x820c1c,0x100ce0,0x9a0204,0x2243c,0x22458,0x10a040,0x10a044,0x8f0334)
        print(json.dumps({'stage':'after FLR, before driver load','registers':{hex(a):hex(struct.unpack_from('<I',bar,a)[0]) for a in addresses}}),flush=True)
finally:os.close(fd)
