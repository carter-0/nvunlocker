"""Offline gates for this fixed native cubin experiment, no GPU access."""
import hashlib,json,re,struct
from pathlib import Path
HERE=Path(__file__).resolve().parent

def sections(data):
    h=struct.unpack_from('<16sHHIQQQIHHHHHH',data)
    assert h[0][:6]==b'\x7fELF\x02\x01' and h[2]==190 and ((h[7]>>8)&255)==120,h[:3]
    at,size,count,strings=h[6],h[11],h[12],h[13]
    rows=[struct.unpack_from('<IIQQQQIIQQ',data,at+i*size) for i in range(count)]
    names=data[rows[strings][4]:rows[strings][4]+rows[strings][5]]
    return {names[r[0]:].split(b'\0')[0].decode():{'type':r[1],'size':r[5],'info':r[7],'entsize':r[9],'data':data[r[4]:r[4]+r[5]] if r[1]!=8 else b''} for r in rows}

def main():
    result={'passed':False,'hashes':{},'cubins':{}}
    for file in ['native_probe.cu','build.sh']:
        result['hashes'][file]=hashlib.sha256((HERE/file).read_bytes()).hexdigest()
    for path in sorted((HERE/'build').glob('*.cubin')):
        stem=path.stem;entry='sentinel' if stem.startswith('sentinel-') else 'bench'
        data=path.read_bytes();sec=sections(data);text=[x for x in sec if x.startswith('.text.')]
        assert text==['.text.'+entry],text
        assert sec.get('.rela.text.'+entry,{'size':0})['size']==0,'Native text has relocations'
        assert not [x for x in sec if x.startswith(('.nv.global','.nv.constant')) and x!='.nv.constant0.'+entry]
        attrs=[];info=sec['.nv.info.'+entry]['data'];pos=0
        while pos<len(info):
            fmt,key,size=struct.unpack_from('<BBH',info,pos);pos+=4
            payload=info[pos:pos+size] if fmt==4 else b''
            if fmt==4:pos+=size
            attrs.append((fmt,key,size,payload))
        params=[]
        for fmt,key,size,p in attrs:
            if key==0x17:
                _,packed,flags=struct.unpack('<III',p)
                params.append({'ordinal':packed&65535,'offset':packed>>16,'size':flags>>18})
        params.sort(key=lambda x:x['ordinal'])
        expected=[{'ordinal':0,'offset':0,'size':8}]+([] if entry=='sentinel' else [{'ordinal':1,'offset':8,'size':4},{'ordinal':2,'offset':12,'size':4}])
        assert params==expected,params
        bank=[struct.unpack('<IHH',p) for fmt,k,n,p in attrs if k==0x0a]
        assert len(bank)==1 and bank[0][1:]==(0x380,8 if entry=='sentinel' else 16),bank
        sass=path.with_suffix('.sass').read_text();res=path.with_suffix('.resources').read_text()
        assert 'code for sm_120' in sass
        assert re.search(r'GLOBAL:0\s+Function '+entry+':',res)
        assert 'STACK:0' in res and 'LOCAL:0' in res
        assert not re.search(r'\b(?:JCAL|CALL)\b',sass),'External calls not supported'
        counts={m:len(re.findall(r'\b'+re.escape(m)+r'\b',sass)) for m in ['HMMA.16816.F16','HMMA.16816.F32','HMMA.16816.F32.BF16','HMMA.1688.F32.TF32','FFMA','UFFMA']}
        if stem=='ffma':assert counts['FFMA']>=16 and counts['UFFMA']==0,counts
        elif stem in ('h16','sentinel-h16'):assert counts['HMMA.16816.F16']>0,counts
        elif stem in ('h32','sentinel-h32'):assert counts['HMMA.16816.F32']>0,counts
        elif stem in ('b32','sentinel-b32'):assert counts['HMMA.16816.F32.BF16']>0,counts
        elif stem=='t32':assert counts['HMMA.1688.F32.TF32']>0,counts
        result['hashes'][str(path.relative_to(HERE))]=hashlib.sha256(data).hexdigest()
        result['cubins'][stem]={'entry':entry,'parameter_bank':bank,'params':params,'counts':counts,'resources':res.strip(),
            'section_shared_bytes':sec.get('.nv.shared.'+entry,{'size':0})['size'],
            'tinygrad_qmd_shared_bytes':((0x400+sec.get('.nv.shared.'+entry,{'size':0})['size']+127)//128)*128}
    assert len(result['cubins'])==8
    result['passed']=True;(HERE/'build'/'audit.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'passed':True,'cubins':len(result['cubins']),'ffma':result['cubins']['ffma']}))
if __name__=='__main__':main()
