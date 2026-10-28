"""Inspect controller access before/after ordinary driver teardown; no MMIO writes."""
import mmap, os, struct, subprocess

BASE = '/sys/bus/pci/devices/0000:00:07.0/'
assert open(BASE+'device').read().strip() == '0x2b85'
OFFSETS = (0xf4, 0x100, 0x104, 0x180, 0x1c0, 0x240, 0x13ec, 0x1668)

def snap(label):
    fd = os.open(BASE+'resource0', os.O_RDONLY | os.O_SYNC)
    try:
        with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as m:
            vals = {f'{base+x:06x}': f'{struct.unpack_from("<I",m,base+x)[0]:08x}'
                    for base in (0x110000, 0x840000) for x in OFFSETS}
            vals.update({f'{x:06x}':f'{struct.unpack_from("<I",m,x)[0]:08x}'
                         for x in (0x823804,0x82381c,0x823820)})
            print(label, vals, flush=True)
    finally: os.close(fd)

def cmd(*args, check=True):
    subprocess.run(args, check=check, timeout=30)

snap('active')
try:
    cmd('systemctl','stop','nvidia-persistenced')
    for module in ('nvidia_uvm','nvidia_drm','nvidia_modeset','nvidia'):
        cmd('modprobe','-r',module)
    snap('driver-unloaded')
finally:
    cmd('modprobe','nvidia')
    cmd('modprobe','nvidia_uvm')
    cmd('systemctl','start','nvidia-persistenced')
    cmd('nvidia-smi','-pm','1')
    cmd('nvidia-smi','--query-gpu=name,temperature.gpu','--format=csv,noheader')
snap('restored')
