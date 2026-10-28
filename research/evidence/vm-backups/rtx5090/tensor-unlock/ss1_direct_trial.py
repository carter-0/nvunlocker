#!/usr/bin/env python3
"""One SS1 test write/read; restore before releasing held RM client."""
import argparse
import json
import pathlib
import subprocess
from ss1_api import Session, STOCK, TEST

p=argparse.ArgumentParser();p.add_argument('directory',type=pathlib.Path);a=p.parse_args();out=a.directory
if not(out/'guard-ready.json').exists():raise SystemExit('independent restore guard not ready')
report={'address':'0x823820','stock':hex(STOCK),'test':hex(TEST),'write_count_test':0}
s=None
def probe(name):
    with(out/name).open('w')as f:subprocess.run(['/root/tensor-unlock/ss1_probe_canonical','2','255','1'],stdout=f,stderr=subprocess.STDOUT,check=True,timeout=15)
    records=[json.loads(line)for line in(out/name).read_text().splitlines()]
    sentinel=next(x for x in records if x['test']=='precision_sentinel')
    if sentinel['f32_max_abs_error']!=0 or sentinel['f32_observed']!=sentinel['f32_expected']:
        raise RuntimeError('exact FP32 accumulation sentinel failed')
    if len([x for x in records if x['test']=='direct_sample'])!=12:
        raise RuntimeError('incomplete native-format probe')
try:
    s=Session();report['identity']=s.identity
    probe('precision-before.jsonl')
    pre=s.read('exact-stock-preimage');report['preimage']=hex(pre)
    if pre!=STOCK:raise RuntimeError('exact stock preimage mismatch; no write')
    subprocess.run(['systemctl','is-active','--quiet','tensor-5090-ss1-restore.service'],check=True)
    try:
        report['write_count_test']=1
        s.operation(write=TEST,label='single-test-write')
        report['request_accepted']=True
    except RuntimeError as e:
        report['write_denied']=repr(e)
    observed=s.read('single-test-readback');report['observed']=hex(observed)
    if observed==TEST and report.get('request_accepted'):
        probe('precision-test.jsonl');report['result']='test-value-readback'
    elif observed==STOCK:report['result']='unchanged-or-denied'
    else:raise RuntimeError(f'unexpected SS1 readback {observed:#x}; refuse further experiment')
except Exception as e:
    report['exception']=repr(e)
finally:
    if s is not None:
        try:
            report['restored']=hex(s.restore());report['stock_verified']=True
            (out/'finish-requested').touch()
            probe('precision-restored.jsonl')
        except Exception as e:
            report['restoration_or_health_exception']=repr(e)
        finally:
            report['events']=s.events
            try:s.close()
            except Exception as e:report['close_exception']=repr(e)
    (out/'trial-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
if report.get('exception') or report.get('restoration_or_health_exception') or report.get('close_exception'):
    raise SystemExit(1)
