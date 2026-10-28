"""Read-only inventory of NVIDIA RM thermal targets and live sensors."""
import ctypes as C
import json
from access import Session

class Instruction(C.Structure):
    _fields_=[('result',C.c_uint32),('executed',C.c_uint32),
              ('opcode',C.c_uint32),('operands',C.c_uint32*8)]

class Params(C.Structure):
    _fields_=[('apiVersion',C.c_uint32),('apiRevision',C.c_uint32),
              ('instructionSize',C.c_uint32),('executeFlags',C.c_uint32),
              ('successful',C.c_uint32),('count',C.c_uint32),
              ('instructions',Instruction*32)]

CMD=0x20800513
def query(s, items):
    p=Params(apiVersion=1,apiRevision=0,instructionSize=C.sizeof(Instruction),
             executeFlags=1,count=len(items))
    for i,(op,idx) in enumerate(items):
        p.instructions[i].opcode=op
        if idx is not None:p.instructions[i].operands[0]=idx
    status=s.control(CMD,p)
    return {'rm_status':hex(status),'successful':p.successful,
            'results':[{'opcode':hex(i.opcode),'executed':i.executed,
                        'status':hex(i.result),'values':list(i.operands)[:3]}
                       for i in p.instructions[:len(items)]]}

s=Session()
try:
    header=query(s,[(0x100,None),(0x500,None)])
    print(json.dumps({'header':header}),flush=True)
    if header['rm_status']!='0x0':raise SystemExit
    n_targets=header['results'][0]['values'][0]
    n_sensors=header['results'][1]['values'][0]
    assert n_targets<=32 and n_sensors<=32,(n_targets,n_sensors)
    targets=query(s,[(0x101,i) for i in range(n_targets)])
    print(json.dumps({'targets':targets}),flush=True)
    if n_sensors:
        providers=query(s,[(0x510,i) for i in range(n_sensors)])
        targets_of_sensors=query(s,[(0x520,i) for i in range(n_sensors)])
        readings=query(s,[(0x1500,i) for i in range(n_sensors)])
        print(json.dumps({'sensor_providers':providers,
                          'sensor_targets':targets_of_sensors,
                          'sensor_readings':readings}),flush=True)
finally:s.close()
