#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cmath>
#include <map>
#include <vector>
#include <algorithm>
#define CK(x) do { auto e=(x); if(e!=cudaSuccess){fprintf(stderr,"%s:%d %s\n",__FILE__,__LINE__,cudaGetErrorString(e));exit(1);} } while(0)
struct Timing { unsigned long long begin,end; unsigned sm; };
constexpr int NACC=16, UNROLL=8;
template<int MODE> __global__ void run(unsigned long long* out, Timing* times, int loops) {
  const unsigned idx=blockIdx.x*blockDim.x+threadIdx.x;
  unsigned sm; asm volatile("mov.u32 %0, %%smid;":"=r"(sm));
  float f[NACC]; double d[NACC]; unsigned u[NACC];
  #pragma unroll
  for(int j=0;j<NACC;j++){f[j]=(idx&7)+j; d[j]=(idx&7)+j; u[j]=(idx&7)+j;}
  float fm=1.f, fb=float((idx&1)+1); double dm=1.,db=double((idx&1)+1);
  unsigned ia=1664525u,ib=1013904223u,pa=0x01010101u,pb=(idx&1)?0x02020202u:0x01010101u;
  if constexpr(MODE==4) {
    #pragma unroll
    for(int j=0;j<NACC;j++)u[j]=0x38003800u;
  }
  __syncthreads(); unsigned long long begin=clock64();
  for(int k=0;k<loops;k++) {
    #pragma unroll
    for(int rep=0;rep<UNROLL;rep++) {
      #pragma unroll
      for(int j=0;j<NACC;j++) {
        if constexpr(MODE==0)asm volatile("fma.rn.f32 %0,%0,%1,%2;":"+f"(f[j]):"f"(fm),"f"(fb));
        if constexpr(MODE==1)asm volatile("fma.rn.f64 %0,%0,%1,%2;":"+d"(d[j]):"d"(dm),"d"(db));
        if constexpr(MODE==2)asm volatile("mad.lo.u32 %0,%0,%1,%2;":"+r"(u[j]):"r"(ia),"r"(ib));
        if constexpr(MODE==3)asm volatile("dp4a.u32.u32 %0,%1,%2,%0;":"+r"(u[j]):"r"(pa),"r"(pb));
        if constexpr(MODE==4)asm volatile("fma.rn.f16x2 %0,%0,%1,%1;":"+r"(u[j]):"r"(pa=0x38003800u));
      }
    }
  }
  __syncthreads(); unsigned long long end=clock64();
  if(threadIdx.x==0)times[blockIdx.x]={begin,end,sm};
  #pragma unroll
  for(int j=0;j<NACC;j++) {
    if constexpr(MODE==0)out[size_t(idx)*NACC+j]=__float_as_uint(f[j]);
    else if constexpr(MODE==1)out[size_t(idx)*NACC+j]=__double_as_longlong(d[j]);
    else out[size_t(idx)*NACC+j]=u[j];
  }
}
template<int MODE> void measure(const cudaDeviceProp& p, int loops) {
  const char* names[]={"fp32_fma","fp64_fma","int32_mad","int8_dp4a","fp16x2_fma"};
  const int threads=128,blocks=p.multiProcessorCount*4;
  unsigned long long* out; Timing* t;
  CK(cudaMalloc(&out,size_t(blocks)*threads*NACC*sizeof(*out))); CK(cudaMalloc(&t,blocks*sizeof(*t)));
  std::vector<Timing> host(blocks); std::vector<unsigned long long> data(size_t(blocks)*threads*NACC);
  cudaEvent_t a,b;CK(cudaEventCreate(&a));CK(cudaEventCreate(&b));
  run<MODE><<<blocks,threads>>>(out,t,loops);CK(cudaDeviceSynchronize());
  std::vector<double> rates; std::vector<float> ms;
  for(int sample=0;sample<5;sample++) {
    CK(cudaEventRecord(a));run<MODE><<<blocks,threads>>>(out,t,loops);CK(cudaEventRecord(b));CK(cudaEventSynchronize(b));
    float elapsed;CK(cudaEventElapsedTime(&elapsed,a,b));ms.push_back(elapsed);
    CK(cudaMemcpy(host.data(),t,blocks*sizeof(*t),cudaMemcpyDeviceToHost));
    std::map<unsigned,std::pair<unsigned long long,unsigned long long>> spans;
    for(auto x:host){auto it=spans.find(x.sm);if(it==spans.end())spans[x.sm]={x.begin,x.end};else{it->second.first=std::min(it->second.first,x.begin);it->second.second=std::max(it->second.second,x.end);}}
    unsigned long long cycles=0;for(auto x:spans)cycles+=x.second.second-x.second.first;
    double instr=double(blocks)*threads*NACC*UNROLL*loops;
    rates.push_back(instr/cycles);
    printf("{\"kind\":\"sample\",\"mode\":\"%s\",\"sample\":%d,\"instructions_per_sm_cycle\":%.6f,\"ms\":%.6f,\"sms\":%zu}\n",names[MODE],sample,rates.back(),elapsed,spans.size());
  }
  CK(cudaMemcpy(data.data(),out,data.size()*sizeof(*out),cudaMemcpyDeviceToHost));
  unsigned errors=0; const int steps=loops*UNROLL;
  unsigned iexpect[8][NACC];
  for(int lane=0;lane<8;lane++)for(int j=0;j<NACC;j++){unsigned v=lane+j;for(int n=0;n<steps;n++)v=v*1664525u+1013904223u;iexpect[lane][j]=v;}
  for(size_t idx=0;idx<size_t(blocks)*threads;idx++)for(int j=0;j<NACC;j++) {
    unsigned long long expected;
    if constexpr(MODE==0){float v=float((idx&7)+j+steps*((idx&1)+1));expected=*reinterpret_cast<unsigned*>(&v);}
    if constexpr(MODE==1){double v=double((idx&7)+j+steps*((idx&1)+1));expected=*reinterpret_cast<unsigned long long*>(&v);}
    if constexpr(MODE==2)expected=iexpect[idx&7][j];
    if constexpr(MODE==3)expected=(idx&7)+j+steps*4*((idx&1)+1);
    if constexpr(MODE==4)expected=0x3c003c00u;
    if(data[idx*NACC+j]!=expected)errors++;
  }
  std::sort(rates.begin(),rates.end());std::sort(ms.begin(),ms.end());
  printf("{\"kind\":\"result\",\"mode\":\"%s\",\"instructions_per_sm_cycle\":%.6f,\"ms\":%.6f,\"checked_values\":%zu,\"errors\":%u}\n",names[MODE],rates[2],ms[2],data.size(),errors);fflush(stdout);
  CK(cudaFree(out));CK(cudaFree(t));CK(cudaEventDestroy(a));CK(cudaEventDestroy(b));if(errors)exit(2);
}
int main(int argc,char**argv){int loops=argc>1?atoi(argv[1]):1024; if(loops<1||loops>8192)return 1;cudaDeviceProp p;CK(cudaGetDeviceProperties(&p,0));measure<0>(p,loops);measure<1>(p,loops);measure<2>(p,loops);measure<3>(p,loops);measure<4>(p,loops);}
