#!/usr/bin/env python3
"""One SS0 test write, with functional probes even when readback is unchanged."""
import argparse
import json
import pathlib
import subprocess
import time
import statistics
from ss0_api import Session, STOCK, TEST

p=argparse.ArgumentParser();p.add_argument('directory',type=pathlib.Path);a=p.parse_args();out=a.directory
if not(out/'guard-ready.json').exists():raise SystemExit('independent restore guard not ready')
report={'address':'0x82381c','stock':hex(STOCK),'test':hex(TEST),'write_count_test':0}
s=None
before=None

def probe(name):
    with(out/name).open('w')as f:
        subprocess.run(['/root/tensor-unlock/ss0_probe_canonical','2','255','1'],stdout=f,stderr=subprocess.STDOUT,check=True,timeout=15)
    records=[json.loads(line)for line in(out/name).read_text().splitlines()]
    sentinel=next(x for x in records if x['test']=='precision_sentinel')
    if sentinel['f32_max_abs_error']!=0 or sentinel['f32_observed']!=sentinel['f32_expected']:
        raise RuntimeError('exact FP32 accumulation sentinel failed')
    if len([x for x in records if x['test']=='direct_sample'])!=12:
        raise RuntimeError('incomplete native-format probe')
    return {mode:statistics.median(x['observed_sm_span_flops_per_cycle']for x in records
        if x['test']=='direct_sample'and x['mode']==mode)
        for mode in ('f16_f16','f16_f32','bf16_f32','tf32_f32')}

try:
    s=Session();report['identity']=s.identity
    before=probe('precision-before.jsonl');report['rates_before']=before
    pre=s.read('exact-stock-preimage');report['preimage']=hex(pre)
    if pre!=STOCK:raise RuntimeError('exact stock preimage mismatch; no write')
    subprocess.run(['systemctl','is-active','--quiet','tensor-5090-ss0-restore.service'],check=True)
    deadline=json.loads((out/'guard-ready.json').read_text())['deadline_monotonic']
    if time.monotonic()+30>=deadline:raise RuntimeError('insufficient independent-guard time remains; no write')
    # Set before issuing the control: the independent guard must undo even a
    # potentially write-only effect if this process dies during the request.
    (out/'write-intent').touch()
    report['write_count_test']=1
    try:
        s.operation(write=TEST,label='single-test-write');report['request_accepted']=True
    except RuntimeError as e:
        report['request_denied']=repr(e)
    observed=s.read('single-test-readback');report['observed']=hex(observed)
    if observed not in (STOCK,TEST):raise RuntimeError('unexpected SS0 readback')
    if report.get('request_accepted'):
        report['rates_after_request']=probe('precision-after-request.jsonl')
        report['result']='request-accepted-with-functional-measurement'
    else:report['result']='request-denied-no-after-request-probe'
except Exception as e:
    report['exception']=repr(e)
finally:
    # Keep the main RM client alive while the independent guard restores and
    # while the post-restore native probe executes.
    (out/'finish-requested').touch()
    try:
        deadline=time.monotonic()+20
        while not(out/'guard-result.json').exists() and time.monotonic()<deadline:time.sleep(.1)
        guardian=json.loads((out/'guard-result.json').read_text())
        report['guard_trigger']=guardian.get('trigger')
        if guardian.get('stock_verified')is not True or guardian.get('exception')or guardian.get('close_exception'):
            raise RuntimeError(f'guardian did not verify original stock: {guardian}')
        report['restored']=guardian['final_value'];report['stock_word_verified']=True
        if s is not None:
            if s.read('main-verify-restored')!=STOCK:raise RuntimeError('main disagrees with restored readback')
            restored=probe('precision-restored.jsonl');report['rates_restored']=restored
            if before is None or any(not .85<=restored[m]/before[m]<=1.15 for m in before):
                raise RuntimeError('restored native throughput differs materially from baseline')
            report['stock_performance_verified']=True;report['stock_verified']=True
        if guardian.get('trigger')=='deadline':report['inconclusive_timing']='guardian deadline fired before normal completion'
    except Exception as e:report['restoration_or_health_exception']=repr(e)
    if s is not None:
        report['events']=s.events
        try:s.close()
        except Exception as e:report['close_exception']=repr(e)
    (out/'trial-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
if report.get('exception')or report.get('restoration_or_health_exception')or report.get('close_exception')or report.get('inconclusive_timing'):raise SystemExit(1)
