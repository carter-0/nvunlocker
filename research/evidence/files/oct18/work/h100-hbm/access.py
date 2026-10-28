import ctypes as C
import os
import subprocess
import rm_api as q

class RegOp(C.Structure):
    _fields_=[(n,t) for n,t in [('regOp',C.c_uint8),('regType',C.c_uint8),('regStatus',C.c_uint8),('regQuad',C.c_uint8),
        ('regGroupMask',C.c_uint32),('regSubGroupMask',C.c_uint32),('regOffset',C.c_uint32),('regValueHi',C.c_uint32),
        ('regValueLo',C.c_uint32),('regAndNMaskHi',C.c_uint32),('regAndNMaskLo',C.c_uint32)]]
class RegParams(C.Structure):
    _fields_=[('hClientTarget',C.c_uint32),('hChannelTarget',C.c_uint32),('bNonTransactional',C.c_uint32),
        ('reserved00',C.c_uint32*2),('regOpCount',C.c_uint32),('regOps',C.c_uint64),('grRouteInfo',q.NV2080_CTRL_GR_ROUTE_INFO)]

class Session:
    def __init__(self):
        ident=subprocess.check_output(['nvidia-smi','--query-gpu=uuid,pci.device_id,driver_version','--format=csv,noheader'],text=True).strip()
        assert ident=='GPU-3c0a0b25-bc08-0fa2-4296-3826d8aacb13, 0x233110DE, 580.126.09',ident
        self.fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
        self.root=q.rm_alloc(self.fd,0,0,q.NV01_ROOT_CLIENT,None)
        self.devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
        q.ioctl_struct(self.devfd,q.NV_ESC_REGISTER_FD,C.c_int(self.fd))
        self.dev=q.rm_alloc(self.fd,self.root,self.root,q.NV01_DEVICE_0,q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=self.root,vaMode=0))
        self.sub=q.rm_alloc(self.fd,self.root,self.dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
    def control(self,cmd,buf):
        req=q.NVOS54_PARAMETERS(hClient=self.root,hObject=self.sub,cmd=cmd,params=C.addressof(buf),paramsSize=C.sizeof(buf))
        q.ioctl_struct(self.fd,q.NV_ESC_RM_CONTROL,req)
        return req.status
    def close(self):
        for parent,obj in [(self.dev,self.sub),(self.root,self.dev),(0,self.root)]:
            assert q.rm_free(self.fd,self.root,parent,obj)=='0x00000000'
        os.close(self.devfd);os.close(self.fd)

if __name__=='__main__':
    import json
    p=Session()
    try:
        for cmd,buf in [(0x20803101,(C.c_uint32*3)(0x29,0,0)),(0x20801359,(C.c_ubyte*6)()),(0x20800808,(C.c_ubyte*48)())]:
            status=p.control(cmd,buf)
            print(json.dumps({'command':hex(cmd),'status':status,'data':bytes(buf).hex()}),flush=True)
        regs=(RegOp*4)()
        for op,addr in zip(regs,(0,0x820c14,0x820040,0x8203f0)):op.regOffset=addr
        params=RegParams(regOpCount=len(regs),regOps=C.addressof(regs))
        status=p.control(0x20800122,params)
        print(json.dumps({'regops_status':status,'reads':[[hex(x.regOffset),x.regStatus,hex(x.regValueLo)] for x in regs]}),flush=True)
    finally:p.close()
