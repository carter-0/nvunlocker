#include <cuda_runtime.h>
#include <optix.h>
#include <optix_function_table_definition.h>
#include <optix_stubs.h>
#include <optix_stack_size.h>
#include "rt_frontier_shared.h"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#define CU(call) do { auto e=(call);if(e!=cudaSuccess){fprintf(stderr,"CUDA %s: %s\n",#call,cudaGetErrorString(e));exit(1);} } while(0)
#define OX(call) do { auto e=(call);if(e!=OPTIX_SUCCESS){fprintf(stderr,"OptiX %s: %d\n",#call,int(e));exit(1);} } while(0)
static void logcb(unsigned level,const char*tag,const char*msg,void*) { fprintf(stderr,"OptiX %u %s: %s\n",level,tag,msg); }
static CUdeviceptr alloc(size_t size) { void*p=nullptr;CU(cudaMalloc(&p,size));return reinterpret_cast<CUdeviceptr>(p); }
static void upload(CUdeviceptr p,const void*data,size_t size) { CU(cudaMemcpy(reinterpret_cast<void*>(p),data,size,cudaMemcpyHostToDevice)); }
struct alignas(OPTIX_SBT_RECORD_ALIGNMENT) Record { char header[OPTIX_SBT_RECORD_HEADER_SIZE]; };

int main(int argc,char**argv) {
    bool fields=argc>2 && std::string(argv[2])=="fields";
    const unsigned cells=128,layers=8,count=1u<<20,repeats=16;
    cudaDeviceProp device{};CU(cudaGetDeviceProperties(&device,0));
    if(std::string(device.name).find("5090")==std::string::npos)return 2;
    CU(cudaFree(nullptr));OX(optixInit());
    OptixDeviceContextOptions context_options{};context_options.logCallbackFunction=logcb;context_options.logCallbackLevel=2;
    OptixDeviceContext context=nullptr;OX(optixDeviceContextCreate(nullptr,&context_options,&context));
    std::vector<float3> vertices;vertices.reserve(cells*cells*layers*6);
    for(unsigned z=0;z<layers;z++)for(unsigned y=0;y<cells;y++)for(unsigned x=0;x<cells;x++) {
        vertices.push_back(make_float3(x,y,z));vertices.push_back(make_float3(x+1,y,z));vertices.push_back(make_float3(x,y+1,z));
        vertices.push_back(make_float3(x+1,y,z));vertices.push_back(make_float3(x+1,y+1,z));vertices.push_back(make_float3(x,y+1,z));
    }
    CUdeviceptr vertex_buffer=alloc(vertices.size()*sizeof(float3));upload(vertex_buffer,vertices.data(),vertices.size()*sizeof(float3));
    unsigned geometry_flags=OPTIX_GEOMETRY_FLAG_REQUIRE_SINGLE_ANYHIT_CALL;
    OptixBuildInput input{};input.type=OPTIX_BUILD_INPUT_TYPE_TRIANGLES;
    auto&t=input.triangleArray;t.vertexFormat=OPTIX_VERTEX_FORMAT_FLOAT3;t.vertexStrideInBytes=sizeof(float3);
    t.numVertices=vertices.size();t.vertexBuffers=&vertex_buffer;t.flags=&geometry_flags;t.numSbtRecords=1;
    OptixAccelBuildOptions build{};build.buildFlags=OPTIX_BUILD_FLAG_PREFER_FAST_TRACE;build.operation=OPTIX_BUILD_OPERATION_BUILD;
    OptixAccelBufferSizes sizes{};OX(optixAccelComputeMemoryUsage(context,&build,&input,1,&sizes));
    CUdeviceptr temporary=alloc(sizes.tempSizeInBytes),accel=alloc(sizes.outputSizeInBytes);
    OptixTraversableHandle scene=0;OX(optixAccelBuild(context,0,&build,&input,1,temporary,sizes.tempSizeInBytes,accel,sizes.outputSizeInBytes,&scene,nullptr,0));
    CU(cudaDeviceSynchronize());CU(cudaFree(reinterpret_cast<void*>(temporary)));
    std::ifstream file(argc>1?argv[1]:"rt_frontier.ptx");std::string ptx((std::istreambuf_iterator<char>(file)),{});if(ptx.empty())return 3;
    OptixModuleCompileOptions module_options{};module_options.optLevel=OPTIX_COMPILE_OPTIMIZATION_LEVEL_3;module_options.debugLevel=OPTIX_COMPILE_DEBUG_LEVEL_NONE;
    OptixPipelineCompileOptions pipeline_options{};pipeline_options.traversableGraphFlags=OPTIX_TRAVERSABLE_GRAPH_FLAG_ALLOW_SINGLE_GAS;
    pipeline_options.numPayloadValues=1;pipeline_options.numAttributeValues=2;pipeline_options.pipelineLaunchParamsVariableName="params";
    pipeline_options.usesPrimitiveTypeFlags=OPTIX_PRIMITIVE_TYPE_FLAGS_TRIANGLE;
    OptixModule module{};char log[8192];size_t log_size=sizeof(log);
    auto result=optixModuleCreate(context,&module_options,&pipeline_options,ptx.data(),ptx.size(),log,&log_size,&module);
    if(result!=OPTIX_SUCCESS)fprintf(stderr,"%s\n",log);OX(result);
    OptixProgramGroupDesc desc[3]{};desc[0].kind=OPTIX_PROGRAM_GROUP_KIND_RAYGEN;desc[0].raygen.module=module;desc[0].raygen.entryFunctionName="__raygen__probe";
    desc[1].kind=OPTIX_PROGRAM_GROUP_KIND_MISS;desc[1].miss.module=module;desc[1].miss.entryFunctionName="__miss__probe";
    desc[2].kind=OPTIX_PROGRAM_GROUP_KIND_HITGROUP;desc[2].hitgroup.moduleCH=module;desc[2].hitgroup.entryFunctionNameCH="__closesthit__probe";
    desc[2].hitgroup.moduleAH=module;desc[2].hitgroup.entryFunctionNameAH="__anyhit__probe";
    OptixProgramGroup groups[3]{};OptixProgramGroupOptions pg_options{};log_size=sizeof(log);
    result=optixProgramGroupCreate(context,desc,3,&pg_options,log,&log_size,groups);if(result!=OPTIX_SUCCESS)fprintf(stderr,"%s\n",log);OX(result);
    OptixPipelineLinkOptions link{};link.maxTraceDepth=1;OptixPipeline pipeline{};log_size=sizeof(log);
    result=optixPipelineCreate(context,&pipeline_options,&link,groups,3,log,&log_size,&pipeline);if(result!=OPTIX_SUCCESS)fprintf(stderr,"%s\n",log);OX(result);
    OptixStackSizes stack{};for(auto group:groups)OX(optixUtilAccumulateStackSizes(group,&stack,pipeline));
    unsigned dc_trav,dc_state,continuation;OX(optixUtilComputeStackSizes(&stack,1,0,0,&dc_trav,&dc_state,&continuation));
    OX(optixPipelineSetStackSize(pipeline,dc_trav,dc_state,continuation,1));
    Record records[3]{};for(unsigned i=0;i<3;i++)OX(optixSbtRecordPackHeader(groups[i],&records[i]));
    CUdeviceptr record_buffer=alloc(sizeof(records));upload(record_buffer,records,sizeof(records));
    OptixShaderBindingTable sbt{};sbt.raygenRecord=record_buffer;sbt.missRecordBase=record_buffer+sizeof(Record);sbt.missRecordCount=1;sbt.missRecordStrideInBytes=sizeof(Record);
    sbt.hitgroupRecordBase=record_buffer+2*sizeof(Record);sbt.hitgroupRecordCount=1;sbt.hitgroupRecordStrideInBytes=sizeof(Record);
    CUdeviceptr output=alloc(count*sizeof(unsigned)),params_buffer=alloc(sizeof(Params));
    Params params{scene,reinterpret_cast<unsigned*>(output),0,repeats,cells,layers};
    cudaEvent_t start,end;CU(cudaEventCreate(&start));CU(cudaEventCreate(&end));
    std::vector<unsigned> values(count);const char*modes[]={"closest_coherent","closest_incoherent","anyhit_all_layers"};
    std::vector<std::string> states=fields?std::vector<std::string>{"field0","both","field0"}:std::vector<std::string>{"current"};
    for(const auto&state:states) {
        if(fields) {
            std::string command="cd /root/tensor-unlock/pmu-unlock && python3 pmu_graphics_control_next.py "+state+" >/tmp/next-rt-field-apply.log 2>&1";
            if(std::system(command.c_str())!=0)return 4;
        }
        for(unsigned mode=0;mode<3;mode++) {
            params.mode=mode;upload(params_buffer,&params,sizeof(params));
            OX(optixLaunch(pipeline,0,params_buffer,sizeof(params),&sbt,count,1,1));CU(cudaDeviceSynchronize());
            std::vector<float> times;
            for(unsigned sample=0;sample<5;sample++) {
                CU(cudaEventRecord(start));
                for(unsigned launch=0;launch<5;launch++)OX(optixLaunch(pipeline,0,params_buffer,sizeof(params),&sbt,count,1,1));
                CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));float ms;CU(cudaEventElapsedTime(&ms,start,end));times.push_back(ms/5);
            }
            CU(cudaMemcpy(values.data(),reinterpret_cast<void*>(output),count*sizeof(unsigned),cudaMemcpyDeviceToHost));
            unsigned errors=0;unsigned long long hash=1469598103934665603ull;
            for(unsigned i=0;i<count;i++) {
                unsigned expected=0;
                for(unsigned r=0;r<repeats;r++)expected+=mode==2?layers:cell_for(i,r,mode,cells)*2+1;
                errors+=values[i]!=expected;hash=(hash^values[i])*1099511628211ull;
            }
            std::sort(times.begin(),times.end());
            printf("{\"state\":\"%s\",\"mode\":\"%s\",\"triangles\":%zu,\"rays\":%u,\"ms\":%.6f,\"Grays_s\":%.6f,\"checked\":%u,\"errors\":%u,\"hash\":\"%016llx\"}\n",state.c_str(),modes[mode],vertices.size()/3,count*repeats,times[2],count*double(repeats)/times[2]/1e6,count,errors,hash);fflush(stdout);
            if(errors)return 5;
        }
    }
    CU(cudaEventDestroy(start));CU(cudaEventDestroy(end));
    for(auto ptr:{output,params_buffer,record_buffer,accel,vertex_buffer})CU(cudaFree(reinterpret_cast<void*>(ptr)));
    OX(optixPipelineDestroy(pipeline));for(auto group:groups)OX(optixProgramGroupDestroy(group));OX(optixModuleDestroy(module));OX(optixDeviceContextDestroy(context));
}
