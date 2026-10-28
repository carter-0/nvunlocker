#pragma once
#include <optix.h>
struct Params {
    OptixTraversableHandle scene;
    unsigned *output;
    unsigned mode, repeats, cells, layers;
};
#ifdef __CUDACC__
#define BOTH __host__ __device__
#else
#define BOTH
#endif
BOTH inline unsigned hash32(unsigned x) {
    x ^= x >> 16; x *= 0x7feb352du; x ^= x >> 15;
    x *= 0x846ca68bu; return x ^ (x >> 16);
}
BOTH inline unsigned cell_for(unsigned index, unsigned repeat, unsigned mode, unsigned cells) {
    return (mode == 0 ? index + repeat * 193u : hash32(index ^ (repeat * 0x9e3779b9u))) % (cells*cells);
}
