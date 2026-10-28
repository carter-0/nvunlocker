#include <cuda_runtime.h>
#include <optix_device.h>
#include "rt_params.h"
extern "C" {__constant__ Params params;}
extern "C" __global__ void __raygen__main(){
 unsigned index=optixGetLaunchIndex().x,state=index*747796405u+2891336453u,count=0;
 for(unsigned n=0;n<params.repeats;n++){
  state=state*1664525u+1013904223u;float x=(float(state&0xffff)+0.5f)*(64.0f/65536);
  state=state*1664525u+1013904223u;float y=(float(state&0xffff)+0.5f)*(64.0f/65536);
  unsigned payload=0;
  optixTrace(params.handle,make_float3(x,y,1),make_float3(0,0,-1),0.0f,100.0f,0.0f,255,OPTIX_RAY_FLAG_DISABLE_ANYHIT,0,1,0,payload);
  count+=payload;
 }
 params.hits[index]=count;
}
extern "C" __global__ void __closesthit__main(){optixSetPayload_0(1);}
extern "C" __global__ void __miss__main(){optixSetPayload_0(0);}
