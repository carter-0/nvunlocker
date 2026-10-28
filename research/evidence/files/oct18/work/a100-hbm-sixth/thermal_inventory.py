"""Enumerate thermal targets and sensors through NVIDIA's public read API."""
import ctypes as C
import json
from a100_rm import Session

class Instruction(C.Structure):
    _fields_=[('result',C.c_uint32),('executed',C.c_uint32),
              ('opcode',C.c_uint32),('operands',C.c_uint32*8)]

class Execute(C.Structure):
    _fields_=[('version',C.c_uint32),('revision',C.c_uint32),
              ('instruction_size',C.c_uint32),('flags',C.c_uint32),
              ('successful',C.c_uint32),('count',C.c_uint32),
              ('instructions',Instruction*32)]

def query(session, requests):
    assert len(requests)<=32
    p=Execute(version=1,instruction_size=C.sizeof(Instruction),flags=1,count=len(requests))
    for entry,(opcode,index) in zip(p.instructions,requests):
        assert opcode in (0x100,0x101,0x301,0x500,0x510,0x520,0x540,0x1500)
        entry.opcode=opcode;entry.operands[0]=index
    code=session.control(0x20800513,p)
    assert code==0,hex(code)
    result=[]
    for entry in p.instructions[:len(requests)]:
        result.append({'opcode':hex(entry.opcode),'status':hex(entry.result),
                       'executed':entry.executed,'values':list(entry.operands[:3])})
    return result

if __name__=='__main__':
    s=Session()
    try:
        counts=query(s,[(0x100,0),(0x500,0)])
        print(json.dumps({'counts':counts}),flush=True)
        assert all(v['executed'] and v['status']=='0x0' for v in counts)
        targets,sensors=[v['values'][0] for v in counts]
        assert targets<=32 and sensors<=256
        print(json.dumps({'targets':query(s,[(0x101,i) for i in range(targets)])}),flush=True)
        for i in range(sensors):
            print(json.dumps({'sensor':i,'attributes':query(s,[(op,i) for op in (0x510,0x520,0x540,0x1500)])}),flush=True)
    finally:s.close()
