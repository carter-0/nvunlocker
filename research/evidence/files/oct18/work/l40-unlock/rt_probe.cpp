#include <cuda.h>
#include <vector_types.h>
#include <vector_functions.h>
#include <optix.h>
#include <optix_function_table_definition.h>
#include <optix_stubs.h>
#include "rt_params.h"
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <fstream>
#include <sstream>
#define CU(x) do{auto r=(x);if(r){const char*s;cuGetErrorName(r,&s);fprintf(stderr,"CUDA line%d %s\n",__LINE__,s);exit(2);}}while(0)
#define OX(x) do{auto r=(x);if(r){fprintf(stderr,"Optix line%d error%d %s\n",__LINE__,int(r),log);exit(3);}}while(0)
struct alignas(OPTIX_SBT_RECORD_ALIGNMENT) Record{char header[OPTIX_SBT_RECORD_HEADER_SIZE];};
CUdeviceptr allocate(size_t n,const void*p=nullptr){CUdeviceptr d;CU(cuMemAlloc(&d,n));if(p)CU(cuMemcpyHtoD(d,p,n));return d;}
int main(){
 CU(cuInit(0));CUcontext cuda;CU(cuCtxCreate(&cuda,0,0));char log[16384]={};OX(optixInit());OptixDeviceContext context;OptixDeviceContextOptions ctxopts={};OX(optixDeviceContextCreate(cuda,&ctxopts,&context));
 std::vector<float3> vertices;
 for(int y=0;y<64;y++)for(int x=0;x<64;x++)for(auto v:std::vector<float3>{make_float3(x,y,0),make_float3(x+1,y,0),make_float3(x+1,y+1,0),make_float3(x,y,0),make_float3(x+1,y+1,0),make_float3(x,y+1,0)})vertices.push_back(v);
 CUdeviceptr v=allocate(vertices.size()*sizeof(float3),vertices.data());unsigned flag=OPTIX_GEOMETRY_FLAG_DISABLE_ANYHIT;
 OptixBuildInput input={};input.type=OPTIX_BUILD_INPUT_TYPE_TRIANGLES;auto&t=input.triangleArray;t.vertexBuffers=&v;t.numVertices=vertices.size();t.vertexFormat=OPTIX_VERTEX_FORMAT_FLOAT3;t.vertexStrideInBytes=sizeof(float3);t.flags=&flag;t.numSbtRecords=1;
 OptixAccelBuildOptions opts={};opts.buildFlags=OPTIX_BUILD_FLAG_PREFER_FAST_TRACE;opts.operation=OPTIX_BUILD_OPERATION_BUILD;OptixAccelBufferSizes sizes;OX(optixAccelComputeMemoryUsage(context,&opts,&input,1,&sizes));
 CUdeviceptr temp=allocate(sizes.tempSizeInBytes),gas=allocate(sizes.outputSizeInBytes);OptixTraversableHandle handle;OX(optixAccelBuild(context,0,&opts,&input,1,temp,sizes.tempSizeInBytes,gas,sizes.outputSizeInBytes,&handle,nullptr,0));CU(cuCtxSynchronize());CU(cuMemFree(temp));
 std::ifstream stream("rt_device.ptx");std::stringstream buffer;buffer<<stream.rdbuf();auto ptx=buffer.str();
 OptixModuleCompileOptions mc={};mc.maxRegisterCount=OPTIX_COMPILE_DEFAULT_MAX_REGISTER_COUNT;mc.optLevel=OPTIX_COMPILE_OPTIMIZATION_DEFAULT;mc.debugLevel=OPTIX_COMPILE_DEBUG_LEVEL_NONE;
 OptixPipelineCompileOptions pc={};pc.traversableGraphFlags=OPTIX_TRAVERSABLE_GRAPH_FLAG_ALLOW_SINGLE_GAS;pc.numPayloadValues=1;pc.numAttributeValues=2;pc.pipelineLaunchParamsVariableName="params";pc.usesPrimitiveTypeFlags=OPTIX_PRIMITIVE_TYPE_FLAGS_TRIANGLE;
 OptixModule module;size_t logsize=sizeof(log);OX(optixModuleCreate(context,&mc,&pc,ptx.data(),ptx.size(),log,&logsize,&module));
 OptixProgramGroupDesc desc[3]={};desc[0].kind=OPTIX_PROGRAM_GROUP_KIND_RAYGEN;desc[0].raygen.module=module;desc[0].raygen.entryFunctionName="__raygen__main";desc[1].kind=OPTIX_PROGRAM_GROUP_KIND_MISS;desc[1].miss.module=module;desc[1].miss.entryFunctionName="__miss__main";desc[2].kind=OPTIX_PROGRAM_GROUP_KIND_HITGROUP;desc[2].hitgroup.moduleCH=module;desc[2].hitgroup.entryFunctionNameCH="__closesthit__main";
 OptixProgramGroup groups[3];OptixProgramGroupOptions go={};logsize=sizeof(log);OX(optixProgramGroupCreate(context,desc,3,&go,log,&logsize,groups));
 OptixPipelineLinkOptions link={};link.maxTraceDepth=1;OptixPipeline pipe;logsize=sizeof(log);OX(optixPipelineCreate(context,&pc,&link,groups,3,log,&logsize,&pipe));OX(optixPipelineSetStackSize(pipe,2048,2048,4096,1));
 Record records[3];for(int i=0;i<3;i++)OX(optixSbtRecordPackHeader(groups[i],records+i));
 OptixShaderBindingTable sbt={};sbt.raygenRecord=allocate(sizeof(Record),records);sbt.missRecordBase=allocate(sizeof(Record),records+1);sbt.missRecordStrideInBytes=sizeof(Record);sbt.missRecordCount=1;sbt.hitgroupRecordBase=allocate(sizeof(Record),records+2);sbt.hitgroupRecordStrideInBytes=sizeof(Record);sbt.hitgroupRecordCount=1;
 const unsigned width=262144,repeats=128;CUdeviceptr hits=allocate(width*4);Params params={handle,reinterpret_cast<unsigned*>(hits),repeats};CUdeviceptr dp=allocate(sizeof(params),&params);auto launch=[&](){OX(optixLaunch(pipe,0,dp,sizeof(params),&sbt,width,1,1));};
 launch();CU(cuCtxSynchronize());CUevent a,b;CU(cuEventCreate(&a,0));CU(cuEventCreate(&b,0));std::vector<float> times;
 for(int i=0;i<7;i++){CU(cuEventRecord(a,0));launch();CU(cuEventRecord(b,0));CU(cuEventSynchronize(b));float ms;CU(cuEventElapsedTime(&ms,a,b));times.push_back(ms);}
 std::vector<unsigned> output(width);CU(cuMemcpyDtoH(output.data(),hits,width*4));for(unsigned x:output)if(x!=repeats){fprintf(stderr,"Bad RT output: %u expected%u\n",x,repeats);return 4;}
 std::sort(times.begin(),times.end());printf("{\"test\":\"optix_triangle_trace\",\"triangles\":8192,\"rays\":%u,\"median_ms\":%.6f,\"gigarays_per_sec\":%.6f,\"checked_elements\":%u,\"errors\":0}\n",width*repeats,times[3],width*double(repeats)/(times[3]*1e6),width);
 CU(cuCtxDestroy(cuda));
}
