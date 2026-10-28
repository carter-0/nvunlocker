#!/usr/bin/env python3
"""Independent timed SS1 restore; holds its own normal RM client throughout."""
import argparse
import json
import pathlib
import time
from ss1_api import Session, STOCK

p=argparse.ArgumentParser();p.add_argument('directory',type=pathlib.Path);p.add_argument('--now',action='store_true');a=p.parse_args()
out=a.directory;out.mkdir(exist_ok=True)
report={'role':'immediate-recovery' if a.now else 'independent-timed-restore','deadline_seconds':60}
s=None
try:
    s=Session();report['identity']=s.identity
    if not a.now:
        if s.read('guard-initial-preimage')!=STOCK:raise RuntimeError('guard refuses non-stock initial value')
        (out/'guard-ready.json').write_text(json.dumps({'stock':hex(STOCK),'identity':s.identity})+'\n')
        deadline=time.monotonic()+60
        while time.monotonic()<deadline and not(out/'finish-requested').exists():time.sleep(.1)
        report['trigger']='main-finished' if(out/'finish-requested').exists() else 'deadline'
    report['final_value']=hex(s.restore());report['stock_verified']=True
except Exception as e:
    report['exception']=repr(e)
    raise
finally:
    try:
        if s is not None:
            report['events']=s.events
            try:s.close()
            except Exception as e:
                report['close_exception']=repr(e)
                raise
    finally:
        (out/('immediate-restore.json' if a.now else 'guard-result.json')).write_text(json.dumps(report,indent=2)+'\n')
