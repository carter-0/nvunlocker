#include <cuda_runtime.h>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <dlfcn.h>
#define CU(x) do{auto e=(x);if(e!=cudaSuccess){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));exit(1);}}while(0)

__host__ __device__ uint32_t payload(uint32_t i){
    i^=i>>16;i*=0x7feb352du;i^=i>>15;i*=0x846ca68bu;return i^(i>>16);
}
__global__ void initialize(uint32_t* data,uint32_t words,uint32_t mask){
    for(uint32_t i=blockIdx.x*blockDim.x+threadIdx.x;i<words;i+=gridDim.x*blockDim.x)
        data[i]=(i&31)?payload(i):(((i>>5)*1664525u+1013904223u)&mask);
}
template<int Hint> __device__ uint32_t load(const uint32_t* p){
    uint32_t v;
    if constexpr(Hint==64)asm volatile("ld.global.cg.L2::64B.u32 %0,[%1];":"=r"(v):"l"(p):"memory");
    else if constexpr(Hint==128)asm volatile("ld.global.cg.L2::128B.u32 %0,[%1];":"=r"(v):"l"(p):"memory");
    else asm volatile("ld.global.cg.u32 %0,[%1];":"=r"(v):"l"(p):"memory");return v;
}
template<int Mode,int Hint=0> __global__ void walk(const uint32_t* data,uint32_t mask,uint32_t* out,uint64_t* cycles){
    uint32_t tid=blockIdx.x*blockDim.x+threadIdx.x,x=(tid*8191u)&mask,sum=0;
    uint64_t start=clock64();
    #pragma unroll 1
    for(unsigned j=0;j<512;j++){
        uint32_t base=x*32,next=load<Hint>(data+base);
        if constexpr(Mode>=1){
            uint32_t a=load<Hint>(data+base+8+(next&7));sum+=a;
            if constexpr(Mode==2){uint32_t b=load<Hint>(data+base+16+((a>>11)&7));sum+=b;sum+=load<Hint>(data+base+24+((b>>11)&7));}
        }
        x=next;
    }
    out[tid]=x^sum;cycles[tid]=clock64()-start;
}
uint32_t reference(unsigned tid,uint32_t mask,int mode){
    uint32_t x=(tid*8191u)&mask,sum=0;
    for(int j=0;j<512;j++){
        uint32_t base=x*32,next=(x*1664525u+1013904223u)&mask;
        if(mode>=1){uint32_t a=payload(base+8+(next&7));sum+=a;
            if(mode==2){uint32_t b=payload(base+16+((a>>11)&7));sum+=b;sum+=payload(base+24+((b>>11)&7));}}
        x=next;
    }
    return x^sum;
}
int main(){
    cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));if(prop.major!=12||prop.multiProcessorCount!=170)return 2;
    uint32_t* data;uint32_t* out;uint64_t* cycles;unsigned threads=170*128;
    CU(cudaMalloc(&data,512ull<<20));CU(cudaMalloc(&out,threads*4));CU(cudaMalloc(&cycles,threads*8));
    std::vector<uint32_t> outputs(threads);std::vector<uint64_t> ticks(threads);
    cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));
    char command[64];printf("READY\n");fflush(stdout);
    while(fgets(command,sizeof(command),stdin)){
        command[strcspn(command,"\r\n")]=0;if(!strcmp(command,"quit"))break;
        if(!strncmp(command,"rm",2)){
            auto control=reinterpret_cast<int(*)(unsigned)>(dlsym(RTLD_DEFAULT,"owned_vidmem_promotion"));
            unsigned value=!strcmp(command,"rm64")?1:!strcmp(command,"rm128")?2:0;
            if(!control)return 4;
            int status=control(value);printf("{\"owned_driver_control\":\"%s\",\"status\":%d}\n",command,status);fflush(stdout);
            if(status)return 5;
        }
        for(unsigned mib:{128u,512u}){
            uint32_t words=mib<<18,mask=(words>>5)-1;
            initialize<<<4096,256>>>(data,words,mask);CU(cudaDeviceSynchronize());
            for(int mode=0;mode<3;mode++){
                auto kernel=mode==0?walk<0>:mode==1?walk<1>:walk<2>;
                if(!strcmp(command,"hint64"))kernel=mode==0?walk<0,64>:mode==1?walk<1,64>:walk<2,64>;
                if(!strcmp(command,"hint128"))kernel=mode==0?walk<0,128>:mode==1?walk<1,128>:walk<2,128>;
                kernel<<<170,128>>>(data,mask,out,cycles);CU(cudaDeviceSynchronize());
                std::vector<float> times;
                for(int rep=0;rep<3;rep++){
                    CU(cudaEventRecord(begin));kernel<<<170,128>>>(data,mask,out,cycles);
                    CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));float ms;CU(cudaEventElapsedTime(&ms,begin,end));times.push_back(ms);
                }
                CU(cudaMemcpy(outputs.data(),out,threads*4,cudaMemcpyDeviceToHost));
                CU(cudaMemcpy(ticks.data(),cycles,threads*8,cudaMemcpyDeviceToHost));
                unsigned errors=0;uint64_t hash=1469598103934665603ull;
                for(unsigned i=0;i<threads;i++){errors+=outputs[i]!=reference(i,mask,mode);hash=(hash^outputs[i])*1099511628211ull;}
                std::sort(times.begin(),times.end());std::sort(ticks.begin(),ticks.end());
                printf("{\"state\":\"%s\",\"mib\":%u,\"sectors_per_node\":%d,\"ms\":%.6f,\"cycles_per_node\":%.3f,\"checked\":%u,\"errors\":%u,\"hash\":\"%016llx\"}\n",command,mib,mode==0?1:mode==1?2:4,times[1],double(ticks[threads/2])/512,threads,errors,(unsigned long long)hash);
                fflush(stdout);if(errors)return 3;
            }
        }
        printf("DONE\n");fflush(stdout);
    }
    CU(cudaFree(data));CU(cudaFree(out));CU(cudaFree(cycles));CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));CU(cudaDeviceReset());
}
