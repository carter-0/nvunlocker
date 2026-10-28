"""Read-only H100 memory topology via ordinary RM queries."""
import ctypes as C
import json
import os
import struct
import subprocess
import rm_api as q

identity=subprocess.check_output(['nvidia-smi','--query-gpu=uuid,pci.device_id,driver_version','--format=csv,noheader'],text=True).strip()
assert identity=='GPU-3c0a0b25-bc08-0fa2-4296-3826d8aacb13, 0x233110DE, 580.126.09',identity
fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
root=dev=sub=0;devfd=None
def control(cmd,buf):
    request=q.NVOS54_PARAMETERS(hClient=root,hObject=sub,cmd=cmd,params=C.addressof(buf),paramsSize=C.sizeof(buf))
    q.ioctl_struct(fd,q.NV_ESC_RM_CONTROL,request)
    return request.status
try:
    root=q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
    devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
    q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,C.c_int(fd))
    dev=q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,vaMode=0))
    sub=q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
    indices=[4,7,8,11,12,13,14,20,24,25,26,27,28,32,33,34,35,36,37,39,43,45,53,55,56]
    buf=(C.c_ubyte*(4+128*8))();struct.pack_into('<I',buf,0,len(indices))
    for i,index in enumerate(indices):struct.pack_into('<II',buf,4+8*i,index,0)
    status=control(0x20801303,buf)
    print(json.dumps({'info_status':status,'values':{hex(i):{'value':struct.unpack_from('<I',buf,8+8*n)[0],'hex':hex(struct.unpack_from('<I',buf,8+8*n)[0])} for n,i in enumerate(indices)}}),flush=True)
    for kind,partitions in [(1,[0xffffffff]),(2,range(12)),(4,range(12)),(10,range(24)),(12,range(12))]:
        for partition in partitions:
            buf=(C.c_ubyte*3848)();struct.pack_into('<H',buf,0,1);struct.pack_into('<H',buf,8,kind)
            struct.pack_into('<I',buf,16,partition)
            status=control(0x20801346,buf)
            print(json.dumps({'kind':kind,'partition':partition,'status':status,'query_status':struct.unpack_from('<I',buf,12)[0],'data':bytes(buf[16:48]).hex()}),flush=True)
finally:
    for name,parent,obj in [('sub',dev,sub),('dev',root,dev),('root',0,root)]:
        if obj:print(json.dumps({'free':name,'status':q.rm_free(fd,root,parent,obj)}))
    if devfd is not None:os.close(devfd)
    os.close(fd)
