"""Try the documented GSP core switch while the stock driver is unloaded."""
import mmap, os, struct, subprocess, time

BASE = '/sys/bus/pci/devices/0000:00:07.0/'
assert open(BASE+'device').read().strip() == '0x2b85'

def cmd(*args):
    subprocess.run(args, check=True, timeout=30)

def snapshot(m):
    return {f'{x:06x}': f'{struct.unpack_from("<I",m,x)[0]:08x}'
            for x in (0x1100f4,0x110100,0x110104,0x110180,0x1101c0,
                      0x111388,0x111668,0x823804,0x82381c,0x823820)}

try:
    cmd('systemctl','stop','nvidia-persistenced')
    for module in ('nvidia_uvm','nvidia_drm','nvidia_modeset','nvidia'):
        cmd('modprobe','-r',module)
    fd = os.open(BASE+'resource0', os.O_RDWR | os.O_SYNC)
    try:
        with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as m:
            print('before',snapshot(m),flush=True)
            # Mirrors kflcnSwitchToFalcon_GA102: CORE_SELECT=FALCON, VALID=0.
            struct.pack_into('<I',m,0x111668,0)
            time.sleep(.05)
            print('after-core-switch',snapshot(m),flush=True)
    finally: os.close(fd)
finally:
    # Stock teardown and PCI FLR form the already tested recovery path.
    with open(BASE+'reset','w') as f: f.write('1')
    cmd('modprobe','nvidia')
    cmd('modprobe','nvidia_uvm')
    cmd('systemctl','start','nvidia-persistenced')
    cmd('nvidia-smi','-pm','1')
    cmd('nvidia-smi','--query-gpu=name,temperature.gpu','--format=csv,noheader')
