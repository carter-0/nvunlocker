#include <cuda_runtime.h>
#include <cuda.h>
// Compile-only encoding samples. They deliberately omit completion waiting.
extern "C" __global__ void tensor_instruction(unsigned dst, const CUtensorMap* map,
    int x, int y, unsigned bar, unsigned short mask) {
    if (threadIdx.x != 0) return;
#if MULTICAST
    asm volatile("cp.async.bulk.tensor.2d.shared::cluster.global.mbarrier::complete_tx::bytes.multicast::cluster [%0], [%1, {%2, %3}], [%4], %5;"
        ::"r"(dst),"l"(map),"r"(x),"r"(y),"r"(bar),"h"(mask):"memory");
#else
    asm volatile("cp.async.bulk.tensor.2d.shared::cluster.global.mbarrier::complete_tx::bytes [%0], [%1, {%2, %3}], [%4];"
        ::"r"(dst),"l"(map),"r"(x),"r"(y),"r"(bar):"memory");
#endif
}
