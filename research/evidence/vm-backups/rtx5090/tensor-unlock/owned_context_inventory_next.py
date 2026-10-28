"""Inspect only the compute context allocated by this process; no register writes."""
import ctypes as C
import json
import sys
import time
import hashlib
from pathlib import Path
from tinygrad.device import Device

class Info(C.Structure):
    _fields_=[('alignment',C.c_uint64),('size',C.c_uint64),('handle',C.c_uint64),
              ('pages',C.c_uint64),('physical',C.c_uint64),('kind_id',C.c_uint32),
              ('aperture',C.c_uint32),('pte_kind',C.c_uint32),('page_size',C.c_uint32),
              ('contiguous',C.c_uint8),('global_buffer',C.c_uint8),('local_buffer',C.c_uint8),
              ('device_descendant',C.c_uint8),('uuid',C.c_uint8*16)]
class Params(C.Structure):
    _fields_=[('client',C.c_uint32),('channel',C.c_uint32),('count',C.c_uint32),('info',Info*64)]
assert C.sizeof(Info)==80 and C.sizeof(Params)==5136
dev=Device['NV']
assert dev.arch=='sm_120' and dev.iface.compute_class==0xcec0
_ = dev.fifos
if '--regread' in sys.argv or '--debug-regread' in sys.argv:
    sys.path.insert(0,'/root/tensor-unlock/pmu-unlock')
    from read_gsp_regops import RegOp,RegParams
    from tinygrad.runtime.ops_nv import nv_gpu
    dev.synchronize()
    dev.iface.rm_control(dev.channel_group,nv_gpu.NVA06C_CTRL_CMD_GPFIFO_SCHEDULE,
                         nv_gpu.NVA06C_CTRL_GPFIFO_SCHEDULE_PARAMS(bEnable=0))
    try:
        class DebugRegs(C.Structure):
            _fields_=[('nontransactional',C.c_uint8),('count',C.c_uint32),('ops',RegOp*100)]
        debug='--debug-regread' in sys.argv
        assert C.sizeof(DebugRegs)==3208
        params=DebugRegs(nontransactional=1,count=3) if debug else None
        ops=params.ops if debug else (RegOp*2)()
        addresses=((0,0x823814),(1,0x500800),(1,0x418800)) if debug else ((1,0x500800),(1,0x418800))
        for op,(kind,address) in zip(ops,addresses):
            op.regOp=0;op.regType=kind;op.regOffset=address;op.regValueLo=0xa5a5a5a5
        if not debug:params=RegParams(hClientTarget=dev.iface.root,hChannelTarget=dev.debug_channel,
            bNonTransactional=1,regOpCount=2,regOps=C.addressof(ops))
        error=None
        try:dev.iface.rm_control(dev.debugger if debug else dev.subdevice,0x83de031d if debug else 0x20800122,params)
        except RuntimeError as exc:error=str(exc)
        print(json.dumps({'debugger_api':debug,'context_read_error':error,'owned_registers':[
            {'address':hex(op.regOffset),'status':op.regStatus,'value':hex(op.regValueLo)} for op in list(ops)[:len(addresses)]]}),flush=True)
    finally:
        dev.iface.rm_control(dev.channel_group,nv_gpu.NVA06C_CTRL_CMD_GPFIFO_SCHEDULE,
                             nv_gpu.NVA06C_CTRL_GPFIFO_SCHEDULE_PARAMS(bEnable=1))
    raise SystemExit(0)
if '--capture' in sys.argv:
    at=sys.argv.index('--capture'); trace=Path(sys.argv[at+1]); dest=Path(sys.argv[at+2])
    dest.mkdir(parents=True,exist_ok=True)
    resources={}; deadline=time.monotonic()+5
    while time.monotonic()<deadline:
        owner=None
        for line in trace.read_text().splitlines():
            try: row=json.loads(line)
            except json.JSONDecodeError: continue
            if 'retain_status' in row:
                owner=(row['client'],row['channel']) if row['retain_status']==0 else None
            elif 'resource' in row and owner==(dev.iface.root,dev.debug_channel):
                resources[row['type']]=row
        if all(t in resources for t in (0,2)):break
        time.sleep(.02)
    assert all(t in resources for t in (0,2)),resources
    from tinygrad.runtime.ops_nv import nv_gpu
    dev.synchronize()
    dev.iface.rm_control(dev.channel_group,nv_gpu.NVA06C_CTRL_CMD_GPFIFO_SCHEDULE,
                         nv_gpu.NVA06C_CTRL_GPFIFO_SCHEDULE_PARAMS(bEnable=0))
    try:
        sys.path.insert(0,'/root/tensor-unlock/pmu-unlock')
        from pmu_fb_read import read_fb
        manifest={'client':dev.iface.root,'channel':dev.debug_channel,'buffers':[]}
        for kind in (0,2):
            r=resources[kind]; address,size=r['physical'],r['size']
            assert r['contiguous']==1 and r['sysmem']==0 and r['pte_kind']==0,r
            assert 0<address<address+size<=0x800000000 and 0<size<=0x400000 and size%4096==0,r
            def snapshot():
                return b''.join(read_fb(None,address+i,min(0x200000,size-i)) for i in range(0,size,0x200000))
            raw=snapshot();second=snapshot()
            changed=sum(a!=b for a,b in zip(raw,second))
            assert changed==0,('context changed during two quiescent reads',kind,changed)
            assert any(raw),('empty context buffer',kind)
            (dest/f'buffer-{kind}.bin').write_bytes(raw)
            entry={**r,'sha256':hashlib.sha256(raw).hexdigest(),'stable_reads':2,
                   'nonzero_bytes':sum(x!=0 for x in raw)}
            manifest['buffers'].append(entry)
            print(json.dumps({'captured_context':entry}),flush=True)
        (dest/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    finally:
        dev.iface.rm_control(dev.channel_group,nv_gpu.NVA06C_CTRL_CMD_GPFIFO_SCHEDULE,
                             nv_gpu.NVA06C_CTRL_GPFIFO_SCHEDULE_PARAMS(bEnable=1))
    raise SystemExit(0)
if '--trace' in sys.argv:
    print(json.dumps({'own_client':hex(dev.iface.root),'own_channel':hex(dev.debug_channel),
                      'own_group':hex(dev.channel_group),'trace_ready':True}),flush=True)
    time.sleep(1)
    raise SystemExit(0)
params=Params(client=dev.iface.root,channel=dev.debug_channel)
dev.iface.rm_control(dev.subdevice,0x20801219,params)
assert 0<params.count<=64
print(json.dumps({'own_client':hex(dev.iface.root),'own_channel':hex(dev.debug_channel),
    'buffers':[{'type':x.kind_id,'size':x.size,'alignment':x.alignment,'pages':x.pages,
                'physical':hex(x.physical),'aperture':x.aperture,'pte_kind':x.pte_kind,
                'page_size':x.page_size,'contiguous':bool(x.contiguous),
                'global':bool(x.global_buffer),'local':bool(x.local_buffer)}
               for x in list(params.info)[:params.count]]}),flush=True)
