#!/usr/bin/env python3
"""Read-only audit of the final saved reapplication and CUDA-event GEMM data."""
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import json
import re
import statistics
import tarfile

OUT=Path(__file__).resolve().parent
WORKSPACE=OUT.parents[2]
BUNDLE=WORKSPACE/'work/ada-volatile/reapplied-validation'
ARCHIVE=BUNDLE.with_suffix('.tar.gz')
VROOT=BUNDLE/'rtx4090-unlock/volatile-selectors'
STAGE=VROOT/'evidence/both-reapplied'
FULL=STAGE/'full-candidate'
BUILD=BUNDLE/'crossgen-validation/build/sm_89'
STOCK=BUNDLE/'crossgen-validation/evidence/stock-current'
BASELINE=BUNDLE/'crossgen-validation/evidence/rtx4090-baseline-current.tsv'
EXPECTED='1a7b9ffac65d1cfd1c35883308102bcd0df0f59cb788308f6b8c462105f7d28a'

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def rows(p): return [json.loads(x) for x in p.read_text().splitlines() if x.strip()]
def utc(t): return datetime.fromtimestamp(t,timezone.utc).isoformat()
def stats(v):
    v=list(v)
    return {'n':len(v),'min':min(v),'median':statistics.median(v),'max':max(v)}
def manifest(p,relative):
    result=[]
    for line in p.read_text().splitlines():
        m=re.fullmatch(r'([a-f0-9]{64})\s+\*?(.+)',line);assert m,(p,line)
        digest,name=m.groups()
        target=BUNDLE/name.removeprefix('/root/') if name.startswith('/root/') else relative/name
        if name.startswith('/') and not name.startswith('/root/'):
            result.append({'recorded_path':name,'sha256':digest,'status':'external file bytes unavailable'})
            continue
        assert target.is_file(),target
        assert sha(target)==digest,target
        result.append({'recorded_path':name,'sha256':digest,'status':'verified','local_path':str(target)})
    return {'manifest':str(p),'entries':result}

a={'scope':'Final reapplication and true CUDA-event cuBLAS GEMM evidence; offline audit only',
   'archive':{'sha256':sha(ARCHIVE),'expected_sha256':EXPECTED},'manifests':[]}
assert a['archive']['sha256']==EXPECTED
archived=[]
with tarfile.open(ARCHIVE,'r:gz') as t:
    for entry in t.getmembers():
        if not entry.isfile():continue
        relative=Path(entry.name);assert not relative.is_absolute() and '..' not in relative.parts
        expected=hashlib.sha256(t.extractfile(entry).read()).hexdigest()
        assert sha(BUNDLE/relative)==expected,entry.name
        archived.append(entry.name)
a['archive']['verified_regular_files']=len(archived)
a['archive']['additional_local_files']=sorted(str(p.relative_to(BUNDLE)) for p in BUNDLE.rglob('*') if p.is_file() and str(p.relative_to(BUNDLE)) not in archived)
for p,relative in [(BUILD/'SOURCE_SHA256SUMS',BUILD),(BUILD/'BINARY_SHA256SUMS',BUILD),
                   (VROOT/'format_sentinels.sha256',VROOT),(STAGE/'gemm-probe.sha256',STAGE),
                   (STAGE/'probe-sha256.txt',STAGE),(STAGE/'stock-baseline.sha256',STAGE),
                   (STAGE/'modules-before.sha256',STAGE),(STAGE/'modules-after.sha256',STAGE),
                   (FULL/'EVIDENCE_SHA256SUMS',FULL),(FULL/'BINARY_SHA256SUMS',BUILD)]:
    a['manifests'].append(manifest(p,relative))
assert (STAGE/'modules-before.sha256').read_bytes()==(STAGE/'modules-after.sha256').read_bytes()
assert (FULL/'runtime-fingerprint').read_bytes()==(STOCK/'runtime-fingerprint').read_bytes()
assert (FULL/'invariant-fingerprint').read_bytes()==(STOCK/'invariant-fingerprint').read_bytes()
assert (FULL/'precision_cycles_probe.sass').read_bytes()==(BUILD/'precision_cycles_probe.sass').read_bytes()
assert (FULL/'precision_cycles_probe.resources.txt').read_bytes()==(BUILD/'precision_cycles_probe.resources.txt').read_bytes()
assert (FULL/'baseline-used.tsv').read_bytes()==BASELINE.read_bytes()

baseline=dict(x.split('\t',1) for x in BASELINE.read_text().splitlines())
correctness=rows(FULL/'correctness.jsonl')
identity,=[r for r in correctness if r['test']=='identity']
stress,=[r for r in correctness if r['test']=='sustained_fp16_input_fp32_accumulation']
result,=[r for r in correctness if r['test']=='suite_result']
assert result['status']=='pass' and result['baseline_mode']=='compared'
reconstructed={'schema':identity['suite'],'gpu.uuid':identity['uuid'],'gpu.name':identity['gpu'],
 'gpu.pci_bus_id':identity['pci_bus_id'],'gpu.compute_capability':identity['cc'],'gpu.sm_count':str(identity['sms']),
 'software.cuda_driver_api':str(identity['driver_api']),'software.cuda_runtime':str(identity['runtime']),
 'software.cublas':str(identity['cublas']),'software.cublas_workspace_config':identity['cublas_workspace_config'],
 'hash.format':'fnv1a64:hex_digest:byte_count','hash.byte_order':'native-little-endian-ieee754-float32',
 'sustained.matrix_n':str(stress['matrix_n']),'sustained.batch_gemms':'100',
 'sustained.seconds_requested':str(stress['seconds_requested']),'sustained.expected_output':stress['expected_output_hash']}
references=[r for r in correctness if r['test']=='full_output_reference']
assert len(references)==40
for phase in ('before','after'):
    subset=[r for r in references if r['pass']==phase]
    assert sorted(r['case'] for r in subset)==list(range(20))
    for r in subset:
        assert r['max_abs_error']==0 and r['elements_checked']==r['m']*r['n']
        reconstructed[f"varied.{phase}.case.{r['case']:02}"]=f"{r['m']}x{r['n']}x{r['k']}:trans={r['transpose_mask']}:{r['hash']}"
    reconstructed[f'varied.{phase}.case_count']='20'
    reconstructed[f'varied.{phase}.elements_checked']=str(sum(r['elements_checked'] for r in subset))
assert reconstructed==baseline
assert stress['errors']==0 and stress['seconds_requested']==120 and 120<=stress['seconds_observed']<121
assert stress['full_outputs_checked']*100==stress['gemms_executed']
assert stress['full_output_check_fraction']==0.01 and stress['unchecked_intermediate_outputs_per_batch']==99
a['full_validation']={'identity':identity,'manifest_entries_matched':len(baseline),'reference_cases':40,
 'reference_checked_elements':sum(r['elements_checked'] for r in references),'stress':stress,
 'runtime_and_invariant_fingerprints_equal_stock':True,'precision_sass_and_resources_equal_build':True,
 'stress_scope':'Whole stress-loop timing includes copy and CPU comparison; numerically checks final 1% of GEMM outputs'}
formats={phase:[r for r in rows(STAGE/f'formats-{phase}.jsonl') if r['test']=='format_sentinel'] for phase in ('before','candidate')}
assert formats['before']==formats['candidate'] and len(formats['candidate'])==8
assert all(r['errors']==0 and r['expected']==r['observed'] and r['elements']==512 for r in formats['candidate'])
a['supplemental_formats']=formats

native={}
for label,p in [('stock_before',STAGE/'precision-before.jsonl'),('candidate_short',STAGE/'precision-candidate.jsonl'),
                ('candidate_full',FULL/'precision-cycles.jsonl')]:
    data=rows(p)
    sentinel,=[r for r in data if r['test']=='precision_sentinel']
    assert sentinel['f32_max_abs_error']==0 and sentinel['min_f16_separation']==1.00390625
    direct=[r for r in data if r['test']=='direct_sample'][2:]
    assert all(r['used_sms']==128 and r['checked_elements']==2097152 for r in direct)
    native[label]={m:stats(r['observed_sm_span_flops_per_cycle'] for r in direct if r['mode']==m)
                   for m in ('f16_f16','f16_f32','bf16_f32','tf32_f32')}
a['native_precision_probe']=native
a['native_candidate_full_over_stock']={m:native['candidate_full'][m]['median']/native['stock_before'][m]['median'] for m in native['stock_before']}

gemm={phase:[] for phase in ('before','candidate')}
for phase in gemm:
    for repetition in range(1,4):
        p=STAGE/f'gemm-{phase}-{repetition}.jsonl'
        data=rows(p)
        assert data[0]=={'gpu':'NVIDIA GeForce RTX 4090','sm':128,'cc':'8.9','driver':12090,'runtime':12080}
        assert {'cublas':120805} in data
        keep=[r for r in data if r.get('test')=='cublas_gemm']
        assert sorted((r['n'],r['accum']) for r in keep)==[(n,t) for n in (2048,4096,8192) for t in ('fp16','fp32')]
        for r in keep:
            operations=2*r['n']**3
            recalculated=operations/(r['median_ms']*1e9)
            assert abs(recalculated-r['tflops'])<0.00015,(r,recalculated)
            if r['accum']=='fp32': assert r['max_abs_error_128_samples']==0
            gemm[phase].append({**r,'repetition':repetition,'flop_count':operations,'recalculated_tflops':recalculated})
a['gemm_rows']=gemm
a['gemm_summary']={}
for n in (2048,4096,8192):
    combined=[r for rs in gemm.values() for r in rs if r['n']==n and r['accum']=='fp32']
    assert len({r['hash'] for r in combined})==1
    item={'n':n,'flop_count':2*n**3,'output_elements':n*n,'output_bytes_f32':n*n*4,
          'sampled_reference_elements_per_output':128,'sampled_reference_percent':128/(n*n)*100,
          'full_output_hash':combined[0]['hash'],'all_six_f32_hashes_match':True}
    for phase in gemm:
        selected=[r for r in gemm[phase] if r['n']==n and r['accum']=='fp32']
        item[phase]={'event_ms':stats(r['median_ms'] for r in selected),'tflops':stats(r['recalculated_tflops'] for r in selected)}
    item['candidate_over_stock']=item['before']['event_ms']['median']/item['candidate']['event_ms']['median']
    item['uplift_percent']=(item['candidate_over_stock']-1)*100
    a['gemm_summary'][str(n)]=item
a['gemm_method']={'warmup_gemms_per_case':5,'timed_gemms_per_case':15,'independent_runs_per_phase':3,
 'case_median':'8th of 15 sorted individual CUDA-event timings','summary_median':'Median of three run medians',
 'matrix_type':'Dense column-major square non-transposed FP16 A/B; alpha=1, beta=0',
 'f32_compute':'CUBLAS_COMPUTE_32F; CUDA_R_32F output; reduced-precision reduction disallowed',
 'validation':'All bytes of the final output of each case are hashed; 128 deterministic entries compared to a CPU double-precision reference',
 'hash_caveat':'GEMM probe uses a 64-bit FNV-style byte hash with its own seed; this is not a cryptographic digest or the other suite hash schema',
 'timing_caveat':'No raw 15 timing samples or output arrays are saved; all-before then all-candidate, no ABBA clock matching',
 'ignored_fields':'Every legacy direct_mma row excluded from throughput conclusions; only native precision probe adjudicates MMA rate'}

invocation=(VROOT/'active-invocation').read_text().strip()
assert invocation=='a0754c8ab1504ded9209a56e7e93361b'
assert (VROOT/f'committed/{invocation}.ok').read_text().strip()=='/root/rtx4090-unlock/volatile-selectors/evidence/both-reapplied'
states={name:json.loads(p.read_text()) for name,p in {
 'candidate':STAGE/'candidate.json','committed':STAGE/'committed.json',
 'post':VROOT/f'committed/{invocation}.post.json','final':VROOT/f'committed/{invocation}.final.json',
 'final_live':STAGE/'final-live.json'}.items()}
for name,state in states.items():
    assert state['identity']==states['candidate']['identity']
    assert state['registers']==states['candidate']['registers']
    assert state['registers']['SS0']['value']=='0x88888888' and state['registers']['SS1']['value']=='0x00000008'
status=(STAGE/'final-live-nvidia-smi.txt').read_text()
for token in ('575.51.03','95.02.3C.00.4E','GPU-147ee936-c7a6-9291-e31b-a100c9b275e5'):
    assert token in status
assert re.search(r'Persistence Mode\s+: Enabled',status)
assert re.search(r'GPU Recovery Action\s+: None',status)
journal=rows(STAGE/'systemd-journal.jsonl')
important=[]
for r in journal:
    if any(word in r['MESSAGE'] for word in ("Validation phase 'compare-reapplied'",'COMMIT_PASS:','Deactivated successfully')):
        ident=r.get('_SYSTEMD_INVOCATION_ID',r.get('INVOCATION_ID'))
        assert ident==invocation,(r,ident)
        important.append({'utc':utc(int(r['__REALTIME_TIMESTAMP'])/1e6),'message':r['MESSAGE'],'invocation':ident})
assert len(important)==3
kernel=rows(STAGE/'kernel-journal.jsonl')
assert not any(re.search(r'\bXid\b',r['MESSAGE']) for r in kernel)
a['final_state']={'invocation':invocation,'all_candidate_commit_final_snapshots_match':True,
 'final_live_utc':utc(states['final_live']['time_unix']),'registers':states['final_live']['registers'],
 'driver':'575.51.03','vbios':'95.02.3C.00.4E','persistence':'Enabled','gpu_recovery_action':'None',
 'journal_completion':important,'kernel_message_count':len(kernel),'kernel_xid_count':0,
 'kernel_window_utc':[utc(int(kernel[0]['__REALTIME_TIMESTAMP'])/1e6),utc(int(kernel[-1]['__REALTIME_TIMESTAMP'])/1e6)]}
a['source_pins']={'native_source_files_supplied':True,
 'native_source_sha256':{p.name:sha(p) for p in (BUNDLE/'crossgen-validation/precision_cycles_probe.cu',BUNDLE/'crossgen-validation/correctness_sustained.cu')},
 'gemm_source_sha256':{p.name:sha(p) for p in (BUNDLE/'rtx4090-unlock/tensor_probe.cu',BUNDLE/'rtx4090-unlock/tensor_probe_sm89.cu')},
 'gemm_binary_sha256':sha(BUNDLE/'rtx4090-unlock/tensor_probe_sm89'),
 'limit':'Sources and binaries are included and hash-pinned; no local rebuild or disassembly of cuBLAS library kernels was performed'}
a['input_hashes']={str(p):sha(p) for p in BUNDLE.rglob('*') if p.is_file()}
(OUT/'reapplied_validation_audit.json').write_text(json.dumps(a,indent=2)+'\n')
print(json.dumps({'archive_files':a['archive']['verified_regular_files'],'gemm_summary':a['gemm_summary'],
 'native':a['native_candidate_full_over_stock'],'full_stress':stress,'completion':important},indent=2))
