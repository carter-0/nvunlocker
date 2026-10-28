#include <cuda_runtime.h>
#include <cstdint>
#include <cstdio>
#include <vector>

#ifndef PROBE_LOG2N
#define PROBE_LOG2N 24
#endif
static constexpr unsigned N = 1u << PROBE_LOG2N;
static constexpr unsigned BLOCKS = 680, THREADS = 32, STEPS = 511;
static uint32_t *input, *output, *smids;
static std::vector<uint32_t *> retained_inputs;

__host__ __device__ uint32_t value(unsigned i) {
    return (i * 747796405u + 2891336453u) ^ (i >> 11);
}

__global__ void walk(const uint32_t *in, uint32_t *out, uint32_t *sms, unsigned seed) {
    unsigned tid = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned pos = (tid * 4099u + seed) & (N - 1);
    uint32_t sum = 0;
    for (unsigned j = 0; j < STEPS; ++j) {
        uint32_t x;
        asm volatile("ld.global.cg.u32 %0, [%1];" : "=r"(x) : "l"(in + pos) : "memory");
        sum = (sum << 5) | (sum >> 27);
        sum ^= x;
        pos = (pos * 1664525u + 1013904223u) & (N - 1);
    }
    out[tid] = sum;
    if (threadIdx.x == 0) {
        unsigned sm;
        asm("mov.u32 %0, %%smid;" : "=r"(sm));
        sms[blockIdx.x] = sm;
    }
}

extern "C" int setup() {
    auto s = cudaMalloc(&input, N * sizeof(*input)); if (s) return s;
    s = cudaMalloc(&output, BLOCKS * THREADS * sizeof(*output)); if (s) return s;
    s = cudaMalloc(&smids, BLOCKS * sizeof(*smids)); if (s) return s;
    std::vector<uint32_t> h(N);
    for (unsigned i = 0; i < N; ++i) h[i] = value(i);
    return cudaMemcpy(input, h.data(), N * sizeof(*input), cudaMemcpyHostToDevice);
}

extern "C" int run(unsigned seed) {
    walk<<<BLOCKS, THREADS>>>(input, output, smids, seed);
    auto s = cudaGetLastError(); if (s) return s;
    s = cudaDeviceSynchronize(); if (s) return s;
    std::vector<uint32_t> h(BLOCKS * THREADS), sms(BLOCKS);
    s = cudaMemcpy(h.data(), output, h.size() * sizeof(*output), cudaMemcpyDeviceToHost); if (s) return s;
    s = cudaMemcpy(sms.data(), smids, sms.size() * sizeof(*smids), cudaMemcpyDeviceToHost); if (s) return s;
    unsigned errors = 0, distinct = 0;
    bool seen[256] = {};
    for (unsigned tid = 0; tid < h.size(); ++tid) {
        unsigned pos = (tid * 4099u + seed) & (N - 1);
        uint32_t sum = 0;
        for (unsigned j = 0; j < STEPS; ++j) {
            sum = (sum << 5) | (sum >> 27);
            sum ^= value(pos);
            pos = (pos * 1664525u + 1013904223u) & (N - 1);
        }
        errors += h[tid] != sum;
    }
    for (auto sm : sms) if (sm < 256 && !seen[sm]) {seen[sm] = true; ++distinct;}
    printf("{\"seed\":%u,\"input_bytes\":%zu,\"checked\":%zu,\"loads\":%u,\"errors\":%u,\"sms\":%u}\n",
           seed, N * sizeof(*input), h.size(), BLOCKS * THREADS * STEPS, errors, distinct);
    fflush(stdout);
    return errors ? -1 : 0;
}

extern "C" int cleanup() {
    auto s = cudaFree(input); auto t = cudaFree(output); auto u = cudaFree(smids);
    for (auto ptr : retained_inputs) {auto r = cudaFree(ptr); if (!s) s = r;}
    retained_inputs.clear();
    input = output = smids = nullptr;
    return s ? s : (t ? t : u);
}

extern "C" int remap() {
    uint32_t *next = nullptr;
    puts("remap: allocate"); fflush(stdout);
    auto s = cudaMalloc(&next, N * sizeof(*next)); if (s) return s;
    puts("remap: fill"); fflush(stdout);
    std::vector<uint32_t> h(N);
    for (unsigned i = 0; i < N; ++i) h[i] = value(i);
    s = cudaMemcpy(next, h.data(), N * sizeof(*next), cudaMemcpyHostToDevice);
    if (s) {cudaFree(next); return s;}
    retained_inputs.push_back(input);
    input = next;
    puts("remap: selected new input, old input retained"); fflush(stdout);
    return 0;
}
