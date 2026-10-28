from disasm import *
from collections import defaultdict
MASK=(1<<64)-1
class Trace:
 def __init__(self,start,chip=0,chip2=0):
  self.pc=start; self.reg=defaultdict(int,{'a0':0x100000000,'a1':0x200000000,'sp':0x300000000,'ra':0x400000000});self.mem={0x200000010:chip,0x200000012:chip2};self.path=[];self.stores=[]
 def run(self,target=0x100000918,n=10000):
  for _ in range(n):
   pc=self.pc;o=off(pc);i=next(C.disasm(BIN[o:o+4],pc));m=i.mnemonic;p=[s.strip() for s in i.op_str.split(',')];r=self.reg;z=lambda s:int(s,0);v=lambda s:r[s];nxt=pc+i.size
   self.path.append((pc,m,i.op_str))
   def put(k,val):
    if k!='zero': r[k]=val&MASK
   def imm2(): return z(p[1])
   def mem(s):
    d,b=s.split('(');return (v(b[:-1])+z(d))&MASK
   def signed(val,bits=64):
    val&=(1<<bits)-1
    return val-(1<<bits) if val>>(bits-1) else val
   if m=='c.li':put(p[0],imm2())
   elif m in ['lui','c.lui']:put(p[0],signed(imm2()<<12,32))
   elif m=='auipc':put(p[0],pc+signed(imm2()<<12,32))
   elif m=='c.mv':put(p[0],v(p[1]))
   elif m in ['addi','c.addi','c.addi16sp','c.addi4spn','addiw','c.addiw']:
    a=v(p[1]) if len(p)==3 else v(p[0]);b=z(p[-1]);res=a+b;put(p[0],signed(res,32) if 'iw' in m else res)
   elif m in ['add','c.add','addw','c.addw','sub','c.sub','subw','c.subw','and','c.and','or','c.or','xor','c.xor','srl','sll','sra']:
    a=v(p[1]) if len(p)==3 else v(p[0]);b=v(p[-1]);key=m.removeprefix('c.').rstrip('w')
    res={'add':lambda:a+b,'sub':lambda:a-b,'and':lambda:a&b,'or':lambda:a|b,'xor':lambda:a^b,'srl':lambda:a>>(b&63),'sll':lambda:a<<(b&63),'sra':lambda:signed(a)>>(b&63)}[key]();put(p[0],signed(res,32) if m.endswith('w') else res)
   elif m in ['andi','c.andi','ori','xori','slli','c.slli','srli','c.srli','srai','slliw','srliw','sraiw']:
    a=v(p[1]) if len(p)==3 else v(p[0]);b=z(p[-1]);key=m.removeprefix('c.').rstrip('w');res={'andi':lambda:a&b,'ori':lambda:a|b,'xori':lambda:a^b,'slli':lambda:a<<b,'srli':lambda:a>>b,'srai':lambda:signed(a) >> b}[key]();put(p[0],signed(res,32) if m.endswith('w') else res)
   elif m in ['sext.w','c.sext.w']:put(p[0],signed(v(p[-1]),32))
   elif m in ['seqz','snez']:put(p[0],int((v(p[1])==0) if m=='seqz' else (v(p[1])!=0)))
   elif m in ['lhu','lw','lwu','ld','lbu','c.ld','c.lw']:
    addr=mem(p[1]);x=self.mem.get(addr,0)
    if x==0 and 0x1000000<=addr<0x1e64000:
     size={'lhu':2,'lw':4,'lwu':4,'ld':8,'lbu':1,'c.ld':8,'c.lw':4}[m];x=int.from_bytes(BIN[off(addr):off(addr)+size],'little')
    put(p[0],signed(x,32) if m.endswith('lw') else x)
   elif m in ['sd','sw','sh','sb','c.sd','c.sw']:
    addr=mem(p[1]);val=v(p[0]);self.mem[addr]=val;self.stores.append((pc,addr,val))
    if target is not None and addr==target:return ('store',pc,val)
   elif m in ['c.sdsp','c.swsp']:
    addr=mem(p[1]);self.mem[addr]=v(p[0])
   elif m in ['c.ldsp','c.lwsp']:put(p[0],self.mem.get(mem(p[1]),0))
   elif m in ['beq','bne','bltu','bgeu','blt','bge','beqz','bnez','c.beqz','c.bnez']:
    if len(p)==3:
     a,b=v(p[0]),v(p[1]);key=m
    else:a,b=v(p[0]),0;key='beq' if m.endswith('beqz') or m=='beqz' else 'bne'
    cond={'beq':lambda:a==b,'bne':lambda:a!=b,'bltu':lambda:a<b,'bgeu':lambda:a>=b,'blt':lambda:signed(a)<signed(b),'bge':lambda:signed(a)>=signed(b)}[key]()
    if cond:nxt=pc+z(p[-1])
   elif m in ['j','c.j']:nxt=pc+z(p[0])
   elif m in ['c.jr']:return ('return',pc,r.get(p[0],0))
   elif m in ['c.nop','nop']:pass
   else:raise RuntimeError((hex(pc),m,i.op_str))
   self.pc=nxt
  return ('limit',self.pc)
if __name__=='__main__':
 results=defaultdict(list)
 for chip in range(256):
  try:
   t=Trace(0x1afdf80,chip);result=t.run()
  except Exception as e:result=('error',str(e))
  results[result].append(chip)
 for k,v in results.items():print(k,[hex(i) for i in v])
