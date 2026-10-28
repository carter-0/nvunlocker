"""Read-only memory geometry/floorsweep snapshot for the pinned A100.

GA100 register names beyond published nvgpu headers are research candidates
from the CMP170HX primary experiment catalogue, not proof of manufacturing cause.
"""
import json,mmap,os,struct,sys
from pathlib import Path
from a100_rm import Session,BDF
s=Session()
try:
    fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
    try:
        with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
            read=lambda a: struct.unpack_from('<I',bar,a)[0]
            regs={
                'opt_fbp_disable':0x820364,'opt_fbpa_disable':0x820368,'opt_fbio_disable':0x82036c,
                'opt_l2_disable':0x8202c4,'candidate_fbp_defective':0x8205cc,
                'candidate_fbpa_defective':0x8205d0,'candidate_fbio_defective':0x8205d4,
                'candidate_l2_defective':0x8205e8,'ctrl_fbio':0x820814,'ctrl_fbpa':0x820818,
                'ctrl_fbp':0x820938,'status_fbio':0x820c14,'status_fbpa':0x820c18,
                'status_fbp':0x820d38,'status_half_fbpa':0x820c00,
                'lmr':0x100ce0,'active_ltcs':0x100800,'mmu_active_ltcs':0x100ec0,
                'fbpa_active_fbps':0x9a0164,'cfg0':0x9a0200,'cfg1':0x9a0204,'cstatus':0x9a020c,
                'fbpa_plm':0x9a0148,'memory_write_secure':0x820618,
                'hbm_cfg0':0x9a038c,'training_status':0x9a0974,
                'i1500_shadow_wir':0x9a3cc0,'i1500_shadow_wdr':0x9a3cc4,'i1500_status':0x9a3cc8}
            result={'registers':{k:{'address':hex(a),'value':hex(read(a))} for k,a in regs.items()},'fbpas':[]}
            for i in range(24):
                base=0x900000+i*0x4000
                result['fbpas'].append({'index':i,'base':hex(base),
                    'cfg0':hex(read(base+0x200)),'cfg1':hex(read(base+0x204)),
                    'cstatus':hex(read(base+0x20c))})
    finally:os.close(fd)
    text=json.dumps(result,indent=2)
    if len(sys.argv)>1:Path(sys.argv[1]).write_text(text+'\n')
    print(text,flush=True)
finally:s.close()
