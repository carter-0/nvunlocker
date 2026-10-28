#include <cuda_runtime.h>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <dlfcn.h>

#define CU(x) do { cudaError_t e=(x); if(e!=cudaSuccess){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));exit(1);} } while(0)

__global__ void chase(const uint32_t* data, uint32_t mask, uint32_t seed,
                      uint32_t* out, uint64_t* cycles) {
    uint32_t tid=blockIdx.x*blockDim.x+threadIdx.x;
    for(unsigned phase=0;phase<2;phase++){
        uint32_t x=(tid*8191u+seed)&mask;
        uint64_t start=clock64();
        #pragma unroll 1
        for(int j=0;j<2047;j++) {
            uint32_t v;
            asm volatile("ld.global.cg.u32 %0,[%1];" : "=r"(v) : "l"(data+x) : "memory");
            x=v;
        }
        cycles[tid*2+phase]=clock64()-start;out[tid*2+phase]=x;
    }
}

static uint32_t expected(uint32_t x,uint32_t mask,uint32_t add) {
    uint32_t a=1664525u,c=add,acc_a=1,acc_c=0,n=2047;
    while(n){if(n&1){acc_c=acc_c*a+c;acc_a*=a;}c=c*(a+1);a*=a;n>>=1;}
    return (acc_a*x+acc_c)&mask;
}

int main(){
    CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));
    if(prop.major!=12||prop.multiProcessorCount!=170) return 2;
    const char* state=getenv("PROBE_STATE"); if(!state)state="current";
    printf("{\"state\":\"%s\",\"gpu\":\"%s\",\"l2_bytes\":%d}\n",state,prop.name,prop.l2CacheSize);
    unsigned nthreads=170*32;
    uint32_t* out; uint64_t* cycles;
    CU(cudaMalloc(&out,nthreads*2*4));CU(cudaMalloc(&cycles,nthreads*2*8));
    cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));
    auto arm=(void(*)(int))dlsym(RTLD_DEFAULT,"owned_host_arm");
    auto invalidate=(int(*)())dlsym(RTLD_DEFAULT,"owned_host_invalidate");
    if(getenv("HOST_CACHE_ENABLE")&&!invalidate)return 5;
    for(unsigned bytes_requested: {65536u,1048576u,16777216u}){
        size_t bytes=bytes_requested;uint32_t mask=bytes/4-1;
        uint32_t *host,*gpu_host,*vram;
        if(arm)arm(1);
        CU(cudaHostAlloc(&host,bytes,cudaHostAllocMapped));
        CU(cudaHostGetDevicePointer(&gpu_host,host,0));
        if(arm)arm(0);
        auto pte=(int(*)(uint64_t))dlsym(RTLD_DEFAULT,"owned_host_pte");
        CU(cudaDeviceSynchronize());
        CU(cudaMalloc(&vram,bytes));
        for(unsigned round=0;round<2;round++){
            uint32_t add=1013904223u+round*2;
            for(uint32_t i=0;i<=mask;i++)host[i]=(i*1664525u+add)&mask;
            CU(cudaCtxResetPersistingL2Cache());
            if(invalidate && invalidate()!=0)return 6;
            CU(cudaMemcpy(vram,host,bytes,cudaMemcpyHostToDevice));
            for(unsigned blocks: {1u,170u})for(unsigned memory=0;memory<2;memory++){
                auto ptr=memory?gpu_host:vram;
                unsigned seed=round*47u,nt=blocks*32;
                chase<<<blocks,32>>>(ptr,mask,seed,out,cycles);CU(cudaDeviceSynchronize());
                std::vector<float> ms;std::vector<uint32_t> result(nt*2);std::vector<uint64_t> ticks(nt*2);
                for(int rep=0;rep<3;rep++){
                    CU(cudaEventRecord(begin));chase<<<blocks,32>>>(ptr,mask,seed,out,cycles);
                    CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));float t;
                    CU(cudaEventElapsedTime(&t,begin,end));ms.push_back(t);
                }
                CU(cudaMemcpy(result.data(),out,nt*2*4,cudaMemcpyDeviceToHost));
                CU(cudaMemcpy(ticks.data(),cycles,nt*2*8,cudaMemcpyDeviceToHost));
                unsigned errors=0;for(unsigned t=0;t<nt;t++)for(unsigned phase=0;phase<2;phase++)errors+=result[t*2+phase]!=expected((t*8191u+seed)&mask,mask,add);
                std::vector<uint64_t> warm,cold;for(unsigned t=0;t<nt;t++){cold.push_back(ticks[t*2]);warm.push_back(ticks[t*2+1]);}
                std::sort(cold.begin(),cold.end());std::sort(warm.begin(),warm.end());
                std::sort(ms.begin(),ms.end());std::sort(ticks.begin(),ticks.end());
                printf("{\"state\":\"%s\",\"memory\":\"%s\",\"bytes\":%u,\"blocks\":%u,\"round\":%u,\"ms\":%.6f,\"first_cycles_per_load\":%.3f,\"repeat_cycles_per_load\":%.3f,\"checked\":%u,\"errors\":%u}\n",
                    state,memory?"mapped_host":"vram",bytes_requested,blocks,round,ms[1],double(cold[nt/2])/2047,double(warm[nt/2])/2047,nt*2,errors);
                fflush(stdout);if(errors)return 3;
            }
        }
        CU(cudaCtxResetPersistingL2Cache());
            if(invalidate && invalidate()!=0)return 6;
        CU(cudaFree(vram));CU(cudaFreeHost(host));
    }
    CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));CU(cudaFree(out));CU(cudaFree(cycles));
}
