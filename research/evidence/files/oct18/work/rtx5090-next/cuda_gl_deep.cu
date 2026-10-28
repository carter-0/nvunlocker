#include <cuda_runtime.h>
#include <cuda_gl_interop.h>
#include <cstdio>
#include <vector>
#include <cstring>

__global__ void sample_deep(cudaTextureObject_t texture, unsigned* out, unsigned count) {
    unsigned i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i<count)out[i]=tex3D<unsigned>(texture,float(i&3)+.5f,float((i>>2)&3)+.5f,float(i>>4)+.5f);
}
static void checked(cudaError_t error,const char* operation) {
    if(error!=cudaSuccess){printf("{\"api\":\"%s\",\"status\":%d,\"error\":\"%s\"}\n",operation,int(error),cudaGetErrorString(error));fflush(stdout);throw int(error);}
}
#define CK(x) checked((x),#x)
struct Resources {
    cudaArray_t owned=nullptr;
    cudaGraphicsResource* graphics=nullptr;
    bool mapped=false;
    cudaTextureObject_t texture=0;
    unsigned* out=nullptr;
    ~Resources(){
        if(out)cudaFree(out);
        if(texture)cudaDestroyTextureObject(texture);
        if(mapped)cudaGraphicsUnmapResources(1,&graphics,0);
        if(graphics)cudaGraphicsUnregisterResource(graphics);
        if(owned)cudaFreeArray(owned);
    }
};
extern "C" int native_array_probe(unsigned depth) {
    Resources r;auto channel=cudaCreateChannelDesc<unsigned>();
    auto error=cudaMalloc3DArray(&r.owned,&channel,make_cudaExtent(4,4,depth));
    printf("{\"kind\":\"native_cuda_array\",\"depth\":%u,\"allocation_status\":%d}\n",depth,int(error));fflush(stdout);
    if(error!=cudaSuccess){cudaGetLastError();return int(error);}
    try {
        unsigned count=16*depth;std::vector<unsigned> host(count);
        for(unsigned i=0;i<count;i++)host[i]=i*1664525u+1013904223u;
        cudaMemcpy3DParms copy{};copy.srcPtr=make_cudaPitchedPtr(host.data(),16,16,4);
        copy.dstArray=r.owned;copy.extent=make_cudaExtent(4,4,depth);copy.kind=cudaMemcpyHostToDevice;
        CK(cudaMemcpy3D(&copy));
        cudaResourceDesc resource{};resource.resType=cudaResourceTypeArray;resource.res.array.array=r.owned;
        cudaTextureDesc texture{};texture.addressMode[0]=texture.addressMode[1]=texture.addressMode[2]=cudaAddressModeClamp;
        texture.filterMode=cudaFilterModePoint;texture.readMode=cudaReadModeElementType;
        CK(cudaCreateTextureObject(&r.texture,&resource,&texture,nullptr));
        CK(cudaMalloc(&r.out,size_t(count)*4));
        sample_deep<<<(count+127)/128,128>>>(r.texture,r.out,count);CK(cudaGetLastError());CK(cudaDeviceSynchronize());
        CK(cudaMemcpy(host.data(),r.out,size_t(count)*4,cudaMemcpyDeviceToHost));
        unsigned errors=0;for(unsigned i=0;i<count;i++)if(host[i]!=i*1664525u+1013904223u)errors++;
        printf("{\"kind\":\"native_cuda_sampling\",\"depth\":%u,\"checked_values\":%u,\"errors\":%u}\n",depth,count,errors);fflush(stdout);
        return errors ? -3:0;
    } catch(int failure) {cudaGetLastError();return failure;}
}
extern "C" int validate_gl_texture(unsigned name,unsigned depth) {
    Resources r;
    try {
        cudaDeviceProp prop{};CK(cudaGetDeviceProperties(&prop,0));
        if(!std::strstr(prop.name,"5090"))return -1;
        CK(cudaSetDevice(0));
        CK(cudaGraphicsGLRegisterImage(&r.graphics,name,GL_TEXTURE_3D,cudaGraphicsRegisterFlagsReadOnly));
        CK(cudaGraphicsMapResources(1,&r.graphics,0));r.mapped=true;
        cudaArray_t array=nullptr;CK(cudaGraphicsSubResourceGetMappedArray(&array,r.graphics,0,0));
        cudaChannelFormatDesc channel{};cudaExtent extent{};unsigned flags=0;
        CK(cudaArrayGetInfo(&channel,&extent,&flags,array));
        printf("{\"kind\":\"cuda_imported_array\",\"extent\":[%zu,%zu,%zu],\"flags\":%u}\n",extent.width,extent.height,extent.depth,flags);fflush(stdout);
        if(extent.width!=4||extent.height!=4||extent.depth!=depth)return -2;
        cudaResourceDesc resource{};resource.resType=cudaResourceTypeArray;resource.res.array.array=array;
        cudaTextureDesc texture{};texture.addressMode[0]=texture.addressMode[1]=texture.addressMode[2]=cudaAddressModeClamp;
        texture.filterMode=cudaFilterModePoint;texture.readMode=cudaReadModeElementType;
        CK(cudaCreateTextureObject(&r.texture,&resource,&texture,nullptr));
        unsigned count=16*depth;CK(cudaMalloc(&r.out,size_t(count)*4));
        sample_deep<<<(count+127)/128,128>>>(r.texture,r.out,count);CK(cudaGetLastError());CK(cudaDeviceSynchronize());
        std::vector<unsigned> host(count);CK(cudaMemcpy(host.data(),r.out,size_t(count)*4,cudaMemcpyDeviceToHost));
        unsigned errors=0;for(unsigned i=0;i<count;i++)if(host[i]!=i*1664525u+1013904223u)errors++;
        printf("{\"kind\":\"cuda_deep_sampling\",\"depth\":%u,\"checked_values\":%u,\"errors\":%u}\n",depth,count,errors);fflush(stdout);
        return errors ? -3:0;
    } catch(int error) {return error;}
}
