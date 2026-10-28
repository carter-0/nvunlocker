#include <cuda_runtime.h>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

#define CU(x) do { cudaError_t e=(x); if(e!=cudaSuccess){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));exit(1);} } while(0)
constexpr uint32_t A=1664521, B=1013904223;
__global__ void chase(const uint32_t* data,uint32_t count,uint32_t seed,uint32_t* out,uint64_t* cycles){
    unsigned tid=blockIdx.x*blockDim.x+threadIdx.x;
    uint32_t x=(uint64_t(tid)*8191+seed)%count;
    uint64_t start=clock64();
    #pragma unroll 1
    for(int j=0;j<2048;j++){
        uint32_t v;asm volatile("ld.global.cg.u32 %0,[%1];":"=r"(v):"l"(data+x):"memory");x=v;
    }
    cycles[tid]=clock64()-start;out[tid]=x;
}
__global__ void pollute(const uint32_t* p,size_t n,uint32_t* out){
    unsigned tid=blockIdx.x*blockDim.x+threadIdx.x;uint32_t sum=0;
    for(size_t i=tid;i<n;i+=size_t(gridDim.x)*blockDim.x){
        uint32_t v;asm volatile("ld.global.cg.u32 %0,[%1];":"=r"(v):"l"(p+i):"memory");sum+=v;
    }
    out[tid]=sum;
}
static uint32_t expected(uint32_t x,uint32_t n){
    uint64_t a=A%n,b=B%n;
    for(int j=0;j<11;j++){b=b*(a+1)%n;a=a*a%n;}
    return (a*x+b)%n;
}
int main(){
    CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));
    if(prop.major!=12||prop.multiProcessorCount!=170)return 2;
    size_t original;CU(cudaDeviceGetLimit(&original,cudaLimitPersistingL2CacheSize));
    CU(cudaDeviceSetLimit(cudaLimitPersistingL2CacheSize,60ull<<20));
    cudaStream_t stream;CU(cudaStreamCreate(&stream));
    uint32_t *data,*junk,*out,*trash;uint64_t* cycles;
    CU(cudaMalloc(&data,96ull<<20));CU(cudaMalloc(&junk,256ull<<20));
    CU(cudaMalloc(&out,5440*4));CU(cudaMalloc(&cycles,5440*8));CU(cudaMalloc(&trash,4096*256*4));
    CU(cudaMemset(junk,0x37,256ull<<20));
    std::vector<uint32_t> host(24ull<<20),result(5440);std::vector<uint64_t> ticks(5440);
    std::vector<unsigned> sizes={16u,64u,80u};
    if(getenv("PERSIST_EXTENDED")){sizes.push_back(88u);sizes.push_back(96u);}
    cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));
    printf("READY\n");fflush(stdout);
    char command[80];
    while(fgets(command,sizeof(command),stdin)){
        command[strcspn(command,"\r\n")]=0;if(!strcmp(command,"quit"))break;
        for(unsigned mib: sizes){
            uint32_t n=mib<<18;
            for(uint32_t i=0;i<n;i++)host[i]=(uint64_t(i)*A+B)%n;
            CU(cudaMemcpyAsync(data,host.data(),size_t(n)*4,cudaMemcpyHostToDevice,stream));
            cudaStreamAttrValue attr{};
            attr.accessPolicyWindow.base_ptr=data;attr.accessPolicyWindow.num_bytes=size_t(n)*4;
            attr.accessPolicyWindow.hitRatio=1;attr.accessPolicyWindow.hitProp=cudaAccessPropertyPersisting;
            attr.accessPolicyWindow.missProp=cudaAccessPropertyNormal;
            CU(cudaStreamSetAttribute(stream,cudaStreamAttributeAccessPolicyWindow,&attr));
            CU(cudaCtxResetPersistingL2Cache());
            chase<<<170,32,0,stream>>>(data,n,0,out,cycles);CU(cudaStreamSynchronize(stream));
            std::vector<float> times;std::vector<double> tick_times;unsigned errors=0;
            for(unsigned rep=0;rep<7;rep++){
                pollute<<<4096,256,0,stream>>>(junk,(256ull<<20)/4,trash);
                CU(cudaEventRecord(begin,stream));chase<<<170,32,0,stream>>>(data,n,rep*47,out,cycles);
                CU(cudaEventRecord(end,stream));CU(cudaEventSynchronize(end));
                float ms;CU(cudaEventElapsedTime(&ms,begin,end));
                CU(cudaMemcpy(result.data(),out,5440*4,cudaMemcpyDeviceToHost));
                CU(cudaMemcpy(ticks.data(),cycles,5440*8,cudaMemcpyDeviceToHost));
                for(unsigned t=0;t<5440;t++)errors+=result[t]!=expected((uint64_t(t)*8191+rep*47)%n,n);
                std::sort(ticks.begin(),ticks.end());
                if(rep>=2){times.push_back(ms);tick_times.push_back(double(ticks[2720])/2048);}
            }
            std::sort(times.begin(),times.end());std::sort(tick_times.begin(),tick_times.end());
            printf("{\"state\":\"%s\",\"target_mib\":%u,\"ms\":%.6f,\"cycles_per_load\":%.3f,\"checked\":%u,\"errors\":%u}\n",command,mib,times[2],tick_times[2],5440*7,errors);
            fflush(stdout);if(errors)return 3;
        }
        CU(cudaStreamSynchronize(stream));printf("DONE\n");fflush(stdout);
    }
    CU(cudaDeviceSetLimit(cudaLimitPersistingL2CacheSize,original));
    CU(cudaCtxResetPersistingL2Cache());CU(cudaStreamDestroy(stream));
    CU(cudaFree(data));CU(cudaFree(junk));CU(cudaFree(out));CU(cudaFree(cycles));CU(cudaFree(trash));
    CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));CU(cudaDeviceReset());
}
