import sys,struct,json
from analyze import DATA,LOAD,sx
T=set(int(x,0) for x in sys.argv[1:]);out={hex(t):{'qwords':[],'materializations':[]} for t in T}
for _,flags,off,base,pa,fs,ms,al in LOAD:
 b=memoryview(DATA)[off:off+fs]
 for t in T:
  pattern=struct.pack('<Q',t);pos=0
  while (pos:=DATA.find(pattern,off+pos,off+fs))!=-1:
   out[hex(t)]['qwords'].append(hex(base+pos-off));pos=pos-off+1
 for pos in range(0,len(b)-8,2):
  w=struct.unpack_from('<I',b,pos)[0]
  if w&127!=0x17:continue
  rd=(w>>7)&31
  n=struct.unpack_from('<I',b,pos+4)[0]
  if n&0x707f==0x13 and ((n>>15)&31)==rd:
   t=base+pos+sx(w&0xfffff000,32)+sx(n>>20,12)
   if t in T:out[hex(t)]['materializations'].append(hex(base+pos))
print(json.dumps(out,indent=2))
