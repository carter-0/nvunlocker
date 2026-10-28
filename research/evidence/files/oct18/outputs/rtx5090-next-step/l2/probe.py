"""Baseline/candidate/restored cache experiment using the packaged CPU control."""
import argparse,json,os,subprocess
from pathlib import Path
from retention import Retention

ap=argparse.ArgumentParser();ap.add_argument('--ways',type=int,choices=(12,14,15),default=14)
ap.add_argument('--extended',action='store_true');args=ap.parse_args()
env=os.environ.copy()
if args.extended:env['PERSIST_EXTENDED']='1'
child=subprocess.Popen([str(Path(__file__).with_name('probe'))],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,bufsize=1,env=env)
def wait_until(end):
    while True:
        line=child.stdout.readline()
        if not line:raise RuntimeError(('benchmark exited',child.poll()))
        if line.strip()==end:return
        print(line,end='',flush=True)
def run(stage):child.stdin.write(stage+'\n');child.stdin.flush();wait_until('DONE')
try:
    wait_until('READY');run('baseline-60MiB')
    with Retention(args.ways) as quota:
        print(json.dumps({'applied_ways':args.ways,'register':hex(quota.read(0x17e2ac))}),flush=True)
        run(f'candidate-{args.ways}-ways');assert quota.active()
    assert quota.restored
    print(json.dumps({'restored':quota.restored}),flush=True)
    run('restored-60MiB')
finally:
    if child.poll() is None:
        try:child.stdin.write('quit\n');child.stdin.flush()
        except BrokenPipeError:pass
    assert child.wait(timeout=20)==0
