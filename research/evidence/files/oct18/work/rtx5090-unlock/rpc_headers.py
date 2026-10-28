"""Best-effort local constant propagation around known PMU RPC call sites."""
import json, re, sys
sys.path.insert(0, 'work/gb202-filter-registrations')
import analyze as a

def add(x,y):
    if isinstance(x,int) and isinstance(y,int): return x+y
    if isinstance(x,tuple) and isinstance(y,int): return (x[0],x[1]+y)
    if isinstance(y,tuple) and isinstance(x,int): return (y[0],y[1]+x)

def run(at):
    choices=[]
    for delta in (0,2):
        start=at-0x300+delta
        ins=list(a.C.disasm(a.blob(start,at-start),start))
        if ins and ins[-1].address+ins[-1].size==at: choices.append(ins)
    if not choices: return {'at':hex(at),'error':'alignment'}
    ins=max(choices,key=len)
    r={'zero':0,'s0':('frame',0),'sp':('stack',0)}; mem={}
    def val(x):
        try:return int(x,0)
        except:return r.get(x)
    def addr(x):
        m=re.fullmatch(r'(-?(?:0x[0-9a-f]+|\d+))\((\w+)\)',x)
        return add(r.get(m[2]),int(m[1],0)) if m else None
    for i in ins:
        op=i.mnemonic; p=i.op_str.split(', ')
        v=None
        if op in ('jalr','c.jalr','jal') and not (op=='jalr' and p[0]=='zero'):
            for k in ['ra']+[f'a{x}' for x in range(8)]+[f't{x}' for x in range(7)]:r.pop(k,None)
            continue
        if op in ('sw','sh','sb','sd','c.sw','c.sd','c.swsp','c.sdsp'):
            ad=addr(p[1]); v=val(p[0]); n={'sw':4,'sh':2,'sb':1,'sd':8,'c.sw':4,'c.sd':8,'c.swsp':4,'c.sdsp':8}[op]
            if isinstance(ad,tuple):
                for j in range(n):mem[add(ad,j)]=(v>>(j*8))&255 if isinstance(v,int) else None
            continue
        if op in ('c.li','li'):v=val(p[1])
        elif op in ('c.lui','lui'):v=val(p[1])<<12
        elif op=='auipc':v=i.address+(val(p[1])<<12)
        elif op in ('c.mv','mv'):v=val(p[1])
        elif op in ('addi','addiw'):v=add(val(p[1]),val(p[2]))
        elif op in ('c.addi','c.addiw','c.addi16sp'):v=add(val(p[0]),val(p[1]))
        elif op=='c.addi4spn':v=add(val(p[1]),val(p[2]))
        elif op in ('add','addw'):v=add(val(p[1]),val(p[2]))
        elif op=='c.add':v=add(val(p[0]),val(p[1]))
        elif op in ('slli','c.slli'):
            x,y=(val(p[0]),val(p[1])) if op.startswith('c.') else (val(p[1]),val(p[2]))
            if isinstance(x,int):v=x<<y
        elif op in ('ori','andi'):
            x,y=val(p[1]),val(p[2])
            if isinstance(x,int):v=x|y if op=='ori' else x&y
        elif op in ('or','c.or'):
            x,y=(val(p[0]),val(p[1])) if op=='c.or' else (val(p[1]),val(p[2]))
            if isinstance(x,int) and isinstance(y,int):v=x|y
        elif op.startswith('b') or op in ('c.j','c.beqz','c.bnez','c.ebreak','c.nop','c.jr'):continue
        elif op.startswith('f'):continue
        if p[0] in ('zero','s0','sp') and v is None:continue
        r[p[0]]=v
    base=r.get('a2'); h=[mem.get(add(base,j)) for j in range(4)]
    return {'at':hex(at),'header':h,'length':r.get('a3'),'packet':base}

rows=[run(int(x['at'],0)) for x in json.load(open('work/rtx5090-unlock/pmu-rpc-callers.json'))]
open('work/rtx5090-unlock/pmu-rpc-headers.json','w').write(json.dumps(rows,indent=2))
for x in rows:print(x['at'],x.get('header'),x.get('length'))
