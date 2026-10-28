#!/usr/bin/env python3
"""Capture only GSP-tagged raw NVLOG buffers through documented RM GET controls."""
import argparse,ctypes,hashlib,json,os,pathlib,sys
sys.path.insert(0,'/root/tensor-unlock')
import query_rates_v2_throttle as q
p=argparse.ArgumentParser();p.add_argument('output');args=p.parse_args();out=pathlib.Path(args.output);out.mkdir(parents=True,exist_ok=False)
class Info(ctypes.Structure):
 _fields_=[('component',ctypes.c_uint32),('version',ctypes.c_uint32),('runtimeSizes',ctypes.c_uint8*16),('printFlags',ctypes.c_uint32),('signature',ctypes.c_uint32*4),('bufferTags',ctypes.c_uint32*3840)]
class BufferInfo(ctypes.Structure):
 _fields_=[(n,ctypes.c_uint32) for n in ['component','buffer','tag','size','flags','pos','overflow']]
class Read(ctypes.Structure):
 _fields_=[('component',ctypes.c_uint32),('buffer',ctypes.c_uint32),('blockNum',ctypes.c_uint32),('size',ctypes.c_uint32),('data',ctypes.c_uint8*4000)]
identity=q.command_output(['nvidia-smi','--query-gpu=uuid,driver_version','--format=csv,noheader'])
if identity != 'GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea, 580.95.05':raise SystemExit('identity mismatch: '+identity)
fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC);root=0;devfd=None;device=0
report={'method':'NV0000_CTRL_CMD_NVD_GET_NVLOG_INFO/BUFFER_INFO/GET_NVLOG','buffers':[]}
try:
 root=q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
 devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC);q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,ctypes.c_int(fd))
 prm=q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,hTargetClient=0,hTargetDevice=0,flags=0,vaSpaceSize=0,vaStartInternal=0,vaLimitInternal=0,vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
 device=q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,prm)
 info=Info(component=0x800);q.rm_control(fd,root,root,0x604,info)
 report.update(version=info.version,printFlags=hex(info.printFlags),signature=[hex(x) for x in info.signature],runtimeSizes=list(info.runtimeSizes))
 for index,tag in enumerate(info.bufferTags):
  if not tag:continue
  name=tag.to_bytes(4,'big').decode('ascii',errors='replace')
  row={'index':index,'tag':hex(tag),'tag_text':name};report['buffers'].append(row)
  if not ('GSP' in name or 'PSG' in name):continue
  bi=BufferInfo(component=0x800,buffer=index);q.rm_control(fd,root,root,0x605,bi)
  row.update(size=bi.size,flags=hex(bi.flags),pos=bi.pos,overflow=bi.overflow)
  if bi.size>8*1024*1024:raise RuntimeError('refuse oversized NVLOG buffer')
  raw=bytearray()
  try:
   for block in range(bi.size//4000+2):
    read=Read(component=0x800,buffer=index,blockNum=block,size=4000);q.rm_control(fd,root,root,0x606,read)
    raw.extend(bytes(read.data)[:read.size])
    if read.size<4000:break
   else:raise RuntimeError('no final NVLOG block')
  finally:
   bi=BufferInfo(component=0x800,buffer=index,flags=0);q.rm_control(fd,root,root,0x605,bi)
  dest=out/f'{index:04d}-{tag:08x}.bin';dest.write_bytes(raw);row.update(file=dest.name,sha256=hashlib.sha256(raw).hexdigest(),captured_bytes=len(raw),head=raw[:96].hex())
finally:
 if device:report['free_device']=q.rm_free(fd,root,root,device)
 if root:report['free_root']=q.rm_free(fd,root,0,root)
 if devfd is not None:os.close(devfd)
 os.close(fd)
 (out/'capture.json').write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps(report,indent=2))
