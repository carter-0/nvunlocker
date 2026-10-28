#include <cuda_runtime.h>
#include <cooperative_groups.h>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#define CK(x) do { cudaError_t e=(x); if(e){fprintf(stderr,"%s: %s (%d)\n",#x,cudaGetErrorString(e),int(e));return 1;} } while(0)
extern "C" __global__ void cluster_capacity(uint32_t* out,uint32_t* meta,uint32_t n,uint32_t salt){
    __shared__ uint32_t tile[32];
    auto cluster=cooperative_groups::this_cluster();
    uint32_t rank=cluster.block_rank(),t=threadIdx.x;
    tile[t]=(t*747796405u)^(rank*2891336453u)^salt;
    cluster.sync();
    uint32_t sum=0;
    for(uint32_t peer=0;peer<n;peer++)sum+=cluster.map_shared_rank(tile,peer)[t];
    out[blockIdx.x*32+t]=sum;
    if(t==0){
        unsigned sm;asm("mov.u32 %0, %%smid;":"=r"(sm));
        meta[blockIdx.x*3]=rank;meta[blockIdx.x*3+1]=cluster.num_blocks();meta[blockIdx.x*3+2]=sm;
    }
    cluster.sync();
}
#ifndef CUBIN_ONLY
int main(int argc,char**argv){
    unsigned n=argc>1?atoi(argv[1]):8;if(n!=2&&n!=8&&n!=16)return 2;
    int policy=argc>2?atoi(argv[2]):0;if(policy<0||policy>2)return 2;
    cudaDeviceProp p{};CK(cudaGetDeviceProperties(&p,0));
    if(p.major!=12||p.minor!=0||p.multiProcessorCount!=170)return 3;
    cudaLaunchConfig_t config{};config.gridDim=dim3(n);config.blockDim=dim3(32);
    int portable=0,optin=0;
    CK(cudaOccupancyMaxPotentialClusterSize(&portable,cluster_capacity,&config));
    CK(cudaFuncSetAttribute(cluster_capacity,cudaFuncAttributeNonPortableClusterSizeAllowed,1));
    CK(cudaOccupancyMaxPotentialClusterSize(&optin,cluster_capacity,&config));
    printf("{\"device\":\"%s\",\"portable_max\":%d,\"optin_max\":%d,\"requested\":%u,\"policy\":%d}\n",p.name,portable,optin,n,policy);fflush(stdout);
    uint32_t* out;uint32_t* meta;
    CK(cudaMalloc(&out,n*32*4));CK(cudaMalloc(&meta,n*3*4));
    CK(cudaMemset(out,0xcd,n*32*4));CK(cudaMemset(meta,0xcd,n*3*4));
    cudaLaunchAttribute attr[2]{};attr[0].id=cudaLaunchAttributeClusterDimension;attr[0].val.clusterDim={n,1,1};
    attr[1].id=cudaLaunchAttributeClusterSchedulingPolicyPreference;
    attr[1].val.clusterSchedulingPolicyPreference=cudaClusterSchedulingPolicy(policy);
    config.attrs=attr;config.numAttrs=2;
    uint32_t salt=0x5a76d913;
    auto launched=cudaLaunchKernelEx(&config,cluster_capacity,out,meta,n,salt);
    printf("{\"launch_status\":%d,\"launch_error\":\"%s\"}\n",int(launched),cudaGetErrorString(launched));fflush(stdout);
    if(launched){cudaGetLastError();CK(cudaFree(out));CK(cudaFree(meta));return 4;}
    CK(cudaDeviceSynchronize());
    std::vector<uint32_t> actual(n*32),info(n*3);
    CK(cudaMemcpy(actual.data(),out,n*32*4,cudaMemcpyDeviceToHost));
    CK(cudaMemcpy(info.data(),meta,n*3*4,cudaMemcpyDeviceToHost));
    unsigned errors=0;
    for(unsigned b=0;b<n;b++){
        errors+=(info[b*3]!=b)+(info[b*3+1]!=n);
        for(unsigned t=0;t<32;t++){
            uint32_t expected=0;
            for(unsigned peer=0;peer<n;peer++)expected+=(t*747796405u)^(peer*2891336453u)^salt;
            errors+=actual[b*32+t]!=expected;
        }
        printf("{\"block\":%u,\"rank\":%u,\"cluster_size\":%u,\"smid\":%u}\n",b,info[b*3],info[b*3+1],info[b*3+2]);
    }
    printf("{\"checked\":%u,\"errors\":%u}\n",n*34,errors);fflush(stdout);
    CK(cudaFree(out));CK(cudaFree(meta));return errors?5:0;
}
#endif
