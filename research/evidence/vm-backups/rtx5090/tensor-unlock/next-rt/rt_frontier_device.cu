#include <optix_device.h>
#include "rt_frontier_shared.h"
extern "C" { __constant__ Params params; }
extern "C" __global__ void __raygen__probe() {
    unsigned index=optixGetLaunchIndex().x, sum=0;
    for(unsigned r=0;r<params.repeats;r++) {
        unsigned cell=cell_for(index,r,params.mode,params.cells);
        float3 origin=make_float3(float(cell%params.cells)+0.23f,float(cell/params.cells)+0.37f,-1.f);
        unsigned payload=0;
        unsigned flags=params.mode==2 ? OPTIX_RAY_FLAG_DISABLE_CLOSESTHIT : OPTIX_RAY_FLAG_DISABLE_ANYHIT;
        optixTrace(params.scene,origin,make_float3(0,0,1),0.f,float(params.layers)+2.f,0.f,255,flags,0,1,0,payload);
        sum+=payload;
    }
    params.output[index]=sum;
}
extern "C" __global__ void __closesthit__probe() {
    optixSetPayload_0(optixGetPrimitiveIndex()+1);
}
extern "C" __global__ void __anyhit__probe() {
    optixSetPayload_0(optixGetPayload_0()+1);
    optixIgnoreIntersection();
}
extern "C" __global__ void __miss__probe() {
    if(params.mode!=2)optixSetPayload_0(0xffffffffu);
}
