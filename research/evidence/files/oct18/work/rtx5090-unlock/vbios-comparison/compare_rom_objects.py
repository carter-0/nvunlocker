#!/usr/bin/env python3
"""Offline, byte-exact GB20x VBIOS directory/BIT comparison; never writes ROMs."""
import argparse,hashlib,json,struct,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'arch-source-audit'/'vix-editor'/'src'))
from nvidia_vbios.rom.blackwell import BlackwellRom

def digest(b):return hashlib.sha256(b).hexdigest()
def image(path):
    b=Path(path).read_bytes();r=BlackwellRom(b,str(path));integrity=r.integrity()
    if not integrity['valid']:raise ValueError(f'{path}: known-format integrity failed')
    def obj(o):
        data=b[o['data']:o['data']+o['size']]
        return dict(id=o['id'],offset=o['data'],size=len(data),sha256=digest(data),data=data)
    return b,r,dict(path=str(path),size=len(b),sha256=digest(b),device=f"{r.legacy['device']:04x}",integrity=integrity), {o['id']:obj(o) for o in r.objects},{o['id']:obj(o) for o in r.legacy_objects}
def intervals(a,b):
    result=[];start=None
    for i in range(max(len(a),len(b))):
        different=i>=len(a) or i>=len(b) or a[i]!=b[i]
        if different and start is None:start=i
        if not different and start is not None:result.append([start,i]);start=None
    if start is not None:result.append([start,max(len(a),len(b))])
    return result
def diff_objects(a,b):
    result=[]
    for oid in sorted(a.keys()|b.keys()):
        aa=a.get(oid);bb=b.get(oid)
        row={'id':f'0x{oid:02x}','status':'only_left' if bb is None else 'only_right' if aa is None else 'same' if aa['data']==bb['data'] else 'different'}
        for side,ob in [('left',aa),('right',bb)]:
            if ob:row[side]={k:v for k,v in ob.items() if k!='data'}
        if aa and bb:
            changes=intervals(aa['data'],bb['data']);row['byte_differences']=sum(y-x for x,y in changes)
            if max(aa['size'],bb['size'])<=512:row['changed_ranges']=changes;row['left_hex']=aa['data'].hex();row['right_hex']=bb['data'].hex()
        result.append(row)
    return result
def bit(b,r):
    result={}
    for key,t in r.tokens.items():
        raw=b[t['data']:t['data']+t['size']];entry={**t,'hex':raw.hex()}
        if key in ('P','C','M','i'):
            ptrs=[]
            # Pointer positions beyond reviewed P/C are intentionally not guessed.
            if key in ('P','C'):
                for k in range(0,len(raw)-3,4):
                    ptr=struct.unpack_from('<I',raw,k)[0]
                    off=r.legacy['start']+ptr+(r.efi['size'] if ptr>=r.legacy['size'] else 0)
                    owners=[f"0x{o['id']:02x}" for o in r.objects if o['data']<=off<o['data']+o['size']]
                    if owners:ptrs.append({'token_relative_offset':k,'pointer_value':ptr,'rom_offset':off,'object_ids':owners})
            entry['aligned_pointer_candidates_not_schema']=ptrs
        result[key]=entry
    return result
p=argparse.ArgumentParser();p.add_argument('left');p.add_argument('right');p.add_argument('--output',required=True);args=p.parse_args()
a,ar,ai,ao,al=image(args.left);b,br,bi,bo,bl=image(args.right)
report={'note':'Raw object differences are observations, not decoded Tensor policy. File offsets and pointer encodings can differ independently of hardware policy. Vix verifies hashes/checksums, not cryptographic signatures.','left':ai,'right':bi,'objects':diff_objects(ao,bo),'legacy_objects':diff_objects(al,bl),'bit_left':bit(a,ar),'bit_right':bit(b,br)}
Path(args.output).write_text(json.dumps(report,indent=2)+'\n')
for name,rows in [('data',report['objects']),('legacy',report['legacy_objects'])]:
 print(name,'same',sum(o['status']=='same' for o in rows),'different',sum(o['status']=='different' for o in rows),'only',sum(o['status'].startswith('only') for o in rows))
print('wrote',args.output)
