// FP8 unit-scale reproduction. Derived from crossgen precision/cycle harness.
// PTX operand forms: NVIDIA CUTLASS include/cute/arch/mma_sm120.hpp.
// Motivation: https://github.com/NVIDIA/cutlass/issues/3732.
// Only FP8 input semantics; this does not implement FP16/BF16 exact multiplication.
// Does not alter any GPU setting or driver state.
#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <limits>
#include <map>
#include <vector>
#include <cstring>

#define CU(x) do { cudaError_t err=(x); if(err!=cudaSuccess) { \
  fprintf(stderr,"CUDA line %d: %s\n",__LINE__,cudaGetErrorString(err)); exit(2); \
} } while(0)

enum Mode { HALF_ACC16=0, HALF_ACC32=1, BF16_ACC32=2, TF32_ACC32=3, FP8_PLAIN=4, FP8_UNIT=5, FP8_SCALE2=6 };
static constexpr int THREADS=128, CHAINS=8;
static const char *names[]={"f16_f16","f16_f32","bf16_f32","tf32_f32","fp8_f32_plain","fp8_f32_unit_scale","fp8_f32_scale2"};

template<Mode M> __device__ __forceinline__ void mma(unsigned (&d)[4],unsigned a,unsigned b) {
  if constexpr(M==HALF_ACC16) {
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f16.f16.f16.f16 "
      "{%0,%1}, {%2,%3,%4,%5}, {%6,%7}, {%0,%1};"
      : "+r"(d[0]), "+r"(d[1])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==HALF_ACC32) {
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32 "
      "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]), "+r"(d[1]), "+r"(d[2]), "+r"(d[3])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==BF16_ACC32) {
    asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.bf16.bf16.f32 "
      "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]), "+r"(d[1]), "+r"(d[2]), "+r"(d[3])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==TF32_ACC32) {
    asm volatile("mma.sync.aligned.m16n8k8.row.col.f32.tf32.tf32.f32 "
      "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]), "+r"(d[1]), "+r"(d[2]), "+r"(d[3])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else if constexpr(M==FP8_PLAIN) {
    asm volatile("mma.sync.aligned.kind::f8f6f4.m16n8k32.row.col.f32.e4m3.e4m3.f32 "
      "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
      : "+r"(d[0]), "+r"(d[1]), "+r"(d[2]), "+r"(d[3])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
  } else {
    unsigned sa=M==FP8_SCALE2 ? 0x80808080u : 0x7f7f7f7fu;
    unsigned sb=0x7f7f7f7fu;
    unsigned short selector=0;
    asm volatile("mma.sync.aligned.kind::mxf8f6f4.block_scale.scale_vec::1X.m16n8k32.row.col.f32.e4m3.e4m3.f32.ue8m0 "
      "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3}, {%10}, {%11,%12}, {%13}, {%14,%15};"
      : "+r"(d[0]), "+r"(d[1]), "+r"(d[2]), "+r"(d[3])
      : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b),
        "r"(sa),"h"(selector),"h"(selector),"r"(sb),"h"(selector),"h"(selector));
  }
}

template<Mode M> __device__ __forceinline__ float unpack(const unsigned (&d)[4],int i) {
  if constexpr(M==HALF_ACC16)
    return __half2float(__ushort_as_half((d[i/2] >> (16*(i&1))) & 0xffff));
  else return __uint_as_float(d[i]);
}

__device__ __forceinline__ unsigned long long cycles() {
  unsigned long long t; asm volatile("mov.u64 %0, %%clock64;" : "=l"(t) :: "memory"); return t;
}
__device__ __forceinline__ unsigned smid() {
  unsigned s; asm volatile("mov.u32 %0, %%smid;" : "=r"(s)); return s;
}
struct Timing { unsigned long long start,end; unsigned sm; };

template<Mode M> __global__ void throughput(float *out,Timing *timing,int iters) {
  unsigned d[CHAINS][4]={};
  float completed[CHAINS][4]={};
  unsigned a[CHAINS]; unsigned b;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    if constexpr(M==HALF_ACC16 || M==HALF_ACC32) a[j]=0x24002400u+j*0x04000400u;
    if constexpr(M==BF16_ACC32) a[j]=0x3c803c80u+j*0x00800080u;
    if constexpr(M==TF32_ACC32) a[j]=0x3c800000u+j*0x00800000u;
    if constexpr(M>=FP8_PLAIN) a[j]=0x08080808u+j*0x08080808u;
  }
  if constexpr(M==HALF_ACC16 || M==HALF_ACC32) b=0x24002400u;
  if constexpr(M==BF16_ACC32) b=0x3c803c80u;
  if constexpr(M==TF32_ACC32) b=0x3c800000u;
  if constexpr(M>=FP8_PLAIN) b=0x08080808u;
  __shared__ volatile float completion[THREADS];
  if(threadIdx.x==0) { timing[blockIdx.x].sm=smid(); timing[blockIdx.x].start=cycles(); }
  __syncthreads();
  for(int k=0;k<iters;k++) {
    #pragma unroll
    for(int j=0;j<CHAINS;j++) {
      mma<M>(d[j],a[j],b);
      // Keep all formats exact and finite. Consume each completed 256-MMA
      // segment before reset so ptxas cannot discard earlier dead segments.
      // Different a[] prevents chain CSE.
      if constexpr(M<FP8_PLAIN) if((k&255)==255) {
        #pragma unroll
        for(int i=0;i<4;i++) completed[j][i]+=unpack<M>(d[j],i);
        #pragma unroll
        for(int i=0;i<4;i++) d[j][i]=0;
      }
    }
  }
  // Depend on every result before the ending clock, avoiding pending-MMA timing.
  float sum=0;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    #pragma unroll
    for(int i=0;i<4;i++) sum+=completed[j][i]+unpack<M>(d[j],i);
  }
  completion[threadIdx.x]=sum;
  __syncthreads();
  if(threadIdx.x==0) timing[blockIdx.x].end=cycles();
  const size_t base=(size_t(blockIdx.x)*THREADS+threadIdx.x)*CHAINS*4;
  #pragma unroll
  for(int j=0;j<CHAINS;j++) {
    #pragma unroll
    for(int i=0;i<4;i++) out[base+j*4+i]=completed[j][i]+unpack<M>(d[j],i);
  }
}

// 1024 + 257 * 16 * (1/64)*(1/64) = 1025.00390625, exactly representable in F32.
// The same repeated instructions with F16 C/D lose every small increment.
// This catches accidental F16 accumulation, which the throughput values cannot.
template<Mode M> __global__ void precision_sentinel(float *out) {
  unsigned d[4];
  #pragma unroll
  for(int i=0;i<4;i++) d[i]=(M==HALF_ACC16 ? 0x64006400u : 0x44800000u);
  #pragma unroll 1
  for(int k=0;k<257;k++) mma<M>(d,0x24002400u,0x24002400u);
  #pragma unroll
  for(int i=0;i<4;i++) out[size_t(threadIdx.x)*4+i]=unpack<M>(d,i);
}

static void sentinel() {
  float *d; CU(cudaMalloc(&d,THREADS*4*sizeof(float)));
  std::vector<float> f32(THREADS*4),f16(THREADS*4);
  precision_sentinel<HALF_ACC32><<<1,THREADS>>>(d); CU(cudaGetLastError());
  CU(cudaMemcpy(f32.data(),d,f32.size()*sizeof(float),cudaMemcpyDeviceToHost));
  precision_sentinel<HALF_ACC16><<<1,THREADS>>>(d); CU(cudaGetLastError());
  CU(cudaMemcpy(f16.data(),d,f16.size()*sizeof(float),cudaMemcpyDeviceToHost));
  double err=0,separation=std::numeric_limits<double>::infinity();
  for(size_t i=0;i<f32.size();i++) {
    if(!std::isfinite(f32[i]) || !std::isfinite(f16[i])) { fprintf(stderr,"non-finite sentinel\n"); exit(3); }
    err=std::max(err,std::abs(double(f32[i])-1025.00390625));
    separation=std::min(separation,std::abs(double(f32[i])-f16[i]));
  }
  printf("{\"test\":\"precision_sentinel\",\"elements\":%zu,\"f32_expected\":1025.00390625,\"f32_observed\":%.9f,\"f16_observed\":%.9f,\"f32_max_abs_error\":%.9g,\"min_f16_separation\":%.9g}\n",f32.size(),f32[0],f16[0],err,separation);
  if(err!=0 || separation<0.5) { fprintf(stderr,"FP32 precision sentinel failed\n"); exit(4); }
  CU(cudaFree(d));
}

struct Result { float ms; double cycles_med,ops_per_sm_cycle; int used_sms,min_blocks,max_blocks; };

template<Mode M> Result run(int sms,int blocks_per_sm,int iters) {
  const int blocks=sms*blocks_per_sm;
  const size_t count=size_t(blocks)*THREADS*CHAINS*4;
  float *out; Timing *td;
  CU(cudaMalloc(&out,count*sizeof(float))); CU(cudaMalloc(&td,size_t(blocks)*sizeof(Timing)));
  cudaEvent_t begin,end; CU(cudaEventCreate(&begin)); CU(cudaEventCreate(&end));
  CU(cudaEventRecord(begin)); throughput<M><<<blocks,THREADS>>>(out,td,iters);
  CU(cudaGetLastError()); CU(cudaEventRecord(end)); CU(cudaEventSynchronize(end));
  float ms; CU(cudaEventElapsedTime(&ms,begin,end));
  std::vector<float> got(count); std::vector<Timing> times(blocks);
  CU(cudaMemcpy(got.data(),out,count*sizeof(float),cudaMemcpyDeviceToHost));
  CU(cudaMemcpy(times.data(),td,size_t(blocks)*sizeof(Timing),cudaMemcpyDeviceToHost));
  for(size_t i=0;i<count;i++) {
    int chain=(i/4)%CHAINS;
    double expected=double(iters)*double(1<<chain)/(M==TF32_ACC32 ? 512.0 : (M>=FP8_PLAIN ? 128.0 : 256.0));
    if constexpr(M==FP8_SCALE2) expected*=2;
    if(!std::isfinite(got[i]) || double(got[i])!=expected) {
      fprintf(stderr,"%s output mismatch at %zu: %.9g expected %.9g\n",names[M],i,got[i],expected); exit(5);
    }
  }
  struct Span { unsigned long long lo=~0ull,hi=0; int blocks=0; };
  std::map<unsigned,Span> span;
  std::vector<unsigned long long> elapsed;
  for(auto &t:times) {
    if(t.end<=t.start) { fprintf(stderr,"bad clock interval\n"); exit(6); }
    auto &s=span[t.sm]; s.lo=std::min(s.lo,t.start); s.hi=std::max(s.hi,t.end); s.blocks++;
    elapsed.push_back(t.end-t.start);
  }
  std::sort(elapsed.begin(),elapsed.end());
  unsigned long long total_span=0; int min_blocks=blocks,max_blocks=0;
  for(auto &entry:span) {
    const auto &s=entry.second; total_span+=s.hi-s.lo;
    min_blocks=std::min(min_blocks,s.blocks); max_blocks=std::max(max_blocks,s.blocks);
  }
  double ops=double(blocks)*(THREADS/32)*iters*CHAINS*(M==TF32_ACC32?2048:(M>=FP8_PLAIN?8192:4096));
  Result r={ms,double(elapsed[elapsed.size()/2]),ops/double(total_span),int(span.size()),min_blocks,max_blocks};
  printf("{\"test\":\"direct_sample\",\"mode\":\"%s\",\"blocks\":%d,\"iters\":%d,\"milliseconds\":%.6f,\"tflops_dense\":%.6f,\"median_block_cycles\":%.0f,\"observed_sm_span_flops_per_cycle\":%.6f,\"used_sms\":%d,\"min_blocks_per_used_sm\":%d,\"max_blocks_per_used_sm\":%d,\"checked_elements\":%zu}\n",names[M],blocks,iters,ms,ops/(ms*1e9),r.cycles_med,r.ops_per_sm_cycle,r.used_sms,min_blocks,max_blocks,count);
  CU(cudaEventDestroy(begin)); CU(cudaEventDestroy(end)); CU(cudaFree(out)); CU(cudaFree(td));
  return r;
}

template<Mode M> void resources() {
  cudaFuncAttributes a; int active; CU(cudaFuncGetAttributes(&a,throughput<M>));
  CU(cudaOccupancyMaxActiveBlocksPerMultiprocessor(&active,throughput<M>,THREADS,0));
  printf("{\"test\":\"kernel_resources\",\"mode\":\"%s\",\"registers_per_thread\":%d,\"static_shared_bytes\":%zu,\"max_active_blocks_per_sm\":%d}\n",names[M],a.numRegs,a.sharedSizeBytes,active);
}


__device__ unsigned random_step(unsigned &state) {
  state ^= state<<13; state ^= state>>17; state ^= state<<5; return state;
}
template<Mode M> __global__ void fp8_random_bits(unsigned *out, bool sentinel_mode) {
  unsigned index=blockIdx.x*blockDim.x+threadIdx.x;
  unsigned seed=0x9e3779b9u^(index*0x85ebca6bu+13u);
  unsigned a=random_step(seed)&0xfefefefeu;
  unsigned b=random_step(seed)&0xfefefefeu;
  unsigned d[4];
  #pragma unroll
  for(int i=0;i<4;i++) d[i]=__float_as_uint(float(int(random_step(seed)%2001u)-1000)/997.0f);
  if(sentinel_mode) {
    a=b=0x08080808u;
    #pragma unroll
    for(int i=0;i<4;i++) d[i]=__float_as_uint(1024.0f);
    #pragma unroll 1
    for(int k=0;k<257;k++) mma<M>(d,a,b);
  } else {
    #pragma unroll 1
    for(int k=0;k<17;k++) mma<M>(d,a,b);
  }
  #pragma unroll
  for(int i=0;i<4;i++) out[size_t(index)*4+i]=d[i];
}
static void fp8_semantic_checks() {
  constexpr int blocks=512;
  const size_t words=size_t(blocks)*THREADS*4;
  unsigned *d; CU(cudaMalloc(&d,words*sizeof(unsigned)));
  std::vector<unsigned> plain(words),unit(words),twice(words);
  for(int sentinel_mode=0;sentinel_mode<2;sentinel_mode++) {
    fp8_random_bits<FP8_PLAIN><<<blocks,THREADS>>>(d,sentinel_mode); CU(cudaGetLastError());
    CU(cudaMemcpy(plain.data(),d,words*sizeof(unsigned),cudaMemcpyDeviceToHost));
    fp8_random_bits<FP8_UNIT><<<blocks,THREADS>>>(d,sentinel_mode); CU(cudaGetLastError());
    CU(cudaMemcpy(unit.data(),d,words*sizeof(unsigned),cudaMemcpyDeviceToHost));
    fp8_random_bits<FP8_SCALE2><<<blocks,THREADS>>>(d,sentinel_mode); CU(cudaGetLastError());
    CU(cudaMemcpy(twice.data(),d,words*sizeof(unsigned),cudaMemcpyDeviceToHost));
    size_t mismatches=0,scale2_different=0; double max_sentinel_err=0;
    for(size_t i=0;i<words;i++) {
      mismatches+=plain[i]!=unit[i]; scale2_different+=plain[i]!=twice[i];
      float a,b; std::memcpy(&a,&plain[i],4); std::memcpy(&b,&twice[i],4);
      if(!std::isfinite(a)||!std::isfinite(b)) {fprintf(stderr,"unexpected nonfinite FP8 semantic output\n");exit(9);}
      if(sentinel_mode) {
        max_sentinel_err=std::max(max_sentinel_err,std::abs(double(a)-1026.0078125));
        max_sentinel_err=std::max(max_sentinel_err,std::abs(double(b)-1028.015625));
      }
    }
    printf("{\"test\":\"fp8_semantics\",\"case\":\"%s\",\"words_checked\":%zu,\"plain_vs_unit_bit_mismatches\":%zu,\"scale2_changed_words\":%zu,\"sentinel_max_abs_error\":%.9g}\n",sentinel_mode?"fp32_precision_sentinel":"random_finite_inputs",words,mismatches,scale2_different,max_sentinel_err);
    if(mismatches || scale2_different<words/2 || max_sentinel_err) {fprintf(stderr,"FP8 semantic check failed\n");exit(10);}
  }
  CU(cudaFree(d));
}

int main(int argc,char **argv) {
  // Optional: blocks/SM, iterations (must end in 255 mod 256), paired repetitions.
  int blocks_per_sm=argc>1?atoi(argv[1]):8;
  int iters=argc>2?atoi(argv[2]):8191;
  int repeats=argc>3?atoi(argv[3]):5;
  if(blocks_per_sm<1 || blocks_per_sm>64 || iters<255 || iters>1048575 || (iters&255)!=255 || repeats<1 || repeats>100) return 1;
  CU(cudaSetDevice(0)); cudaDeviceProp p; CU(cudaGetDeviceProperties(&p,0));
  int driver,runtime; CU(cudaDriverGetVersion(&driver)); CU(cudaRuntimeGetVersion(&runtime));
  printf("{\"test\":\"device\",\"name\":\"%s\",\"cc\":\"%d.%d\",\"sms\":%d,\"driver\":%d,\"runtime\":%d}\n",p.name,p.major,p.minor,p.multiProcessorCount,driver,runtime);
  if(p.major<8) { fprintf(stderr,"Requires sm_80 or later\n"); return 7; }
  if(p.major!=12 || p.minor!=0) { fprintf(stderr,"Requires sm_120\n"); return 8; }
  fp8_semantic_checks();
  resources<FP8_PLAIN>(); resources<FP8_UNIT>(); resources<FP8_SCALE2>();
  run<FP8_SCALE2>(p.multiProcessorCount,blocks_per_sm,255);
  run<FP8_PLAIN>(p.multiProcessorCount,blocks_per_sm,iters);
  run<FP8_UNIT>(p.multiProcessorCount,blocks_per_sm,iters);
  for(int rep=0;rep<repeats;rep++) {
    run<FP8_PLAIN>(p.multiProcessorCount,blocks_per_sm,iters);
    run<FP8_UNIT>(p.multiProcessorCount,blocks_per_sm,iters);
    run<FP8_UNIT>(p.multiProcessorCount,blocks_per_sm,iters);
    run<FP8_PLAIN>(p.multiProcessorCount,blocks_per_sm,iters);
  }
  return 0;
}
