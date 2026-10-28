// One-entry native cubins for normal private-context launch measurements.
// Based on the independently validated precision_cycles_probe.cu arithmetic.
#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <stdint.h>

#ifndef MODE
#define MODE 1
#endif
#ifndef SENTINEL
#define SENTINEL 0
#endif
enum Mode { H16=0,H32=1,B32=2,T32=3,FMA32=4 };
constexpr int THREADS=128,CHAINS=4;
struct Timing { unsigned long long start,end; unsigned sm,marker; };
static_assert(sizeof(Timing)==24);

template<Mode M> __device__ __forceinline__ void step(unsigned(&d)[4],unsigned a,unsigned b) {
  if constexpr(M==H16) {
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f16.f16.f16.f16 {%0,%1}, {%2,%3,%4,%5}, {%6,%7}, {%0,%1};"
      : "+r"(d[0]),"+r"(d[1]) : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==H32) {
#if VARIANT == 1
    asm volatile("mma.sync.aligned.m16n8k8.row.col.f32.f16.f16.f32 {%0,%1,%2,%3}, {%4,%5}, {%6}, {%0,%1,%2,%3};"
      : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(a),"r"(b));
#elif VARIANT == 2 || VARIANT == 3
#if VARIANT == 2
#define SP_INSTR "mma.sp::ordered_metadata.sync.aligned.m16n8k32.row.col.f32.f16.f16.f32 "
#else
#define SP_INSTR "mma.sp.sync.aligned.m16n8k32.row.col.f32.f16.f16.f32 "
#endif
    asm volatile(SP_INSTR "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9,%10,%11}, {%0,%1,%2,%3}, %12, 0x0;"
      : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b),"r"(b),"r"(b),"r"(0x44444444u));
#else
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32 {%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
#endif
  } else if constexpr(M==B32) {
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.bf16.bf16.f32 {%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==T32) {
    asm volatile("mma.sync.aligned.m16n8k8.row.col.f32.tf32.tf32.f32 {%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else {
    #pragma unroll
    for(int i=0;i<4;i++) {
      float x=__uint_as_float(d[i]);
      asm volatile("fma.rn.f32 %0,%1,%2,%0;" : "+f"(x) : "f"(__uint_as_float(a)),"f"(__uint_as_float(b)));
      d[i]=__float_as_uint(x);
    }
  }
}
template<Mode M> __device__ __forceinline__ float unpack(const unsigned(&d)[4],int i) {
  if constexpr(M==H16)return __half2float(__ushort_as_half((d[i/2]>>(16*(i&1)))&0xffff));
  else return __uint_as_float(d[i]);
}
__device__ __forceinline__ unsigned long long clock_value() {
  unsigned long long v;asm volatile("mov.u64 %0, %%clock64;":"=l"(v)::"memory");return v;
}
__device__ __forceinline__ unsigned sm_value() {
  unsigned v;asm volatile("mov.u32 %0, %%smid;":"=r"(v));return v;
}

#if SENTINEL
extern "C" __global__ void sentinel(float*out) {
  constexpr Mode M=static_cast<Mode>(MODE);
  unsigned d[4];
  #pragma unroll
  for(int i=0;i<4;i++)d[i]=(M==H16?0x64006400u:0x44800000u);
  const unsigned ab=(M==B32?0x3c803c80u:M==T32?0x3c800000u:0x24002400u);
  #pragma unroll 1
  for(int k=0;k<257;k++)step<M>(d,ab,ab);
  #pragma unroll
  for(int i=0;i<4;i++)out[size_t(threadIdx.x)*4+i]=unpack<M>(d,i);
}
#else
extern "C" __global__ void bench(float*out,int iters,int blocks) {
  constexpr Mode M=static_cast<Mode>(MODE);
  Timing*timing=reinterpret_cast<Timing*>(out+size_t(blocks)*THREADS*CHAINS*4);
  unsigned d[CHAINS][4]={};float completed[CHAINS][4]={};unsigned a[CHAINS],b;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    if constexpr(M==H16||M==H32)a[j]=0x24002400u+j*0x04000400u;
    else if constexpr(M==B32)a[j]=0x3c803c80u+j*0x00800080u;
    else a[j]=0x3c800000u+j*0x00800000u;
  }
  if constexpr(M==H16||M==H32)b=0x24002400u;
  else if constexpr(M==B32)b=0x3c803c80u;
  else if constexpr(M==FMA32)b=0x3c800000u+(threadIdx.x&1)*0x00800000u;
  else b=0x3c800000u;
  __shared__ volatile float completion[THREADS];
  if(threadIdx.x==0) { timing[blockIdx.x].sm=sm_value();timing[blockIdx.x].start=clock_value(); }
  __syncthreads();
  for(int k=0;k<iters;k++) {
    #pragma unroll
    for(int j=0;j<CHAINS;j++) {
      step<M>(d[j],a[j],b);
      if((k&255)==255) {
        #pragma unroll
        for(int i=0;i<4;i++)completed[j][i]+=unpack<M>(d[j],i);
        #pragma unroll
        for(int i=0;i<4;i++)d[j][i]=0;
      }
    }
  }
  float sum=0;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    #pragma unroll
    for(int i=0;i<4;i++)sum+=completed[j][i]+unpack<M>(d[j],i);
  }
  completion[threadIdx.x]=sum;__syncthreads();
  if(threadIdx.x==0) { timing[blockIdx.x].end=clock_value();timing[blockIdx.x].marker=0x51a7e00d; }
  const size_t base=(size_t(blockIdx.x)*THREADS+threadIdx.x)*CHAINS*4;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    #pragma unroll
    for(int i=0;i<4;i++)out[base+j*4+i]=completed[j][i]+unpack<M>(d[j],i);
  }
}
#endif
