#include <cuda_runtime.h>
#include <cstdint>
// Compile-only first: establish the native allocation/deallocation instructions.
extern "C" __global__ void tmem_allocation_sample(uint32_t* output) {
    __shared__ __align__(16) uint32_t handle;
    unsigned shared=unsigned(__cvta_generic_to_shared(&handle));
    asm volatile("tcgen05.alloc.cta_group::1.sync.aligned.shared::cta.b32 [%0],32;"::"r"(shared):"memory");
    unsigned address;
    asm volatile("ld.shared.b32 %0,[%1];":"=r"(address):"r"(shared):"memory");
    output[threadIdx.x]=address;
    asm volatile("tcgen05.dealloc.cta_group::1.sync.aligned.b32 %0,32;"::"r"(address):"memory");
    asm volatile("tcgen05.relinquish_alloc_permit.cta_group::1.sync.aligned;":::"memory");
}
