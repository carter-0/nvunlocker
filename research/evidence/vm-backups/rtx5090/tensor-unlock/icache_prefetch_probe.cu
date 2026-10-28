#include <cuda_runtime.h>
#include <stdint.h>
#ifndef UNROLL
#define UNROLL 32
#endif
extern "C" __global__ void icache_probe(uint32_t* out,int loops,int blocks){
    unsigned id=blockIdx.x*128+threadIdx.x;
    unsigned a0=id,a1=id+1,a2=id+2,a3=id+3,a4=id+4,a5=id+5,a6=id+6,a7=id+7;
    unsigned mul=1664525u,add=1013904223u,sm;asm volatile("mov.u32 %0, %%smid;":"=r"(sm));
    __syncthreads();unsigned long long start=clock64();
    #pragma unroll 1
    for(int k=0;k<loops;k++){
        #pragma unroll
        for(int i=0;i<UNROLL;i++){
            asm volatile(
                "mad.lo.u32 %0,%0,%8,%9;\n"
                "mad.lo.u32 %1,%1,%8,%9;\n"
                "mad.lo.u32 %2,%2,%8,%9;\n"
                "mad.lo.u32 %3,%3,%8,%9;\n"
                "mad.lo.u32 %4,%4,%8,%9;\n"
                "mad.lo.u32 %5,%5,%8,%9;\n"
                "mad.lo.u32 %6,%6,%8,%9;\n"
                "mad.lo.u32 %7,%7,%8,%9;\n"
                :"+r"(a0),"+r"(a1),"+r"(a2),"+r"(a3),"+r"(a4),"+r"(a5),"+r"(a6),"+r"(a7):"r"(mul),"r"(add));
        }
    }
    __syncthreads();unsigned long long finish=clock64();
    out[id*8+0]=a0;out[id*8+1]=a1;out[id*8+2]=a2;out[id*8+3]=a3;
    out[id*8+4]=a4;out[id*8+5]=a5;out[id*8+6]=a6;out[id*8+7]=a7;
    if(threadIdx.x==0){
        unsigned* p=out+blocks*128*8+blockIdx.x*6;
        p[0]=start;p[1]=start>>32;p[2]=finish;p[3]=finish>>32;p[4]=sm;p[5]=0;
    }
}
