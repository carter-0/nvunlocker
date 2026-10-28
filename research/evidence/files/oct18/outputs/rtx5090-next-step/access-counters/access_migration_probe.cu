#include <cuda_runtime.h>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <chrono>
#include <unistd.h>
#ifdef COUNTER_TOOLS
#include "access_counter_tools.hpp"
#endif

#define CK(x) do {auto e=(x); if(e){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));return 1;}}while(0)
static constexpr size_t TOTAL = size_t(1)<<30;
static constexpr size_t HOT = size_t(512)<<20;
static constexpr int PASSES = 4;
__host__ __device__ uint32_t pattern(size_t i) {
    return (uint32_t(i) * 747796405u + 2891336453u) ^ uint32_t(i >> 11);
}
__global__ void read_hot(const uint32_t *input, size_t words, unsigned long long *output) {
    unsigned long long sum=0;
    for(int pass=0;pass<PASSES;pass++)
        for(size_t i=blockIdx.x*blockDim.x+threadIdx.x;i<words;i+=size_t(gridDim.x)*blockDim.x) {
            uint32_t x;
            asm volatile("ld.global.cg.u32 %0, [%1];" : "=r"(x) : "l"(input+i) : "memory");
            sum+=x;
        }
    __shared__ unsigned long long sums[128];
    sums[threadIdx.x]=sum;
    __syncthreads();
    for(int d=64;d;d>>=1){if(threadIdx.x<d)sums[threadIdx.x]+=sums[threadIdx.x+d];__syncthreads();}
    if(!threadIdx.x)output[blockIdx.x]=sums[0];
}
int main(int argc,char**argv) {
    uint32_t *input=nullptr;
    unsigned long long *output=nullptr, host[680];
    cudaDeviceProp prop{};
    CK(cudaGetDeviceProperties(&prop,0));
    if(prop.major!=12||prop.minor!=0||prop.multiProcessorCount!=170)return 2;
    CK(cudaMallocManaged(&input,TOTAL));
    CK(cudaMalloc(&output,sizeof(host)));
    unsigned long long expected[2]={0,0};
    for(size_t i=0;i<TOTAL/sizeof(*input);i++){auto x=pattern(i);input[i]=x;expected[i/(HOT/4)]+=x;}
    expected[0]*=PASSES;expected[1]*=PASSES;
    CK(cudaMemAdvise(input,TOTAL,cudaMemAdviseSetAccessedBy,0));
    bool prefetch=argc>1&&!strcmp(argv[1],"prefetch");
#ifdef COUNTER_TOOLS
    CounterTools tools;
    bool adaptive=argc>1&&(!strcmp(argv[1],"adaptive")||!strcmp(argv[1],"adaptive-shift"));
    bool shift=argc>1&&strstr(argv[1],"shift");
    if(!tools.start())return 4;
#endif
    if(prefetch){CK(cudaMemPrefetchAsync(input,HOT,0));CK(cudaDeviceSynchronize());}
    cudaEvent_t start,end;CK(cudaEventCreate(&start));CK(cudaEventCreate(&end));
    size_t free_mem,total_mem;
    CK(cudaMemGetInfo(&free_mem,&total_mem));
    printf("{\"phase\":\"initial\",\"pid\":%d,\"prefetch\":%s,\"free_bytes\":%zu}\n",getpid(),prefetch?"true":"false",free_mem);fflush(stdout);
    auto phase_begin=std::chrono::steady_clock::now();
    for(int round=0;round<8;round++){
        size_t half=0;
#ifdef COUNTER_TOOLS
        if(shift&&round>=4)half=1;
#endif
        CK(cudaEventRecord(start));
        read_hot<<<680,128>>>(input+half*(HOT/4),HOT/4,output);
        CK(cudaGetLastError());CK(cudaEventRecord(end));CK(cudaEventSynchronize(end));
        float ms;CK(cudaEventElapsedTime(&ms,start,end));
        CK(cudaMemcpy(host,output,sizeof(host),cudaMemcpyDeviceToHost));
        unsigned long long actual=0;for(auto x:host)actual+=x;
        CK(cudaMemGetInfo(&free_mem,&total_mem));
        printf("{\"round\":%d,\"half\":%zu,\"ms\":%.6f,\"GBps\":%.3f,\"free_bytes\":%zu,\"checksum\":%llu,\"correct\":%s}\n",round,half,ms,double(HOT)*PASSES/1e6/ms,free_mem,actual,actual==expected[half]?"true":"false");fflush(stdout);
        if(actual!=expected[half])return 3;
#ifdef COUNTER_TOOLS
        auto regions=tools.drain(uint64_t(input),TOTAL,round);
        if(adaptive&&!regions.empty()){
            auto begin=std::chrono::steady_clock::now();
            size_t bytes=0;
            for(size_t i=0;i<regions.size();){
                size_t j=i+1;while(j<regions.size()&&regions[j]==regions[j-1]+(1u<<21))++j;
                size_t size=(j-i)*(1u<<21);bytes+=size;
                CK(cudaMemPrefetchAsync((void*)regions[i],size,0));i=j;
            }
            CK(cudaDeviceSynchronize());
            double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count();
            printf("{\"round\":%d,\"counter_guided_prefetch_bytes\":%zu,\"policy_ms\":%.6f}\n",round,bytes,ms);fflush(stdout);
        }
#endif
    }
    double phase_ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-phase_begin).count();
    printf("{\"timed_work_phase_ms\":%.6f}\n",phase_ms);fflush(stdout);
    CK(cudaEventDestroy(start));CK(cudaEventDestroy(end));
#ifdef COUNTER_TOOLS
    tools.stop();
#endif
    CK(cudaFree(output));CK(cudaFree(input));
#ifdef COUNTER_TOOLS
    if(!tools.total_own_events)return 5;
#endif
    return 0;
}
