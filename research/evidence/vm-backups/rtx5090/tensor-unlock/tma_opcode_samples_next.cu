// Compile-only samples for identifying UBLKCP multicast fields.
#include <cuda_runtime.h>
#ifndef MULTICAST
#define MULTICAST 0
#endif
extern "C" __global__ void copy_instruction(unsigned dst,const void* src,
                                             unsigned bytes,unsigned bar,unsigned short mask){
    if(threadIdx.x==0){
#if MULTICAST
        asm volatile("cp.async.bulk.shared::cluster.global.mbarrier::complete_tx::bytes.multicast::cluster [%0], [%1], %2, [%3], %4;"::"r"(dst),"l"(src),"r"(bytes),"r"(bar),"h"(mask):"memory");
#else
        asm volatile("cp.async.bulk.shared::cluster.global.mbarrier::complete_tx::bytes [%0], [%1], %2, [%3];"::"r"(dst),"l"(src),"r"(bytes),"r"(bar):"memory");
#endif
    }
}
