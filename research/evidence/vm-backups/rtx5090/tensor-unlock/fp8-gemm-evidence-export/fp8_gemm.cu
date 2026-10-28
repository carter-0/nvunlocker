// SPDX-License-Identifier: BSD-3-Clause
// End-to-end SM120 E4M3 x E4M3 -> FP32 CUTLASS GEMM comparator.
//
// Compile this source twice.  The plain build consumes CUTLASS unchanged.  The
// unit-scale build places the generated header overlay first on the include
// path; that overlay changes only the E4M3/E4M3/F32 MMA instruction emitted by
// the otherwise-identical dense mainloop.

#include <cuda_runtime.h>

#include <cutlass/cutlass.h>
#include <cutlass/numeric_types.h>
#include <cute/tensor.hpp>
#include <cutlass/gemm/device/gemm_universal_adapter.h>
#include <cutlass/gemm/kernel/gemm_universal.hpp>
#include <cutlass/gemm/collective/collective_builder.hpp>
#include <cutlass/epilogue/collective/collective_builder.hpp>
#include <cutlass/epilogue/thread/linear_combination.h>
#include <cutlass/util/packed_stride.hpp>

#include <cerrno>
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <limits>
#include <string>
#include <vector>

#ifndef FP8_GEMM_MODE
#define FP8_GEMM_MODE "plain"
#endif

namespace {

using namespace cute;

using ElementA = cutlass::float_e4m3_t;
using ElementB = cutlass::float_e4m3_t;
using ElementC = float;
using ElementD = float;
using ElementAccumulator = float;
using ElementCompute = float;
using LayoutA = cutlass::layout::RowMajor;
using LayoutB = cutlass::layout::ColumnMajor;
using LayoutC = cutlass::layout::RowMajor;
using LayoutD = cutlass::layout::RowMajor;

constexpr int AlignmentA = 16;
constexpr int AlignmentB = 16;
constexpr int AlignmentC = 128 / cutlass::sizeof_bits<ElementC>::value;
constexpr int AlignmentD = 128 / cutlass::sizeof_bits<ElementD>::value;

using TileShape = Shape<_128, _128, _128>;
using ClusterShape = Shape<_1, _1, _1>;

using CollectiveEpilogue = typename cutlass::epilogue::collective::CollectiveBuilder<
    cutlass::arch::Sm120, cutlass::arch::OpClassTensorOp,
    TileShape, ClusterShape,
    cutlass::epilogue::collective::EpilogueTileAuto,
    ElementAccumulator, ElementCompute,
    ElementC, LayoutC, AlignmentC,
    ElementD, LayoutD, AlignmentD,
    cutlass::epilogue::collective::EpilogueScheduleAuto>::CollectiveOp;

using CollectiveMainloop = typename cutlass::gemm::collective::CollectiveBuilder<
    cutlass::arch::Sm120, cutlass::arch::OpClassTensorOp,
    ElementA, LayoutA, AlignmentA,
    ElementB, LayoutB, AlignmentB,
    ElementAccumulator,
    TileShape, ClusterShape,
    cutlass::gemm::collective::StageCountAutoCarveout<
        static_cast<int>(sizeof(typename CollectiveEpilogue::SharedStorage))>,
    cutlass::gemm::collective::KernelScheduleAuto>::CollectiveOp;

using GemmKernel = cutlass::gemm::kernel::GemmUniversal<
    Shape<int, int, int, int>, CollectiveMainloop, CollectiveEpilogue>;
using Gemm = cutlass::gemm::device::GemmUniversalAdapter<GemmKernel>;
using StrideA = typename Gemm::GemmKernel::StrideA;
using StrideB = typename Gemm::GemmKernel::StrideB;
using StrideC = typename Gemm::GemmKernel::StrideC;
using StrideD = typename Gemm::GemmKernel::StrideD;

struct Options {
  int m = 4096;
  int n = 4096;
  int k = 4096;
  int warmup = 5;
  int iterations = 30;
  uint32_t seed = 0x1205090u;
  bool verify = false;
  bool verify_tiles = false;
  std::string output;
};

[[noreturn]] void fail(char const* what) {
  std::cerr << what << "\n";
  std::exit(2);
}

void check_cuda(cudaError_t status, char const* expression, int line) {
  if (status != cudaSuccess) {
    std::cerr << "CUDA failure at line " << line << " for " << expression
              << ": " << cudaGetErrorString(status) << "\n";
    std::exit(3);
  }
}

void check_cutlass(cutlass::Status status, char const* expression, int line) {
  if (status != cutlass::Status::kSuccess) {
    std::cerr << "CUTLASS failure at line " << line << " for " << expression
              << ": status=" << static_cast<int>(status) << "\n";
    std::exit(4);
  }
}

#define CHECK_CUDA(x) check_cuda((x), #x, __LINE__)
#define CHECK_CUTLASS(x) check_cutlass((x), #x, __LINE__)

int parse_int(char const* text, char const* name) {
  errno = 0;
  char* end = nullptr;
  long value = std::strtol(text, &end, 0);
  if (errno || end == text || *end || value < 0 || value > 32768) {
    std::cerr << "Invalid " << name << ": " << text << "\n";
    std::exit(1);
  }
  return static_cast<int>(value);
}

uint32_t parse_u32(char const* text, char const* name) {
  errno = 0;
  char* end = nullptr;
  unsigned long value = std::strtoul(text, &end, 0);
  if (errno || end == text || *end || value > std::numeric_limits<uint32_t>::max()) {
    std::cerr << "Invalid " << name << ": " << text << "\n";
    std::exit(1);
  }
  return static_cast<uint32_t>(value);
}

void usage(char const* argv0) {
  std::cout
      << "Usage: " << argv0 << " [options]\n"
      << "  --m N --n N --k N       GEMM dimensions; each must be a positive multiple of 128\n"
      << "  --warmup N              Untimed launches (default 5)\n"
      << "  --iterations N          Timed launches (default 30)\n"
      << "  --seed N                Deterministic 32-bit input seed\n"
      << "  --verify                Check every output against a host FP32 reference\n"
      << "  --verify-tiles          Check one seeded output per 128x128 tile on the host\n"
      << "  --output PATH           Write every output FP32 bit pattern to PATH\n";
}

Options parse_options(int argc, char** argv) {
  Options o;
  for (int i = 1; i < argc; ++i) {
    std::string arg = argv[i];
    auto need = [&](char const* name) -> char const* {
      if (++i >= argc) {
        std::cerr << "Missing value after " << name << "\n";
        std::exit(1);
      }
      return argv[i];
    };
    if (arg == "--m") o.m = parse_int(need("--m"), "m");
    else if (arg == "--n") o.n = parse_int(need("--n"), "n");
    else if (arg == "--k") o.k = parse_int(need("--k"), "k");
    else if (arg == "--warmup") o.warmup = parse_int(need("--warmup"), "warmup");
    else if (arg == "--iterations") o.iterations = parse_int(need("--iterations"), "iterations");
    else if (arg == "--seed") o.seed = parse_u32(need("--seed"), "seed");
    else if (arg == "--output") o.output = need("--output");
    else if (arg == "--verify") o.verify = true;
    else if (arg == "--verify-tiles") o.verify_tiles = true;
    else if (arg == "--help" || arg == "-h") {
      usage(argv[0]);
      std::exit(0);
    } else {
      std::cerr << "Unknown option: " << arg << "\n";
      usage(argv[0]);
      std::exit(1);
    }
  }
  if (!o.m || !o.n || !o.k || (o.m % 128) || (o.n % 128) || (o.k % 128)) {
    fail("m, n, and k must be positive multiples of 128");
  }
  if (!o.iterations) fail("iterations must be positive");
  if (o.verify && o.verify_tiles) fail("choose --verify or --verify-tiles");
  // A full host O(MNK) reference is intentional only for correctness-sized cases.
  long double ref_ops = static_cast<long double>(o.m) * o.n * o.k;
  if (o.verify && ref_ops > 300000000.0L) {
    fail("--verify is limited to 300,000,000 multiply-adds; use the paired full-output comparison for large cases");
  }
  long double const tile_ref_ops = static_cast<long double>(o.m / 128) * (o.n / 128) * o.k;
  if (o.verify_tiles && tile_ref_ops > 300000000.0L) {
    fail("--verify-tiles is limited to 300,000,000 host multiply-adds");
  }
  return o;
}

uint32_t mix32(uint32_t x) {
  x ^= x >> 16;
  x *= 0x7feb352du;
  x ^= x >> 15;
  x *= 0x846ca68bu;
  x ^= x >> 16;
  return x;
}

float input_value(uint32_t row, uint32_t column, uint32_t seed, uint32_t salt) {
  uint32_t x = seed ^ salt ^ (row * 0x9e3779b9u) ^ (column * 0x85ebca6bu);
  // Exact E4M3 values in {-1,-0.75,...,0.75,1}.  Every product is a multiple
  // of 1/16 and all permitted K keep the accumulated value exactly in FP32.
  int code = static_cast<int>(mix32(x) % 9u) - 4;
  return static_cast<float>(code) * 0.25f;
}

uint64_t fnv1a(void const* data, size_t bytes) {
  auto const* p = static_cast<unsigned char const*>(data);
  uint64_t h = 14695981039346656037ull;
  for (size_t i = 0; i < bytes; ++i) {
    h ^= p[i];
    h *= 1099511628211ull;
  }
  return h;
}

std::string json_escape(char const* text) {
  std::string out;
  for (unsigned char c : std::string(text)) {
    if (c == '\\' || c == '"') { out += '\\'; out += static_cast<char>(c); }
    else if (c >= 0x20) out += static_cast<char>(c);
  }
  return out;
}

void write_output(std::string const& path, std::vector<float> const& output) {
  if (path.empty()) return;
  std::ofstream file(path, std::ios::binary | std::ios::trunc);
  if (!file) fail("Could not open --output path");
  file.write(reinterpret_cast<char const*>(output.data()),
             static_cast<std::streamsize>(output.size() * sizeof(float)));
  if (!file) fail("Could not write complete --output file");
}

}  // namespace

int main(int argc, char** argv) {
#if !defined(CUTLASS_ARCH_MMA_SM120_SUPPORTED)
  std::cerr << "This binary was not compiled with SM120 MMA support\n";
  return 5;
#else
  static_assert(sizeof(ElementA) == 1 && sizeof(ElementB) == 1,
                "The hash and allocation logic expects one-byte FP8 elements");
  Options const o = parse_options(argc, argv);

  CHECK_CUDA(cudaSetDevice(0));
  cudaDeviceProp prop{};
  CHECK_CUDA(cudaGetDeviceProperties(&prop, 0));
  if (prop.major != 12 || prop.minor != 0) {
    std::cerr << "This harness requires an sm_120 device; found "
              << prop.major << "." << prop.minor << "\n";
    return 6;
  }
  int driver = 0, runtime = 0;
  CHECK_CUDA(cudaDriverGetVersion(&driver));
  CHECK_CUDA(cudaRuntimeGetVersion(&runtime));

  size_t const a_count = static_cast<size_t>(o.m) * o.k;
  size_t const b_count = static_cast<size_t>(o.k) * o.n;
  size_t const d_count = static_cast<size_t>(o.m) * o.n;
  std::vector<ElementA> h_a(a_count);
  std::vector<ElementB> h_b(b_count);
  std::vector<float> h_c(d_count, 0.0f);
  std::vector<float> h_d(d_count);

  for (int i = 0; i < o.m; ++i) {
    for (int k = 0; k < o.k; ++k) {
      h_a[static_cast<size_t>(i) * o.k + k] =
          ElementA(input_value(i, k, o.seed, 0xa341316cu));
    }
  }
  // B is KxN column-major: logical B(k,j) resides at j*K+k.
  for (int j = 0; j < o.n; ++j) {
    for (int k = 0; k < o.k; ++k) {
      h_b[static_cast<size_t>(j) * o.k + k] =
          ElementB(input_value(k, j, o.seed, 0xc8013ea4u));
    }
  }

  ElementA* d_a = nullptr;
  ElementB* d_b = nullptr;
  float* d_c = nullptr;
  float* d_d = nullptr;
  void* workspace = nullptr;
  CHECK_CUDA(cudaMalloc(reinterpret_cast<void**>(&d_a), a_count * sizeof(ElementA)));
  CHECK_CUDA(cudaMalloc(reinterpret_cast<void**>(&d_b), b_count * sizeof(ElementB)));
  CHECK_CUDA(cudaMalloc(reinterpret_cast<void**>(&d_c), d_count * sizeof(float)));
  CHECK_CUDA(cudaMalloc(reinterpret_cast<void**>(&d_d), d_count * sizeof(float)));
  CHECK_CUDA(cudaMemcpy(d_a, h_a.data(), a_count * sizeof(ElementA), cudaMemcpyHostToDevice));
  CHECK_CUDA(cudaMemcpy(d_b, h_b.data(), b_count * sizeof(ElementB), cudaMemcpyHostToDevice));
  CHECK_CUDA(cudaMemcpy(d_c, h_c.data(), d_count * sizeof(float), cudaMemcpyHostToDevice));

  StrideA stride_a = cutlass::make_cute_packed_stride(
      StrideA{}, cute::make_shape(o.m, o.k, 1));
  StrideB stride_b = cutlass::make_cute_packed_stride(
      StrideB{}, cute::make_shape(o.n, o.k, 1));
  StrideC stride_c = cutlass::make_cute_packed_stride(
      StrideC{}, cute::make_shape(o.m, o.n, 1));
  StrideD stride_d = cutlass::make_cute_packed_stride(
      StrideD{}, cute::make_shape(o.m, o.n, 1));

  typename Gemm::Arguments arguments{
      cutlass::gemm::GemmUniversalMode::kGemm,
      {o.m, o.n, o.k, 1},
      {d_a, stride_a, d_b, stride_b},
      {{}, d_c, stride_c, d_d, stride_d}};
  arguments.epilogue.thread.alpha = 1.0f;
  arguments.epilogue.thread.beta = 0.0f;

  Gemm gemm;
  CHECK_CUTLASS(gemm.can_implement(arguments));
  size_t const workspace_bytes = Gemm::get_workspace_size(arguments);
  if (workspace_bytes) CHECK_CUDA(cudaMalloc(&workspace, workspace_bytes));
  CHECK_CUTLASS(gemm.initialize(arguments, workspace));

  for (int i = 0; i < o.warmup; ++i) CHECK_CUTLASS(gemm.run());
  CHECK_CUDA(cudaDeviceSynchronize());

  cudaEvent_t begin{}, end{};
  CHECK_CUDA(cudaEventCreate(&begin));
  CHECK_CUDA(cudaEventCreate(&end));
  auto const timed_start = std::chrono::system_clock::now().time_since_epoch();
  CHECK_CUDA(cudaEventRecord(begin));
  for (int i = 0; i < o.iterations; ++i) CHECK_CUTLASS(gemm.run());
  CHECK_CUDA(cudaEventRecord(end));
  CHECK_CUDA(cudaEventSynchronize(end));
  auto const timed_end = std::chrono::system_clock::now().time_since_epoch();
  float elapsed_ms = 0.0f;
  CHECK_CUDA(cudaEventElapsedTime(&elapsed_ms, begin, end));
  if (!std::isfinite(elapsed_ms) || elapsed_ms <= 0.0f) fail("Invalid CUDA event duration");

  CHECK_CUDA(cudaMemcpy(h_d.data(), d_d, d_count * sizeof(float), cudaMemcpyDeviceToHost));
  size_t nonfinite = 0;
  for (float x : h_d) nonfinite += !std::isfinite(x);

  size_t mismatches = 0;
  size_t reference_elements = 0;
  float max_abs_error = 0.0f;
  auto verify_element = [&](int i, int j) {
    float expected = 0.0f;
    for (int k = 0; k < o.k; ++k) {
      float a = static_cast<float>(h_a[static_cast<size_t>(i) * o.k + k]);
      float b = static_cast<float>(h_b[static_cast<size_t>(j) * o.k + k]);
      expected += a * b;
    }
    float got = h_d[static_cast<size_t>(i) * o.n + j];
    mismatches += std::memcmp(&expected, &got, sizeof(float)) != 0;
    max_abs_error = std::max(max_abs_error, std::abs(expected - got));
    ++reference_elements;
  };
  if (o.verify) {
    for (int i = 0; i < o.m; ++i) {
      for (int j = 0; j < o.n; ++j) {
        verify_element(i, j);
      }
    }
  } else if (o.verify_tiles) {
    for (int i = 0; i < o.m; i += 128) {
      for (int j = 0; j < o.n; j += 128) {
        uint32_t code = mix32(o.seed ^ static_cast<uint32_t>(i) * 0x9e3779b9u ^
                             static_cast<uint32_t>(j) * 0x85ebca6bu);
        verify_element(i + static_cast<int>(code & 127u),
                       j + static_cast<int>((code >> 7) & 127u));
      }
    }
  }

  write_output(o.output, h_d);
  uint64_t const input_a_hash = fnv1a(h_a.data(), h_a.size() * sizeof(ElementA));
  uint64_t const input_b_hash = fnv1a(h_b.data(), h_b.size() * sizeof(ElementB));
  uint64_t const output_hash = fnv1a(h_d.data(), h_d.size() * sizeof(float));
  long double const flops_per_gemm = 2.0L * o.m * o.n * o.k;
  double const average_ms = static_cast<double>(elapsed_ms) / o.iterations;
  double const tflops = static_cast<double>(flops_per_gemm) / (average_ms * 1.0e9);

  std::cout << std::setprecision(12)
      << "{\"test\":\"fp8_gemm\",\"mode\":\"" << FP8_GEMM_MODE
      << "\",\"device\":\"" << json_escape(prop.name)
      << "\",\"cc\":\"" << prop.major << "." << prop.minor
      << "\",\"sms\":" << prop.multiProcessorCount
      << ",\"driver\":" << driver << ",\"runtime\":" << runtime
      << ",\"m\":" << o.m << ",\"n\":" << o.n << ",\"k\":" << o.k
      << ",\"seed\":" << o.seed << ",\"warmup\":" << o.warmup
      << ",\"iterations\":" << o.iterations
      << ",\"flops_per_gemm\":" << static_cast<unsigned long long>(flops_per_gemm)
      << ",\"timed_start_unix_ns\":"
      << std::chrono::duration_cast<std::chrono::nanoseconds>(timed_start).count()
      << ",\"timed_end_unix_ns\":"
      << std::chrono::duration_cast<std::chrono::nanoseconds>(timed_end).count()
      << ",\"total_event_ms\":" << elapsed_ms
      << ",\"average_ms\":" << average_ms << ",\"tflops_dense\":" << tflops
      << ",\"input_a_fnv1a64\":\"0x" << std::hex << std::setw(16)
      << std::setfill('0') << input_a_hash
      << "\",\"input_b_fnv1a64\":\"0x" << std::setw(16) << input_b_hash
      << "\",\"output_fnv1a64\":\"0x" << std::setw(16) << output_hash
      << std::dec << std::setfill(' ')
      << "\",\"output_elements_checked\":" << h_d.size()
      << ",\"nonfinite_outputs\":" << nonfinite
      << ",\"host_reference_enabled\":" << ((o.verify || o.verify_tiles) ? "true" : "false")
      << ",\"host_reference_kind\":\"" << (o.verify ? "full" : (o.verify_tiles ? "tile_sample" : "none")) << "\""
      << ",\"host_reference_elements_checked\":" << reference_elements
      << ",\"host_reference_bit_mismatches\":" << mismatches
      << ",\"host_reference_max_abs_error\":" << max_abs_error
      << ",\"output_file\":\"" << json_escape(o.output.c_str()) << "\"}\n";

  CHECK_CUDA(cudaEventDestroy(begin));
  CHECK_CUDA(cudaEventDestroy(end));
  if (workspace) CHECK_CUDA(cudaFree(workspace));
  CHECK_CUDA(cudaFree(d_a));
  CHECK_CUDA(cudaFree(d_b));
  CHECK_CUDA(cudaFree(d_c));
  CHECK_CUDA(cudaFree(d_d));

  if (nonfinite || mismatches) return 7;
  return 0;
#endif
}

