#!/usr/bin/env python3
import hashlib,json,os,pathlib,subprocess
root=pathlib.Path('/root/tensor-unlock/crossgen-validation/fp8-gemm')
stage=pathlib.Path('/root/tensor-unlock/fp8-gemm-evidence-export')
if stage.exists():raise SystemExit('refuse existing staging')
for name in ['stock-4096','stock-8192']:
 e=root/'evidence'/name
 result=subprocess.run(['sha256sum','-c','EVIDENCE_SHA256SUMS'],cwd=e,text=True,capture_output=True)
 if result.returncode:raise SystemExit(result.stdout+result.stderr)
 print('verified',name,flush=True)
seen={};count=0
for source in sorted(root.rglob('*')):
 if not source.is_file():continue
 rel=source.relative_to(root);dest=stage/rel;dest.parent.mkdir(parents=True,exist_ok=True)
 if source.suffix=='.bin':
  h=hashlib.sha256()
  with source.open('rb') as f:
   for chunk in iter(lambda:f.read(1024*1024),b''):h.update(chunk)
  key=(source.stat().st_size,h.hexdigest())
  donor=seen.get(key,source);os.link(donor,dest);seen[key]=dest;count+=1
 else:os.link(source,dest)
report={'output_files_preserved':count,'unique_output_contents':len(seen),'unique_bytes':sum(k[0] for k in seen),'note':'Only export staging paths are hardlinked/deduplicated; original evidence bytes/paths unchanged.'}
(stage/'EXPORT_NOTE.json').write_text(json.dumps(report,indent=2)+'\n')
subprocess.run(['tar','-czf','/root/tensor-unlock/fp8-gemm-evidence-export.tar.gz','-C',str(stage.parent),stage.name],check=True)
print(json.dumps(report),flush=True)
