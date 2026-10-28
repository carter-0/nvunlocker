#include <cuda_runtime.h>
#include <cooperative_groups.h>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#define CK(x) do{auto e=(x);if(e){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));return 1;}}while(0)
__host__ __device__ uint32_t value(uint32_t i){return (i*747796405u+2891336453u)^(i>>3);}
__global__ void init(uint32_t* p,unsigned n){for(unsigned i=blockIdx.x*blockDim.x+threadIdx.x;i<n;i+=gridDim.x*blockDim.x)p[i]=value(i);}
__device__ unsigned wait_bar(unsigned bar,unsigned phase){
    unsigned done;auto start=clock64();
    do{asm volatile("{.reg .pred p; mbarrier.try_wait.parity.shared::cta.b64 p,[%1],%2; selp.u32 %0,1,0,p;}":"=r"(done):"r"(bar),"r"(phase):"memory");}
    while(!done&&clock64()-start<20000000ull);
    return done;
}
template<int MODE> __global__ void bench(const uint32_t* input,unsigned input_words,
    uint32_t* output,unsigned long long* sums,unsigned* errors,int words,int iters,int clusters){
    extern __shared__ __align__(16) uint32_t tile[];
    __shared__ __align__(8) unsigned long long barrier;
    auto c=cooperative_groups::this_cluster();unsigned rank=c.block_rank(), n=c.num_blocks();
    unsigned cluster=blockIdx.x/n, dst=unsigned(__cvta_generic_to_shared(tile));
    unsigned bar=unsigned(__cvta_generic_to_shared(&barrier));
    if(threadIdx.x==0)asm volatile("mbarrier.init.shared::cta.b64 [%0],1;"::"r"(bar):"memory");
    __syncthreads();asm volatile("fence.proxy.async.shared::cta;":::"memory");c.sync();
    unsigned long long sum=0;
    for(int k=0;k<iters;k++){
        unsigned offset=((k*clusters+cluster)%(input_words/words))*words;
        if(threadIdx.x==0)asm volatile("mbarrier.arrive.expect_tx.shared::cta.b64 _,[%0],%1;"::"r"(bar),"r"(words*4):"memory");
        c.sync();
        if(threadIdx.x==0){
            if(MODE==0||rank==0){
                if(MODE==1){
                    uint16_t mask=(1u<<n)-1;
                    asm volatile("cp.async.bulk.shared::cluster.global.mbarrier::complete_tx::bytes.multicast::cluster [%0],[%1],%2,[%3],%4;"::"r"(dst),"l"(input+offset),"r"(words*4),"r"(bar),"h"(mask):"memory");
                }else{
                    asm volatile("cp.async.bulk.shared::cta.global.mbarrier::complete_tx::bytes [%0],[%1],%2,[%3];"::"r"(dst),"l"(input+offset),"r"(words*4),"r"(bar):"memory");
                }
            }
            if(MODE==2&&rank==0){
                if(!wait_bar(bar,k&1))atomicAdd(errors,1);
                asm volatile("fence.proxy.async.shared::cta;":::"memory");
                for(unsigned target=1;target<n;target++){
                    unsigned td=unsigned(__cvta_generic_to_shared(c.map_shared_rank(tile,target)));
                    unsigned tb=unsigned(__cvta_generic_to_shared(c.map_shared_rank(&barrier,target)));
                    asm volatile("cp.async.bulk.shared::cluster.shared::cta.mbarrier::complete_tx::bytes [%0],[%1],%2,[%3];"::"r"(td),"r"(dst),"r"(words*4),"r"(tb):"memory");
                }
            }
            if(!wait_bar(bar,k&1))atomicAdd(errors,1);
            sum+=tile[0];
        }
        c.sync();
    }
    for(int i=threadIdx.x;i<words;i+=blockDim.x)output[blockIdx.x*words+i]=tile[i];
    if(threadIdx.x==0)sums[blockIdx.x]=sum;
    c.sync();
}
int main(int argc,char**argv){
    int n=argc>1?atoi(argv[1]):2, kib=argc>2?atoi(argv[2]):16;
    if((n!=2&&n!=4&&n!=8)||(kib!=16&&kib!=64))return 2;
    cudaDeviceProp p{};CK(cudaGetDeviceProperties(&p,0));if(p.major!=12||p.minor||p.multiProcessorCount!=170)return 3;
    const unsigned input_words=256u*1024*1024/4;int words=kib*256,clusters=160/n,iters=128,blocks=n*clusters;
    uint32_t *in,*out;unsigned *err;unsigned long long* sums;
    CK(cudaMalloc(&in,input_words*4));CK(cudaMalloc(&out,blocks*words*4));CK(cudaMalloc(&err,4));CK(cudaMalloc(&sums,blocks*8));
    init<<<512,256>>>(in,input_words);CK(cudaGetLastError());CK(cudaDeviceSynchronize());
    CK(cudaFuncSetAttribute(bench<0>,cudaFuncAttributeMaxDynamicSharedMemorySize,kib*1024));
    CK(cudaFuncSetAttribute(bench<1>,cudaFuncAttributeMaxDynamicSharedMemorySize,kib*1024));
    CK(cudaFuncSetAttribute(bench<2>,cudaFuncAttributeMaxDynamicSharedMemorySize,kib*1024));
    cudaLaunchAttribute attr{};attr.id=cudaLaunchAttributeClusterDimension;attr.val.clusterDim={unsigned(n),1,1};
    cudaLaunchConfig_t launch{};launch.gridDim=dim3(blocks);launch.blockDim=dim3(128);launch.dynamicSmemBytes=kib*1024;launch.attrs=&attr;launch.numAttrs=1;
    cudaEvent_t a,b;CK(cudaEventCreate(&a));CK(cudaEventCreate(&b));
    std::vector<uint32_t> data(blocks*words);std::vector<unsigned long long> check(blocks);
    for(int mode:{0,2,1}){
        std::vector<float> times;CK(cudaMemset(err,0,4));
        for(int repeat=0;repeat<4;repeat++){
            CK(cudaEventRecord(a));
            if(mode==0){CK(cudaLaunchKernelEx(&launch,bench<0>,in,input_words,out,sums,err,words,iters,clusters));}
            if(mode==1){CK(cudaLaunchKernelEx(&launch,bench<1>,in,input_words,out,sums,err,words,iters,clusters));}
            if(mode==2){CK(cudaLaunchKernelEx(&launch,bench<2>,in,input_words,out,sums,err,words,iters,clusters));}
            CK(cudaEventRecord(b));CK(cudaEventSynchronize(b));float ms;CK(cudaEventElapsedTime(&ms,a,b));if(repeat)times.push_back(ms);
        }
        unsigned failed;CK(cudaMemcpy(&failed,err,4,cudaMemcpyDeviceToHost));CK(cudaMemcpy(data.data(),out,data.size()*4,cudaMemcpyDeviceToHost));CK(cudaMemcpy(check.data(),sums,blocks*8,cudaMemcpyDeviceToHost));
        for(int block=0;block<blocks;block++){
            unsigned long long expected=0;unsigned offset=0;
            for(int k=0;k<iters;k++){offset=((k*clusters+block/n)%(input_words/words))*words;expected+=value(offset);}
            failed+=check[block]!=expected;
            for(int i=0;i<words;i++)failed+=data[block*words+i]!=value(offset+i);
        }
        std::sort(times.begin(),times.end());
        printf("{\"cluster_blocks\":%d,\"tile_kib\":%d,\"mode\":%d,\"ms\":%.6f,\"recipient_GBps\":%.3f,\"errors\":%u}\n",n,kib,mode,times[1],double(blocks)*words*4*iters/(times[1]*1e6),failed);fflush(stdout);
        if(failed)return 4;
    }
    CK(cudaFree(in));CK(cudaFree(out));CK(cudaFree(err));CK(cudaFree(sums));return 0;
}
