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

// This sample deliberately has no allocation. Never launch it; inspect encodings only.
extern "C" __global__ void tmem_transfer_sample(uint32_t* output,unsigned address,unsigned value) {
    unsigned result;
    asm volatile("tcgen05.st.sync.aligned.32x32b.x1.b32 [%0],{%1};"::"r"(address),"r"(value):"memory");
    asm volatile("tcgen05.wait::st.sync.aligned;":::"memory");
    asm volatile("tcgen05.ld.sync.aligned.32x32b.x1.b32 {%0},[%1];":"=r"(result):"r"(address):"memory");
    asm volatile("tcgen05.wait::ld.sync.aligned;":::"memory");
    output[threadIdx.x]=result;
}
