#!/usr/bin/env python3
from pathlib import Path
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('--target',type=lambda x:int(x,0),default=0x823804)
parser.add_argument('--value',type=lambda x:int(x,0),default=0xffffffff)
a=parser.parse_args()
BASE=0x600; FILL=0x19c
P={
0xf948:a.target,0xf950:0x21b2,0xf960:0x1c100,0xf968:0x33fc,
0xf974:a.value,0xf97c:0x7acc,0xf980:0x21b2,0xf990:0x1c200,
0xf998:0x33fc,0xf9a4:0x800000f2,0xf9ac:0x7acc,0xf9b0:0x21b2,
0xf9c0:0x1c000,0xf9c8:0x33fc,0xf9dc:0x7acc,0xf9e0:0x771e,
}
def w(a): return P.get(a-BASE,FILL)
def pop(sp,hi,imm):
 r={}
 for n in range(hi,-1,-1):r[n]=w(sp);sp+=4
 sp+=imm;ra=w(sp);return r,ra,sp+4
sp=0xff30
regs={}
for hi,imm,ra in [(6,4,0x21b2),(3,4,0x33fc),(2,4,0x7acc)]:
 regs,x,sp=pop(sp,hi,imm);assert x==ra,(hex(sp),hex(x),hex(ra))
# Initial elevators produce first local write.
r10=0x1c100;r11=a.target;r0=a.value
writes=[]
for expected_next in (0x21b2,):
 writes.append((r10,r11));ra=w(sp);sp+=4;assert ra==expected_next
# value in r0 -> r10, pop second local address, elevator -> write data
r10=r0;regs,ra,sp=pop(sp,3,4);r0=regs[0];assert ra==0x33fc
r11=r10;r10=r0;regs,ra,sp=pop(sp,2,4);r0=regs[0];assert ra==0x7acc
writes.append((r10,r11));ra=w(sp);sp+=4;assert ra==0x21b2
# command stage
r10=r0;regs,ra,sp=pop(sp,3,4);r0=regs[0];assert ra==0x33fc
r11=r10;r10=r0;regs,ra,sp=pop(sp,2,4);r0=regs[0];assert ra==0x7acc
writes.append((r10,r11));ra=w(sp);sp+=4;assert ra==0x771e
assert writes==[(0x1c100,a.target),(0x1c200,a.value),(0x1c000,0x800000f2)],writes
assert sp==0xffe4,hex(sp)
print('PASS posted writes:',*[f'I[{a:#x}]={v:#010x}' for a,v in writes],f'teardown={ra:#x}',f'next_sp={sp:#x}')
