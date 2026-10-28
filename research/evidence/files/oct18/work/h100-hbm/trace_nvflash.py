import gdb,struct,json
out=open('/home/Ubuntu/h100-hbm/nvflash-nvdm-trace.jsonl','w')
seen=set();count=0

def vector(ptr):
 b=bytes(gdb.selected_inferior().read_memory(ptr,24));start,end,cap=struct.unpack('<QQQ',b)
 assert start<=end<=cap and end-start<0x1000000
 return bytes(gdb.selected_inferior().read_memory(start,min(end-start,128))),end-start
class Done(gdb.FinishBreakpoint):
 def __init__(self,ptr,key):super().__init__(gdb.newest_frame(),internal=True);self.ptr=ptr;self.key=key
 def stop(self):
  try:
   data,n=vector(self.ptr);out.write(json.dumps({'reply_to':self.key,'size':n,'prefix':data.hex()})+'\n');out.flush()
  except Exception as e:out.write(json.dumps({'finish_error':str(e)})+'\n');out.flush()
  return False
class Call(gdb.Breakpoint):
 def stop(self):
  global count
  count+=1
  try:
   p=int(gdb.parse_and_eval('$rsi'));response=int(gdb.parse_and_eval('$rdx'));data,n=vector(p);key=data[:16].hex()
   if key not in seen and len(seen)<30:
    seen.add(key);out.write(json.dumps({'call':count,'size':n,'prefix':data.hex(),'backtrace':gdb.execute('bt 5',to_string=True)})+'\n');out.flush();Done(response,key)
  except Exception as e:out.write(json.dumps({'error':str(e)})+'\n');out.flush()
  return False
Call('*0x769fd6',internal=True)
def ended(event):out.write(json.dumps({'total_calls':count})+'\n');out.flush();out.close()
gdb.events.exited.connect(ended)
