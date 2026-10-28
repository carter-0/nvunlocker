#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
recover() {
    set +e
    bash run_preinit_probe.sh >/tmp/h100-fbf-engine-reset-recovery.log 2>&1
    rc=$?
    echo "FLR recovery exit=$rc"
    cat /tmp/h100-fbf-engine-reset-recovery.log
}
trap recover EXIT

python3 trace_lmr_boot.py 6 > fbf-engine-reset-trace.jsonl &
trace_pid=$!
sleep .1
python3 - <<'PY'
import json,mmap,os,struct,time
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
r=lambda a:struct.unpack_from('<I',m,a)[0]
w=lambda a,v:struct.pack_into('<I',m,a,v)
watch=(0x9a43c0,0x9a43c4,0x9a4100,0x9a0148,0x100ce0,0x200bc,0x10a800,0x10a7b0)
try:
    before={hex(a):hex(r(a)) for a in watch}
    assert before['0x9a43c0']=='0x200' and before['0x9a43c4']=='0xffffffff',before
    assert before['0x9a0148']=='0xffffff8f' and before['0x100ce0']=='0x13e970',before
    assert before['0x200bc']=='0xff' and before['0x10a7b0']=='0x0',before
    assert r(0x10a800)>>16!=0xbadf
    print(json.dumps({'stage':'before','registers':before}),flush=True)
    w(0x9a43c0,1)
    time.sleep(.002)
    middle={hex(a):hex(r(a)) for a in watch}
    print(json.dumps({'stage':'reset asserted 2ms','registers':middle}),flush=True)
    w(0x9a43c0,0)
    time.sleep(.01)
    after={hex(a):hex(r(a)) for a in watch}
    print(json.dumps({'stage':'reset deasserted 10ms','registers':after}),flush=True)
finally:
    if r(0x9a43c0)==1:
        w(0x9a43c0,0)
    m.close();os.close(fd)
PY
wait "$trace_pid"
python3 - <<'PY'
import json
watch={'fbpa_geometry_plm','lmr','secure_scratch_12','fsp_boot','pmu_cmd_head','pmu_error','fbio_mask','fbfalcon_cpuctl'}
events=[]
for line in open('fbf-engine-reset-trace.jsonl'):
 e=json.loads(line)
 if e.get('name') in watch:events.append(e)
print(json.dumps({'trace_events':events,'trace_complete':True}))
PY
