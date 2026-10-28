import mmap,os,struct,time,json
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as b:
 start=time.monotonic();last=None
 for i in range(121):
  current=tuple(struct.unpack_from('<I',b,a)[0] for a in (0x82381c,0x823820))
  if current!=last:print(json.dumps({'seconds':round(time.monotonic()-start,3),'ss':[hex(x) for x in current]}),flush=True);last=current
  if current==(0x88888888,8):break
  time.sleep(.5)
 else:raise SystemExit('Selectors did not settle')
os.close(fd)
