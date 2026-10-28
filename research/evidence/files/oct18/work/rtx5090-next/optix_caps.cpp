#include <cuda_runtime.h>
#include <optix.h>
#include <optix_function_table_definition.h>
#include <optix_stubs.h>
#include <cstdio>
#include <string>
int main() {
    cudaDeviceProp device{};
    if(cudaGetDeviceProperties(&device,0)!=cudaSuccess || std::string(device.name).find("5090")==std::string::npos)return 1;
    if(cudaFree(nullptr)!=cudaSuccess || optixInit()!=OPTIX_SUCCESS)return 2;
    OptixDeviceContext context=nullptr;OptixDeviceContextOptions options{};
    if(optixDeviceContextCreate(nullptr,&options,&context)!=OPTIX_SUCCESS)return 3;
    struct Property {const char*name;OptixDeviceProperty id;};
#define PROP(x) {#x,x}
    Property properties[]={
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_TRACE_DEPTH),PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_TRAVERSABLE_GRAPH_DEPTH),
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_PRIMITIVES_PER_GAS),PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_INSTANCES_PER_IAS),
        PROP(OPTIX_DEVICE_PROPERTY_RTCORE_VERSION),PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_INSTANCE_ID),
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_NUM_BITS_INSTANCE_VISIBILITY_MASK),PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_SBT_RECORDS_PER_GAS),
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_SBT_OFFSET),PROP(OPTIX_DEVICE_PROPERTY_SHADER_EXECUTION_REORDERING),
        PROP(OPTIX_DEVICE_PROPERTY_COOP_VEC),PROP(OPTIX_DEVICE_PROPERTY_CLUSTER_ACCEL),
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_CLUSTER_VERTICES),PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_CLUSTER_TRIANGLES),
        PROP(OPTIX_DEVICE_PROPERTY_LIMIT_MAX_STRUCTURED_GRID_RESOLUTION)};
    for(auto p:properties) {
        unsigned value=0;auto status=optixDeviceContextGetProperty(context,p.id,&value,sizeof(value));
        printf("{\"property\":\"%s\",\"status\":%d,\"value\":%u}\n",p.name,int(status),value);
    }
    return optixDeviceContextDestroy(context)==OPTIX_SUCCESS?0:4;
}
