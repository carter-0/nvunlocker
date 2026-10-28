import mmap,os,struct,time,json
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
try:
 with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as b:
  def rd(x):return struct.unpack_from('<I',b,x)[0]
  end=time.monotonic()+8
  last=None
  while time.monotonic()<end:
   v=(rd(0x200bc),rd(0x820c14),rd(0x820814),rd(0x820040))
   if v!=last:print(json.dumps({'fsp_ready':hex(v[0]),'memory_disable':hex(v[1]),'memory_ctrl':hex(v[2]),'override_gate':hex(v[3])}),flush=True);last=v
   if v[0]==0xff:break
   time.sleep(.01)
  else:raise TimeoutError('FSP not boot complete')
finally:os.close(fd)
