#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <cuda_bf16.h>
#include <mma.h>
#include <stdint.h>
using namespace nvcuda;
struct Timing { unsigned long long start,end; unsigned sm,marker; };
__device__ __forceinline__ unsigned long long clk(){unsigned long long x;asm volatile("mov.u64 %0, %%clock64;":"=l"(x)::"memory");return x;}
extern "C" __global__ void bench(float*out,int iters,int blocks) {
  wmma::fragment<wmma::matrix_a,16,16,16,__nv_bfloat16,wmma::row_major> a[4];
  wmma::fragment<wmma::matrix_b,16,16,16,__nv_bfloat16,wmma::col_major> b;
  wmma::fragment<wmma::accumulator,16,16,16,float> c[4];
  wmma::fill_fragment(b,__float2bfloat16(1.0f/64));
  #pragma unroll
  for(int j=0;j<4;j++) { wmma::fill_fragment(a[j],__float2bfloat16(float(1<<j)/64)); wmma::fill_fragment(c[j],0.0f); }
  Timing*t=reinterpret_cast<Timing*>(out+size_t(blocks)*128*16);
  __shared__ volatile float completion[128];
  if(threadIdx.x==0){unsigned sm;asm volatile("mov.u32 %0, %%smid;":"=r"(sm));t[blockIdx.x].sm=sm;t[blockIdx.x].start=clk();}
  __syncthreads();
  for(int k=0;k<iters;k++) {
    #pragma unroll
    for(int j=0;j<4;j++)wmma::mma_sync(c[j],a[j],b,c[j]);
  }
  float sum=0;
  #pragma unroll
  for(int j=0;j<4;j++) {
    #pragma unroll
    for(int i=0;i<c[j].num_elements;i++)sum+=c[j].x[i];
  }
  completion[threadIdx.x]=sum;__syncthreads();
  if(threadIdx.x==0){t[blockIdx.x].end=clk();t[blockIdx.x].marker=0x51a7e00d;}
  #pragma unroll
  for(int j=0;j<4;j++) {
    #pragma unroll
    for(int i=0;i<4;i++)out[(size_t(blockIdx.x)*128+threadIdx.x)*16+j*4+i]=c[j].x[i];
  }
}
