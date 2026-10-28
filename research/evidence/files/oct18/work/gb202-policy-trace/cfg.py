import sys
sys.path.insert(0,'work/firmware-config-audit')
from disasm import C,BIN,off
start=int(sys.argv[1],0);end=int(sys.argv[2],0);target=int(sys.argv[3],0)
ins={i.address:i for i in C.disasm(BIN[off(start):off(end)],start)}
edges={}
for a,i in ins.items():
 p=i.op_str.split(',');m=i.mnemonic;n=a+i.size
 if m in ['c.j','j']:s=[a+int(p[-1],0)]
 elif m.startswith('b') or m in ['c.beqz','c.bnez']:s=[n,a+int(p[-1],0)]
 elif m=='c.jr':s=[]
 else:s=[n]
 edges[a]=[v for v in s if v in ins]
reach=set(); stack=[start]
while stack:
 a=stack.pop()
 if a in reach:continue
 reach.add(a);stack+=edges[a]
pred={a:[] for a in reach}
for a in reach:
 for b in edges[a]:pred[b].append(a)
dom={a:({a} if a==start else set(reach)) for a in reach}
change=True
while change:
 change=False
 for a in sorted(reach):
  if a==start:continue
  new={a}|set.intersection(*(dom[b] for b in pred[a]))
  if new!=dom[a]:dom[a]=new;change=True
print('reachable',len(reach),'total',len(ins),'target',hex(target))
for a in sorted(dom[target]):
 i=ins[a]
 if len(edges[a])>1 or i.mnemonic in ['jalr','c.jalr'] or a==start:
  print(hex(a),i.mnemonic,i.op_str, 'edges',','.join(hex(v) for v in edges[a]))
