#include <cuda_runtime.h>
#include <cstdint>

__global__ void stream_read(const uint32_t* data,size_t n,uint32_t* out){
    unsigned tid=blockIdx.x*blockDim.x+threadIdx.x;uint32_t sum=0;
    for(size_t i=tid;i<n;i+=size_t(gridDim.x)*blockDim.x){
        uint32_t v;asm volatile("ld.global.cg.u32 %0,[%1];":"=r"(v):"l"(data+i):"memory");sum+=v;
    }
    out[tid]=sum;
}
extern "C" int set_limit(size_t bytes){return cudaDeviceSetLimit(cudaLimitPersistingL2CacheSize,bytes);}
extern "C" int get_limit(size_t* bytes){return cudaDeviceGetLimit(bytes,cudaLimitPersistingL2CacheSize);}
extern "C" int window(void* stream,void* pointer,size_t bytes,int persist,float hit_ratio,int streaming_miss){
    cudaStreamAttrValue attr{};
    attr.accessPolicyWindow.base_ptr=pointer;attr.accessPolicyWindow.num_bytes=bytes;
    attr.accessPolicyWindow.hitRatio=hit_ratio;
    attr.accessPolicyWindow.hitProp=persist?cudaAccessPropertyPersisting:cudaAccessPropertyNormal;
    attr.accessPolicyWindow.missProp=streaming_miss?cudaAccessPropertyStreaming:cudaAccessPropertyNormal;
    return cudaStreamSetAttribute(reinterpret_cast<cudaStream_t>(stream),cudaStreamAttributeAccessPolicyWindow,&attr);
}
extern "C" int reset_tags(){return cudaCtxResetPersistingL2Cache();}
extern "C" int pollute(void* stream,void* data,size_t bytes,void* out){
    stream_read<<<4096,256,0,reinterpret_cast<cudaStream_t>(stream)>>>(static_cast<uint32_t*>(data),bytes/4,static_cast<uint32_t*>(out));
    return cudaGetLastError();
}
