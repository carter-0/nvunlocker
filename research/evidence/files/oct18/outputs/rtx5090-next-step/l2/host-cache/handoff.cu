#include <cuda_runtime.h>
#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <dlfcn.h>
#define CU(x) do { auto e=(x); if(e!=cudaSuccess){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));exit(1);} } while(0)
__global__ void chase(const uint32_t* data,uint32_t mask,uint32_t seed,uint32_t* out,uint64_t* ticks){
    unsigned t=blockIdx.x*blockDim.x+threadIdx.x,x=(t*8191u+seed)&mask;
    uint64_t policy;asm volatile("createpolicy.fractional.L2::evict_last.b64 %0, 1.0;":"=l"(policy));
    uint64_t start=clock64();
    #pragma unroll 1
    for(int i=0;i<2047;i++){asm volatile("ld.global.cg.L2::cache_hint.u32 %0,[%1],%2;":"=r"(x):"l"(data+x),"l"(policy):"memory");x&=mask;}
    ticks[t]=clock64()-start;out[t]=x;
}
__global__ void fill_host(uint32_t* data,unsigned n,uint32_t salt){
    unsigned i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i<n){uint32_t v=(i*747796405u+salt)^0xa5c39e17u;
        asm volatile("st.global.cg.u32 [%0],%1;"::"l"(data+i),"r"(v):"memory");}
}
static uint32_t expected(uint32_t x,uint32_t mask,uint32_t add){
    uint32_t a=1664525u,c=add,aa=1,cc=0,k=2047;
    while(k){if(k&1){cc=cc*a+c;aa*=a;}c=c*(a+1);a*=a;k>>=1;}
    return (aa*x+cc)&mask;
}
int main(){
    CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));
    if(prop.major!=12||prop.multiProcessorCount!=170)return 2;
    auto arm=(void(*)(int))dlsym(RTLD_DEFAULT,"owned_host_arm");
    auto invalidate=(int(*)())dlsym(RTLD_DEFAULT,"owned_host_invalidate");
    auto writeback=(int(*)())dlsym(RTLD_DEFAULT,"owned_host_writeback");
    if(!arm||!invalidate||!writeback)return 5;
    const bool reset=true; // Required: omitting the tag reset failed a data handoff.
    const unsigned nt=170*32;
    uint32_t* out;uint64_t* ticks;CU(cudaMalloc(&out,nt*4));CU(cudaMalloc(&ticks,nt*8));
    std::vector<uint32_t> result(nt);std::vector<uint64_t> times(nt);
    for(unsigned bytes:{4096u,131072u,1048576u}){
        unsigned n=bytes/4,mask=n-1;uint32_t *host,*gpu;
        arm(1);CU(cudaHostAlloc(&host,bytes,cudaHostAllocMapped));CU(cudaHostGetDevicePointer(&gpu,host,0));arm(0);
        for(unsigned round=0;round<4;round++){
            CU(cudaDeviceSynchronize());
            if(reset){CU(cudaCtxResetPersistingL2Cache());CU(cudaDeviceSynchronize());}
            if(writeback()!=0)return 6;
            unsigned add=1013904223u+round*2,seed=47*round;
            for(unsigned i=0;i<n;i++)host[i]=(1664525u*i+add)&mask;
            std::atomic_thread_fence(std::memory_order_seq_cst);
            if(invalidate()!=0)return 6;
            chase<<<170,32>>>(gpu,mask,seed,out,ticks);CU(cudaDeviceSynchronize());
            CU(cudaMemcpy(result.data(),out,nt*4,cudaMemcpyDeviceToHost));
            CU(cudaMemcpy(times.data(),ticks,nt*8,cudaMemcpyDeviceToHost));
            unsigned read_errors=0;
            for(unsigned t=0;t<nt;t++)read_errors+=result[t]!=expected((t*8191u+seed)&mask,mask,add);
            unsigned salt=0x17885491u+round*0x102479u;
            fill_host<<<(n+255)/256,256>>>(gpu,n,salt);CU(cudaDeviceSynchronize());
            if(reset){CU(cudaCtxResetPersistingL2Cache());CU(cudaDeviceSynchronize());}
            if(writeback()!=0)return 6;
            std::atomic_thread_fence(std::memory_order_seq_cst);
            unsigned write_errors=0;
            for(unsigned i=0;i<n;i++)write_errors+=host[i]!=((i*747796405u+salt)^0xa5c39e17u);
            std::sort(times.begin(),times.end());
            printf("{\"cached\":%d,\"reset_tags\":%d,\"bytes\":%u,\"round\":%u,\"cycles_per_load\":%.3f,\"gpu_read_checked\":%u,\"gpu_read_errors\":%u,\"cpu_read_checked\":%u,\"cpu_read_errors\":%u}\n",getenv("HOST_CACHE_ENABLE")!=nullptr,reset,bytes,round,double(times[nt/2])/2047,nt,read_errors,n,write_errors);fflush(stdout);
            if(read_errors||write_errors)return 3;
        }
        CU(cudaFreeHost(host));
    }
    CU(cudaFree(out));CU(cudaFree(ticks));
}
