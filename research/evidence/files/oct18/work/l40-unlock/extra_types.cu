#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <cstdint>
#define CU(x) do{auto e=(x); if(e!=cudaSuccess){fprintf(stderr,"CUDA:%s\n",cudaGetErrorString(e));exit(2);}}while(0)
template<int M> __global__ void kernel(unsigned *out,int iters){
 unsigned d[4][4]={};
 float completed[4][4]={};
 for(int k=0;k<iters;k++){
  #pragma unroll
  for(int j=0;j<4;j++){
   unsigned a,b;
   if constexpr(M==0){a=0x08080808u*(j+1);b=0x08080808u;}
   else if constexpr(M==1){a=0x01010101u*(j+1);b=0x01010101u;}
   else{a=0x11111111u*(j+1);b=0x11111111u;}
   if constexpr(M==3){
    float t=__uint_as_float(d[j][0]);
    float a=float(j+1)/16.0f,b=1.0f/64;
    asm volatile("fma.rn.f32 %0,%1,%2,%0;" : "+f"(t):"f"(a),"f"(b));
    d[j][0]=__float_as_uint(t);
   }
   if constexpr(M==0) asm volatile("mma.sync.aligned.m16n8k32.row.col.f32.e4m3.e4m3.f32 {%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};" : "+r"(d[j][0]),"+r"(d[j][1]),"+r"(d[j][2]),"+r"(d[j][3]):"r"(a),"r"(b));
   if constexpr(M==0){
    if((k&127)==127){
     #pragma unroll
     for(int q=0;q<4;q++){completed[j][q]+=__uint_as_float(d[j][q]);d[j][q]=0;}
    }
   }
   if constexpr(M==1) asm volatile("mma.sync.aligned.m16n8k32.row.col.s32.s8.s8.s32 {%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};" : "+r"(d[j][0]),"+r"(d[j][1]),"+r"(d[j][2]),"+r"(d[j][3]):"r"(a),"r"(b));
   if constexpr(M==2) asm volatile("mma.sync.aligned.m16n8k64.row.col.s32.s4.s4.s32 {%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};" : "+r"(d[j][0]),"+r"(d[j][1]),"+r"(d[j][2]),"+r"(d[j][3]):"r"(a),"r"(b));
  }
 }
 size_t t=(size_t(blockIdx.x)*blockDim.x+threadIdx.x)*16;
 #pragma unroll
 for(int j=0;j<4;j++) for(int q=0;q<4;q++)out[t+j*4+q]=M==0?__float_as_uint(completed[j][q]+__uint_as_float(d[j][q])):d[j][q];
}
template<int M> void test(int sms){
 const int blocks=sms*8,iters=8191; size_t count=size_t(blocks)*128*16;
 unsigned *p;CU(cudaMalloc(&p,count*4));
 kernel<M><<<blocks,128>>>(p,iters);CU(cudaGetLastError());CU(cudaDeviceSynchronize());
 cudaEvent_t a,b;CU(cudaEventCreate(&a));CU(cudaEventCreate(&b));std::vector<float> ms;
 for(int r=0;r<5;r++){CU(cudaEventRecord(a));kernel<M><<<blocks,128>>>(p,iters);CU(cudaGetLastError());CU(cudaEventRecord(b));CU(cudaEventSynchronize(b));float t;CU(cudaEventElapsedTime(&t,a,b));ms.push_back(t);}
 std::vector<unsigned> got(count);CU(cudaMemcpy(got.data(),p,count*4,cudaMemcpyDeviceToHost));
 for(size_t i=0;i<count;i++){
  int j=(i/4)%4; unsigned expected;
  if constexpr(M==0){float f=float(iters)*(1<<j)/128.0f;memcpy(&expected,&f,4);}
  else expected=iters*(M==1?32:64)*(j+1);
  if(got[i]!=expected){fprintf(stderr,"type%d bad result %zu got%08x expected%08x\n",M,i,got[i],expected);exit(3);}
 }
 std::sort(ms.begin(),ms.end()); double ops=double(blocks)*4*iters*4*(M==2?16384:8192);
 printf("{\"type\":\"%s\",\"dense_teraops\":%.6f,\"median_ms\":%.6f,\"checked_elements\":%zu,\"errors\":0}\n",M==0?"fp8_e4m3_f32":M==1?"int8_s32":"int4_s32",ops/(ms[2]*1e9),ms[2],count);
 CU(cudaFree(p));CU(cudaEventDestroy(a));CU(cudaEventDestroy(b));
}
int main(){cudaDeviceProp p;CU(cudaGetDeviceProperties(&p,0));if(p.major!=8||p.minor!=9)return 1;test<0>(p.multiProcessorCount);test<1>(p.multiProcessorCount);test<2>(p.multiProcessorCount);test<3>(p.multiProcessorCount);}
