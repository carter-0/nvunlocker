"""Read-only GA100 topology from documented RM interfaces and published registers."""
import ctypes as C
import json
import mmap
import os
import struct
import sys
from pathlib import Path
from a100_rm import Session,BDF,GPU_UUID

class FbInfo(C.Structure):
    _fields_=[('count',C.c_uint32),('pointer',C.c_uint64)]

labels={4:'fbpa_count',7:'ram_size_kib',8:'total_ram_kib',9:'heap_kib',11:'bus_width',
        12:'ram_cfg',13:'ram_type',14:'bank_count',20:'fbpa_mask',25:'fbp_count',26:'fbp_mask',
        27:'l2_bytes',28:'vendor_id',32:'usable_ram_kib',34:'ltc_count',35:'lts_count',
        37:'pseudo_channel',43:'ltc_mask',45:'fbpa_ecc',53:'ecc_status_size'}
s=Session()
try:
    result={'uuid':GPU_UUID,'bdf':BDF,'driver':'580.126.09','fb_info':{},'registers':{},'partitions':[]}
    for index,label in labels.items():
        item=(C.c_uint32*2)(index,0xa5a5a5a5)
        params=FbInfo(count=1,pointer=C.addressof(item))
        status=s.control(0x20801301,params)
        result['fb_info'][label]={'index':hex(index),'status':status,'value':item[1] if status==0 else None}
    fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
    try:
        with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
            addresses=(0,0x22430,0x22434,0x22438,0x2243c,0x22450,0x22454,0x2245c,
                       0x100ce0,0x820c14,0x820d38,0x82380c,0x823814)
            for address in addresses:result['registers'][hex(address)]=hex(struct.unpack_from('<I',bar,address)[0])
            nfbp=int(result['registers']['0x22438'],16)&31
            assert 1<=nfbp<=24,nfbp
            for i in range(nfbp):
                address=0x820d70+4*i
                result['registers'][hex(address)]=hex(struct.unpack_from('<I',bar,address)[0])
    finally:os.close(fd)
    for index in range(nfbp):
        entry={'physical_fbp':index}
        for kind,label in ((2,'ltc'),(3,'lts'),(4,'fbpa'),(10,'fbpa_subp'),(12,'logical')):
            params=(C.c_ubyte*3848)()
            struct.pack_into('<H',params,0,1)
            struct.pack_into('<H',params,8,kind)
            struct.pack_into('<I',params,12,0xffffffff)
            struct.pack_into('<I',params,16,index)
            status=s.control(0x20801346,params)
            query_status=struct.unpack_from('<I',params,12)[0]
            entry[label]={'status':status,'query_status':query_status,
                          'value':struct.unpack_from('<I',params,20)[0] if status==query_status==0 else None}
        result['partitions'].append(entry)
    text=json.dumps(result,indent=2)
    if len(sys.argv)>1:Path(sys.argv[1]).write_text(text+'\n')
    print(text,flush=True)
finally:s.close()
