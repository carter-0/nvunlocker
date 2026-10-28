#include <cuda_runtime.h>
#ifdef LOAD_CUBIN
#include <cuda.h>
#endif
#include <cooperative_groups.h>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <vector>

#define CK(x) do{auto e=(x);if(e){fprintf(stderr,"%s: %s (%d)\n",#x,cudaGetErrorString(e),int(e));return 1;}}while(0)
#ifdef LOAD_CUBIN
#define CD(x) do{auto e=(x);if(e){const char* n=nullptr;cuGetErrorName(e,&n);fprintf(stderr,"%s: %s (%d)\n",#x,n?n:"unknown",int(e));return 1;}}while(0)
#endif
#ifndef MULTICAST
#define MULTICAST 0
#endif
constexpr int WORDS=1024;
__global__ void probe(const uint32_t* input,uint32_t* output,uint32_t* state,int nblocks){
    __shared__ __align__(16) uint32_t tile[WORDS];
    __shared__ __align__(16) uint32_t source[WORDS];
    __shared__ __align__(8) unsigned long long barrier;
    __shared__ unsigned ready;
    auto cluster=cooperative_groups::this_cluster();
    unsigned rank=cluster.block_rank();
    unsigned target=rank^unsigned(nblocks-1);
    for(int i=threadIdx.x;i<WORDS;i+=blockDim.x) source[i]=input[i]^(rank*0x98765431u);
    __syncthreads();
    asm volatile("fence.proxy.async.shared::cta;":::"memory");
    unsigned dst=unsigned(__cvta_generic_to_shared(cluster.map_shared_rank(tile,target)));
    unsigned src=unsigned(__cvta_generic_to_shared(source));
    unsigned target_bar=unsigned(__cvta_generic_to_shared(cluster.map_shared_rank(&barrier,target)));
    unsigned bar=unsigned(__cvta_generic_to_shared(&barrier));
    if(threadIdx.x==0){
        ready=0;
        asm volatile("mbarrier.init.shared::cta.b64 [%0], 1;"::"r"(bar):"memory");
        asm volatile("fence.proxy.async.shared::cta;":::"memory");
        asm volatile("mbarrier.arrive.expect_tx.shared::cta.b64 _, [%0], %1;"::"r"(bar),"r"(WORDS*4):"memory");
    }
    __syncthreads();
    cluster.sync();
    if(threadIdx.x==0){
        asm volatile("cp.async.bulk.shared::cluster.shared::cta.mbarrier::complete_tx::bytes [%0], [%1], %2, [%3];"::"r"(dst),"r"(src),"r"(WORDS*4),"r"(target_bar):"memory");
        unsigned done=0;auto start=clock64();
        do{
            asm volatile("{.reg .pred p; mbarrier.try_wait.parity.shared::cta.b64 p, [%1], 0; selp.u32 %0, 1, 0, p;}":"=r"(done):"r"(bar):"memory");
        }while(!done&&clock64()-start<20000000ull);
        ready=done;
        unsigned sm;asm("mov.u32 %0, %%smid;":"=r"(sm));
        state[rank*2]=done;state[rank*2+1]=sm;
    }
    __syncthreads();
    if(ready)for(int i=threadIdx.x;i<WORDS;i+=blockDim.x)output[rank*WORDS+i]=tile[i];
    cluster.sync();
}
int main(int argc,char**argv){
    int blocks=argc>1?atoi(argv[1]):1;if(blocks!=1&&blocks!=2&&blocks!=4&&blocks!=8)return 2;
    cudaDeviceProp props{};CK(cudaGetDeviceProperties(&props,0));
    if(props.major!=12||props.minor!=0||props.multiProcessorCount!=170)return 3;
    std::vector<uint32_t> host(WORDS),out(WORDS*blocks),state(blocks*2);
    for(int i=0;i<WORDS;i++)host[i]=(i*747796405u+2891336453u)^(i>>3);
    uint32_t *input,*output,*status;
    CK(cudaMalloc(&input,WORDS*4));CK(cudaMalloc(&output,out.size()*4));CK(cudaMalloc(&status,state.size()*4));
    CK(cudaMemcpy(input,host.data(),WORDS*4,cudaMemcpyHostToDevice));CK(cudaMemset(output,0xcd,out.size()*4));CK(cudaMemset(status,0,state.size()*4));
    cudaLaunchAttribute attr{};attr.id=cudaLaunchAttributeClusterDimension;attr.val.clusterDim={unsigned(blocks),1,1};
    cudaLaunchConfig_t launch{};launch.gridDim=dim3(blocks);launch.blockDim=dim3(32);launch.attrs=&attr;launch.numAttrs=1;
    printf("{\"multicast\":%d,\"blocks\":%d,\"submitted\":true}\n",MULTICAST,blocks);fflush(stdout);
#ifdef LOAD_CUBIN
    if(argc!=3&&argc!=4)return 5;
    CUmodule module;CUfunction fn;
    CD(cuModuleLoad(&module,argv[2]));CD(cuModuleGetFunction(&fn,module,"_Z5probePKjPjS1_i"));
    CUlaunchAttribute ca{};ca.id=CU_LAUNCH_ATTRIBUTE_CLUSTER_DIMENSION;ca.value.clusterDim={unsigned(blocks),1,1};
    CUlaunchConfig lc{};lc.gridDimX=blocks;lc.gridDimY=lc.gridDimZ=1;lc.blockDimX=32;lc.blockDimY=lc.blockDimZ=1;lc.attrs=&ca;lc.numAttrs=1;
    void* args[]={&input,&output,&status,&blocks};
    CD(cuLaunchKernelEx(&lc,fn,args,nullptr));
#else
    CK(cudaLaunchKernelEx(&launch,probe,input,output,status,blocks));
#endif
    CK(cudaDeviceSynchronize());
    CK(cudaMemcpy(out.data(),output,out.size()*4,cudaMemcpyDeviceToHost));CK(cudaMemcpy(state.data(),status,state.size()*4,cudaMemcpyDeviceToHost));
    unsigned expected_mask=(1u<<blocks)-1;
#ifdef LOAD_CUBIN
    if(argc==4){
        if(!strcmp(argv[3],"local-only"))expected_mask=1;
        else if(!strcmp(argv[3],"remote-only"))expected_mask=2;
        else return 6;
    }
#endif
    unsigned errors=0;for(int b=0;b<blocks;b++){
        bool copied=expected_mask&(1u<<b);
        errors+=state[b*2]!=(copied?1u:0u);
        for(int i=0;i<WORDS;i++)errors+=out[b*WORDS+i]!=(copied?(host[i]^(unsigned(b^(blocks-1))*0x98765431u)):0xcdcdcdcdu);
        printf("{\"rank\":%d,\"barrier_completed\":%u,\"smid\":%u,\"expected_copy\":%s}\n",b,state[b*2],state[b*2+1],copied?"true":"false");
    }
    printf("{\"checked\":%zu,\"errors\":%u}\n",out.size(),errors);fflush(stdout);
    CK(cudaFree(input));CK(cudaFree(output));CK(cudaFree(status));
#ifdef LOAD_CUBIN
    CD(cuModuleUnload(module));
#endif
    return errors?4:0;
}
