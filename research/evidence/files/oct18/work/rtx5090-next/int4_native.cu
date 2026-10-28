// Small application kernel for comparing native instruction encodings.
#include <cuda_runtime.h>
#ifndef BITS
#define BITS 8
#endif
#if BITS == 8
#define INSTRUCTION "mma.sync.aligned.m16n8k32.row.col.s32.s8.s8.s32 "
#else
#define INSTRUCTION "mma.sync.aligned.m16n8k64.row.col.s32.s4.s4.s32 "
#endif
extern "C" __global__ void one(unsigned*out,const unsigned*a,const unsigned*b){
 unsigned tid=threadIdx.x;
 unsigned a0=a[tid*4],a1=a[tid*4+1],a2=a[tid*4+2],a3=a[tid*4+3];
 unsigned b0=b[tid*2],b1=b[tid*2+1];
 unsigned d0,d1,d2,d3;
 asm volatile(INSTRUCTION "{%0,%1,%2,%3},{%4,%5,%6,%7},{%8,%9},{%10,%10,%10,%10};"
 :"=r"(d0),"=r"(d1),"=r"(d2),"=r"(d3)
 :"r"(a0),"r"(a1),"r"(a2),"r"(a3),"r"(b0),"r"(b1),"r"(0));
 out[tid*4]=d0;out[tid*4+1]=d1;out[tid*4+2]=d2;out[tid*4+3]=d3;
}
