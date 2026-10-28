#include <stddef.h>
#include <stdio.h>
#include "nv_uvm_types.h"
int main(void){
    printf("memory_size=%zu resource_size=%zu resource_offset=%zu count_offset=%zu\n",
        sizeof(UvmGpuMemoryInfo),sizeof(UvmGpuChannelResourceInfo),
        offsetof(UvmGpuChannelInstanceInfo,resourceInfo),offsetof(UvmGpuChannelInstanceInfo,resourceCount));
    printf("info=%zu phys=%zu size=%zu contiguous=%zu page=%zu sysmem=%zu\n",
        offsetof(UvmGpuChannelResourceInfo,resourceInfo),offsetof(UvmGpuMemoryInfo,physAddr),
        offsetof(UvmGpuMemoryInfo,size),offsetof(UvmGpuMemoryInfo,contig),
        offsetof(UvmGpuMemoryInfo,pageSize),offsetof(UvmGpuMemoryInfo,sysmem));
    return 0;
}
