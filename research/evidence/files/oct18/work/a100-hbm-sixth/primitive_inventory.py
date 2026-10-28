"""Read-only PMU health and fuse override gates; does not issue raw PMU requests."""
import ctypes as C
import json,mmap,os,struct,sys
from pathlib import Path
from a100_rm import Session,BDF
s=Session()
try:
    usage=(C.c_uint32*3)(0x29,0,0)
    status=s.control(0x20803101,usage)
    result={'pmu_heap_query':{'status':status,'words':list(usage)}}
    arch=(C.c_uint32*2)(0x29,0)
    result['pmu_engine_arch']={'status':s.control(0x20803118,arch),'words':list(arch)}
    fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
    try:
        with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
            # No fuse programming controls, reset controls, or DMEM cursor writes.
            regs={'fuse_sw_override_enable':0x820040,'fuse_sw_override_disable':0x820084,
                  'feature_override_disable':0x8203f0,'feature_plm':0x823804,
                  'pmu_dmem_cursor0':0x10a1c0,'pmu_mailbox1':0x10a044,
                  'pmu_msg_head':0x10a4c8,'pmu_msg_tail':0x10a4cc,'pmu_bar0_errors':0x10a7b0}
            result['registers']={k:{'address':hex(a),'value':hex(struct.unpack_from('<I',bar,a)[0])} for k,a in regs.items()}
    finally:os.close(fd)
    text=json.dumps(result,indent=2)
    if len(sys.argv)>1:Path(sys.argv[1]).write_text(text+'\n')
    print(text,flush=True)
finally:s.close()
