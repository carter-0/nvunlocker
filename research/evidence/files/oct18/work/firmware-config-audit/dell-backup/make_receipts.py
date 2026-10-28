from disasm import *
import contextlib,hashlib,json,struct
from pathlib import Path
out=Path('work/firmware-config-audit/dell-backup')
def cstr(a):
 o=off(a);return B[o:B.find(b'\0',o)].decode('utf-8','replace')
options=[]
for idx in range(11):
 a=0x658dde0+idx*0x28
 name,ch,narg,param,flags,desc=struct.unpack_from('<QIIQIQ',B,off(a)) if False else (None,)*6
 name=struct.unpack_from('<Q',B,off(a))[0]
 ch,narg=struct.unpack_from('<II',B,off(a)+8)
 param=struct.unpack_from('<Q',B,off(a)+16)[0]
 flags=struct.unpack_from('<Q',B,off(a)+24)[0]
 desc=struct.unpack_from('<Q',B,off(a)+32)[0]
 options.append(dict(index=idx,record_va=hex(a),name=cstr(name),short_char=chr(ch) if ch else None,argument_count=narg,parameter=cstr(param),flags=hex(flags),description=cstr(desc)))
elf=[];pos=0
while True:
 pos=B.find(b'\x7fELF',pos)
 if pos<0:break
 elf.append(hex(pos));pos+=4
pe=[];pos=0;mz=0
while True:
 o=B.find(b'MZ',pos)
 if o<0:break
 pos=o+2;mz+=1
 if o+0x40>len(B):continue
 p=o+struct.unpack_from('<I',B,o+0x3c)[0]
 if o<=p and p+0x70<len(B) and B[p:p+4]==b'PE\0\0':pe.append(hex(o))
meta=dict(input=str(P),size=len(B),sha256=hashlib.sha256(B).hexdigest(),options=options,elf_magic_offsets=elf,mz_count=mz,valid_pe_offsets=pe)
(out/'inventory.json').write_text(json.dumps(meta,indent=2)+'\n')
with (out/'disassembly.txt').open('w') as f,contextlib.redirect_stdout(f):
 print('Input',P,'SHA256',meta['sha256'])
 for name,a,n in [('main',0x8128db,0x47),('wrapper-constructor',0x8326d8,0x14e),('parser-constructor',0x554a2a,0x12c),('parser-thunk',0x5659d9,0x9),('parser',0x564be8,0xDF6),('exact-name-lookup',0x556cb0,0x7c),('parser-error-getter',0x5559ab,0x5),('dispatcher',0x8d5eac,0x2545),('names',0x81b910,0x54),('normal-fallback',0x82816a,0x90)]:
  print('\n',name,hex(a));dis(a,n)
print(meta['sha256']);print(options)
