// Read-only tensor-rate frontier. Sparse rates count dense-equivalent operations.
#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <vector>
#define CU(x) do { auto e=(x); if(e!=cudaSuccess){fprintf(stderr,"line %d: %s\n",__LINE__,cudaGetErrorString(e));exit(2);} }while(0)
enum Mode { H32, B32, SH32, SB32, I8, SI8, I4, SI4 };
constexpr int THREADS=128, CHAINS=4;
const char* names[]={"f16_f32","bf16_f32","sparse_f16_f32","sparse_bf16_f32","int8","sparse_int8","int4","sparse_int4"};
template<Mode M> __device__ __forceinline__ void step(unsigned(&d)[4],unsigned a,unsigned b){
#define OUT "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3])
#define AB "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b)
#define SPAB AB,"r"(b),"r"(b),"r"(0x44444444u)
#define DENSE(instr) asm volatile(instr " {%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};" : OUT : AB)
#define SPARSE(instr) asm volatile(instr " {%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9,%10,%11}, {%0,%1,%2,%3}, %12, 0;" : OUT : SPAB)
  if constexpr(M==H32) DENSE("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32");
  if constexpr(M==B32) DENSE("mma.sync.aligned.m16n8k16.row.col.f32.bf16.bf16.f32");
  if constexpr(M==SH32) SPARSE("mma.sp::ordered_metadata.sync.aligned.m16n8k32.row.col.f32.f16.f16.f32");
  if constexpr(M==SB32) SPARSE("mma.sp::ordered_metadata.sync.aligned.m16n8k32.row.col.f32.bf16.bf16.f32");
  if constexpr(M==I8) DENSE("mma.sync.aligned.m16n8k32.row.col.s32.s8.s8.s32");
  if constexpr(M==SI8) SPARSE("mma.sp::ordered_metadata.sync.aligned.m16n8k64.row.col.s32.s8.s8.s32");
  if constexpr(M==I4) DENSE("mma.sync.aligned.m16n8k64.row.col.s32.s4.s4.s32");
  if constexpr(M==SI4) SPARSE("mma.sp::ordered_metadata.sync.aligned.m16n8k128.row.col.s32.s4.s4.s32");
}
struct Timing { unsigned long long start,end; unsigned sm; };
__device__ unsigned long long cycles(){unsigned long long x;asm volatile("mov.u64 %0, %%clock64;":"=l"(x)::"memory");return x;}
__device__ unsigned smid(){unsigned x;asm volatile("mov.u32 %0, %%smid;":"=r"(x));return x;}
template<Mode M> __global__ void bench(unsigned*out,Timing*t,int iters){
  unsigned d[CHAINS][4]={},a[CHAINS],b;
  #pragma unroll
  for(int j=0;j<CHAINS;j++){
    if constexpr(M==H32||M==SH32)a[j]=0x24002400u+j*0x04000400u;
    if constexpr(M==B32||M==SB32)a[j]=0x3c803c80u+j*0x00800080u;
    if constexpr(M==I8||M==SI8)a[j]=0x01010101u*(j+1);
    if constexpr(M==I4||M==SI4)a[j]=0x11111111u*(j+1);
  }
  if constexpr(M==H32||M==SH32)b=0x24002400u;
  if constexpr(M==B32||M==SB32)b=0x3c803c80u;
  if constexpr(M==I8||M==SI8)b=0x01010101u;
  if constexpr(M==I4||M==SI4)b=0x11111111u;
  __shared__ volatile unsigned done[THREADS];
  if(threadIdx.x==0){t[blockIdx.x].sm=smid();t[blockIdx.x].start=cycles();}
  __syncthreads();
  #pragma unroll 32
  for(int k=0;k<iters;k++){
    #pragma unroll
    for(int j=0;j<CHAINS;j++)step<M>(d[j],a[j],b);
  }
  unsigned sum=0;
  #pragma unroll
  for(int j=0;j<CHAINS;j++){
    #pragma unroll
    for(int i=0;i<4;i++)sum+=d[j][i];
  }
  done[threadIdx.x]=sum;__syncthreads();
  if(threadIdx.x==0)t[blockIdx.x].end=cycles();
  size_t base=(size_t(blockIdx.x)*THREADS+threadIdx.x)*CHAINS*4;
  #pragma unroll
  for(int j=0;j<CHAINS;j++){
    #pragma unroll
    for(int i=0;i<4;i++)out[base+4*j+i]=d[j][i];
  }
}
template<Mode M> void run(int sms,int iters){
  int blocks=sms*4;
  size_t count=size_t(blocks)*THREADS*CHAINS*4;
  unsigned*out;Timing*t;CU(cudaMalloc(&out,count*4));CU(cudaMalloc(&t,blocks*sizeof(Timing)));
  cudaEvent_t start,end;CU(cudaEventCreate(&start));CU(cudaEventCreate(&end));
  std::vector<unsigned> got(count);std::vector<Timing> times(blocks);
  for(int rep=0;rep<4;rep++){
    CU(cudaEventRecord(start));bench<M><<<blocks,THREADS>>>(out,t,iters);CU(cudaGetLastError());CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));
    float ms;CU(cudaEventElapsedTime(&ms,start,end));
    CU(cudaMemcpy(got.data(),out,count*4,cudaMemcpyDeviceToHost));CU(cudaMemcpy(times.data(),t,blocks*sizeof(Timing),cudaMemcpyDeviceToHost));
    for(size_t i=0;i<count;i++){
      int j=(i/4)%CHAINS;double expected,actual;
      if constexpr(M<=SB32){expected=double(iters)*(1<<j)/256.;float f;memcpy(&f,&got[i],4);actual=f;}
      else {expected=double(iters)*(j+1)*(M==I8||M==SI8?32:64);actual=int(got[i]);}
      if(actual!=expected){fprintf(stderr,"%s mismatch %zu %.9g != %.9g\n",names[M],i,actual,expected);exit(3);}
    }
    struct Span{unsigned long long lo=~0ull,hi=0;};std::map<unsigned,Span> spans;
    for(auto v:times){auto&s=spans[v.sm];s.lo=std::min(s.lo,v.start);s.hi=std::max(s.hi,v.end);}
    unsigned long long sum=0;for(auto entry:spans)sum+=entry.second.hi-entry.second.lo;
    constexpr bool sparse=(M==SH32||M==SB32||M==SI8||M==SI4);
    int k=M<=SB32?16:(M==I8||M==SI8?32:64);
    double ops=double(blocks)*(THREADS/32)*CHAINS*iters*2*16*8*k*(sparse?2:1);
    printf("{\"mode\":\"%s\",\"rep\":%d,\"sparse_dense_equivalent\":%s,\"ms\":%.6f,\"tops\":%.3f,\"ops_per_sm_cycle\":%.3f,\"sms\":%zu,\"checked\":%zu}\n",names[M],rep,sparse?"true":"false",ms,ops/(ms*1e9),ops/double(sum),spans.size(),count);fflush(stdout);
  }
  CU(cudaEventDestroy(start));CU(cudaEventDestroy(end));CU(cudaFree(out));CU(cudaFree(t));
}
int main(int argc,char**argv){
  int iters=argc>1?atoi(argv[1]):8192;if(iters<32||iters>32768||iters%32)return 1;
  cudaDeviceProp p;CU(cudaGetDeviceProperties(&p,0));printf("{\"device\":\"%s\",\"sms\":%d}\n",p.name,p.multiProcessorCount);
  run<H32>(p.multiProcessorCount,iters);run<B32>(p.multiProcessorCount,iters);
  run<SH32>(p.multiProcessorCount,iters);run<SB32>(p.multiProcessorCount,iters);
  run<I8>(p.multiProcessorCount,iters);run<SI8>(p.multiProcessorCount,iters);
  run<I4>(p.multiProcessorCount,iters);run<SI4>(p.multiProcessorCount,iters);
}
