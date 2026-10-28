import ctypes as C,json,mmap,os,struct
from pathlib import Path
from access import Session
class OEM(C.Structure):
    _fields_=[('buildDate',C.c_uint32),('marketingName',C.c_char*24),('serialNumber',C.c_char*16),
      ('memoryManufacturer',C.c_char),('memoryPartID',C.c_char*20),('memoryDateCode',C.c_char*6),
      ('productPartNumber',C.c_char*20),('boardRevision',C.c_char*3),('boardType',C.c_char),
      ('board699PartNumber',C.c_char*20),('board965PartNumber',C.c_char*20)]
p=Session()
try:
    o=OEM();status=p.control(0x2080013f,o)
    print(json.dumps({'oem_status':status,'size':C.sizeof(o),'fields':{n:(getattr(o,n).decode('ascii',errors='replace') if isinstance(getattr(o,n),bytes) else getattr(o,n)) for n,t in OEM._fields_}}),flush=True)
    fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as b:
        data=b''.join(struct.pack('<I',struct.unpack_from('<I',b,0x300000+i)[0]) for i in range(0,4096,4))
        Path('prom-firstpage.bin').write_bytes(data)
        print(json.dumps({'prom_prefix':data[:64].hex(),'unique_words':len(set(struct.unpack('<1024I',data)))}),flush=True)
    os.close(fd)
finally:p.close()
