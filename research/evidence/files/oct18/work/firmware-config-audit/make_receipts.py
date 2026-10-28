from pathlib import Path
import contextlib, hashlib, json, struct
import disasm as d
import trace_hal as tr
OUT=Path('work/firmware-config-audit')
FILES={
 '580.95.05':Path('work/root-analysis/gb202/gsp_rm_inner_1a0040.elf'),
 '580.159.03':Path('work/rtx4090-unlock/remote/ad102-candidate/gsp_rm_inner_ad102_580.159.03.elf'),
}
OLD=[('generic-default-stub',0x1155b98,0x10),('generic-constructor',0x1156fc8,0x80c),('config-consumers',0x14ac420,0x90),('selected-callback',0x14a9350,0x60),('selected-write-method',0x1400500,0x2e4),('raw-address-resolver',0x13faddc,0x18),('nested-class-creation',0x143166a,0x52),('nested-class-initialization',0x19a0754,0x1510),('conditional-access-object-initialization',0x19a3374,0x200),('conditional-access-predicates',0x1454810,0x50)]
NEW=[('config-consumers',0x14b1f6e,0x60),('selected-callback',0x14af2e4,0x60),('selected-write-method',0x14049fc,0x2e4),('raw-address-resolver',0x13ff2d8,0x18),('nested-class-initialization',0x19ad300,0x1510)]
meta={}
for version,p in FILES.items():
 b=p.read_bytes();d.BIN=b;tr.BIN=b
 meta[version]={'input':str(p),'sha256':hashlib.sha256(b).hexdigest()}
 with (OUT/(version+'-disassembly.txt')).open('w') as f, contextlib.redirect_stdout(f):
  print('Input:',p,'\nSHA256:',meta[version]['sha256'])
  for name,a,n in OLD if version=='580.95.05' else NEW:
   print('\n',name,hex(a),hex(n));d.dis(a,n)
 for name,chip in [('gb202',69),('ad102',52)] if version=='580.95.05' else [('ad102',52)]:
  start=0x1afdf80 if version=='580.95.05' else 0x1b11ee0
  t=tr.Trace(start,chip);result=t.run(None)
  stores=[{'pc':hex(a),'value':hex(c)} for a,b,c in t.stores if b==0x100000918]
  meta[version][name]={'chip_hal_index':chip,'binder':hex(start),'completion':result[0],'return_pc':hex(result[1]),'step_count':len(t.path),'slot_918_stores':stores}
  with (OUT/(name+'-'+version+'-binder-full-path.dis')).open('w') as f:
   for a,m,p in t.path:f.write(f'{a:08x} {m:10} {p}\n')
  for slot in [0x130,0x160]:
   start=0x19a0816 if version=='580.95.05' else 0x19ad3c2
   t=tr.Trace(start,chip);t.reg['s1']=0x100000000;t.reg['s2']=0x200000000;r=t.run(0x100000000+slot)
   meta[version][name]['nested_'+hex(slot)]={'store_pc':hex(r[1]),'value':hex(r[2])}
   with (OUT/(name+'-'+version+'-nested'+hex(slot)+'-path.dis')).open('w') as f:
    for a,m,p in t.path:f.write(f'{a:08x} {m:10} {p}\n')
(OUT/'audit-summary.json').write_text(json.dumps(meta,indent=2)+'\n')
print(json.dumps(meta,indent=2))
