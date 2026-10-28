#!/bin/bash
set -euo pipefail
cd /home/Ubuntu/h100-hbm
recover() {
    set +e
    bash run_preinit_probe.sh >/tmp/h100-fbf-flr-recovery.log 2>&1
    rc=$?
    echo "FLR recovery exit=$rc"
    cat /tmp/h100-fbf-flr-recovery.log
}
trap recover EXIT

python3 trace_lmr_boot.py 4 > fbf-restart-trace.jsonl &
trace_pid=$!
sleep .1
python3 - <<'PY'
import json,mmap,os,struct,time
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
r=lambda a:struct.unpack_from('<I',m,a)[0]
w=lambda a,v:struct.pack_into('<I',m,a,v)
watch=(0x9a4100,0x9a4104,0x9a43c0,0x9a0148,0x100ce0,0x200bc,0x10a800)
before={hex(a):hex(r(a)) for a in watch}
assert before['0x9a4100']=='0x10' and before['0x9a0148']=='0xffffff8f',before
assert before['0x100ce0']=='0x13e970' and before['0x200bc']=='0xff',before
assert r(0x10a7b0)==0 and r(0x10a800)>>16!=0xbadf
print(json.dumps({'stage':'before FBF start','registers':before}),flush=True)
w(0x9a4100,2)
time.sleep(.005)
print(json.dumps({'stage':'5ms after FBF start','registers':{hex(a):hex(r(a)) for a in watch}}),flush=True)
m.close();os.close(fd)
PY
wait "$trace_pid"
python3 - <<'PY'
import json
events=[]
with open('fbf-restart-trace.jsonl') as f:
 for line in f:
  e=json.loads(line)
  if e.get('name') in ('fbpa_geometry_plm','fbfalcon_cpuctl','fbfalcon_mailbox0','fbfalcon_hwcfg2','lmr','secure_scratch_12','fsp_boot','pmu_cmd_head','pmu_error','fbio_mask'):
   events.append(e)
print(json.dumps({'trace_events':events,'trace_complete':True}))
PY
