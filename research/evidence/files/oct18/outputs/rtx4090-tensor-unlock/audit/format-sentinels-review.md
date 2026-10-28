# Supplemental format-sentinel source review

Reviewed the final tested `format_sentinels.cu` with SHA256 `78f8f1febd3ad00dfc5a577803b26d4998448412af10f3813e4b3b60fe27b149` and its native `sm_89` binary with SHA256 `8271d6924a2b8b7ae8bcd866e3c4ca8c279b44b87367ab80eeaff0e27b21001b`. Both hashes were independently recomputed from the retrieved artifacts. The source has the two mantissa seeds set to 128 and uses explicit `cvt.rna.tf32.f32` conversions. This review performed no GPU execution and did not edit the source.

The final source, binary, SASS, and run records are in [the retrieved validation directory](../../../work/ada-volatile/full-validation/rtx4090-unlock/volatile-selectors). The earlier source review covered a `.rn` conversion variant; that variant is superseded by this tested `.rna` version.

The revised expectations, input encodings, MMA fragment sizes, and complete 512-output check are correct. Every final expectation and every possible intermediate positive product sum in these cases is exactly representable in FP32. The earlier FP16/TF32 mantissa cases with seed 1024 did not have that stronger property; the revised seed 128 removes their accumulation-order sensitivity.

## Input bit patterns

Each packed FP16/BF16 word contains two identical 16-bit inputs. Repeating that word in every A/B fragment register makes all logical matrix entries identical. TF32 arguments enter as FP32 bit patterns and the revised kernel converts them to the implementation's TF32 encoding before the MMA.

| Format | Source word | Decoded value |
|---|---|---:|
| FP16 | `0x24002400` | both halves = 2^-6 = 1/64 |
| FP16 | `0x3c013c01` | both halves = 1 + 2^-10 = 1025/1024 |
| BF16 | `0x3c803c80` | both halves = 2^-6 = 1/64 |
| BF16 | `0x3f813f81` | both halves = 1 + 2^-7 = 129/128 |
| BF16 | `0x47804780` | both halves = 2^16 = 65536 |
| BF16 | `0x37803780` | both halves = 2^-16 = 1/65536 |
| FP32 source for TF32 conversion | `0x3c800000` | 2^-6 = 1/64 |
| FP32 source for TF32 conversion | `0x3f802000` | 1 + 2^-10 = 1025/1024 |
| FP32 source for TF32 conversion | `0x47800000` | 2^16 = 65536 |
| FP32 source for TF32 conversion | `0x37800000` | 2^-16 = 1/65536 |

Every TF32 test value is representable with its ten fractional significand bits, so conversion introduces no numerical change. The explicit conversion is appropriate because PTX leaves the internal TF32 bit layout implementation-defined. The final `.rna` form is the appropriate choice for this `sm_89` target: NVIDIA's [conversion target notes](https://docs.nvidia.com/cuda/parallel-thread-execution/#data-movement-and-conversion-instructions-cvt) permit the original TF32 destination conversion from `sm_80`, while the `.rn`/`.rz` TF32 forms require `sm_90` or later. Switching from `.rn` to `.rna` therefore resolves the native compilation restriction without changing any expected value in this test.

## Exact expected results

The formula `seed + repeats*K*a*b` uses K=16 for the FP16/BF16 opcodes and K=8 for TF32. The host's double calculation is also exact for these dyadic quantities. Independent rational arithmetic and explicit FP32 rounding reproduce these results:

| Case | Seed | Expected result | FP32 bits |
|---|---:|---:|---|
| `fp16_small_increments` | 1024 | 1025.00390625 | `0x44802020` |
| `fp16_mantissa` | 128 | 192.312744140625 | `0x43405010` |
| `bf16_small_increments` | 1024 | 1025.00390625 | `0x44802020` |
| `bf16_mantissa` | 1024 | 1088.751953125 | `0x44881810` |
| `bf16_range` | 0 | 112 | `0x42e00000` |
| `tf32_small_increments` | 1024 | 1024.501953125 | `0x44801010` |
| `tf32_mantissa` | 128 | 160.1563720703125 | `0x43202808` |
| `tf32_range` | 0 | 56 | `0x42600000` |

For the FP16/TF32 mantissa cases, each individual product is `1025/65536`. With seed 128, all partial sums stay below 256, where FP32 spacing is at most 1/65536. Thus every individual product addition is exact, regardless of grouping. The BF16 mantissa product is `129/8192`; its sums stay below 2048, where FP32 spacing is at most 1/8192. The small-increment products are 1/4096, and the range products are 1, so those cases also avoid intermediate rounding.

The original seed-1024 FP16/TF32 mantissa cases had mathematically exact final answers, but individual products carried residual bits below the FP32 spacing at 1024. Sequential FP32 accumulation produced 1088.25 and 1056.125 instead of the former exact expectations. PTX explicitly leaves MMA accumulation order and rounding unspecified, so final-answer representability alone was insufficient. The seed correction resolves this issue.

## PTX and output coverage

The two `m16n8k16` instructions require four 32-bit A registers, two packed 32-bit B registers, and four FP32 C/D registers per lane; the `m16n8k8` TF32 form has the corresponding four/two/four register layout. The source supplies those operand counts. CUDA's `r` constraint provides a 32-bit bit carrier, and PTX permits equal-width bit-size registers for FP32 operands; the `__uint_as_float` store interprets the resulting C/D bits without numeric integer conversion.

All 32 lanes of each of the four warps execute the same uniform repeat loop and MMA. There is no divergent predicate around the collective instruction. Each lane writes four disjoint outputs at `threadIdx.x*4+i`, covering indices 0 through 511 exactly once. The blocking device-to-host copy waits for the default-stream kernel; launch and copy errors are checked. The host loop checks finiteness and exact value for every one of the 512 elements. With positive nonzero expectations, numerical equality also uniquely determines the expected FP32 bits.

Official references: [NVIDIA PTX MMA specification](https://docs.nvidia.com/cuda/parallel-thread-execution/#warp-level-matrix-instructions-mma), [PTX alternate floating-point formats](https://docs.nvidia.com/cuda/parallel-thread-execution/#alternate-floating-point-data-formats), and [CUDA inline-PTX constraints](https://docs.nvidia.com/cuda/inline-ptx-assembly/index.html#constraints). The MMA specification requires at least single-precision accumulation for these FP32-result forms but does not prescribe accumulation order or rounding.

## Native code and recorded runs

The retrieved disassembly identifies native `sm_89` code and contains the intended operand and accumulator types:

| Kernel | Native instruction | Static occurrences |
|---|---|---:|
| `probe<0>` | `HMMA.16816.F32` | 29 |
| `probe<1>` | `HMMA.16816.F32.BF16` | 29 |
| `probe<2>` | `HMMA.1688.F32.TF32` | 29 |

These are static counts across compiler-unrolled loop and tail paths, not dynamic repeat counts. The BF16 and TF32 kernels contain their respective native input-type modifiers and FP32 accumulation; no lower-precision accumulator mnemonic appears in them. The disassembly SHA256 is `611a83a0949f413bfd9841ad89f1254c2f8cb333aa21526903109fe44ff9cf05`.

The retrieved `both-validation-v3/formats-before.jsonl`, `formats-candidate.jsonl`, and `formats-restored.jsonl` records each contain all eight cases on an RTX 4090, with 512 checked outputs, zero errors, and equal reported expected/observed values per case. That is 4,096 checked outputs per phase and 12,288 across the three phases. The source's in-memory comparisons use the exact values above; JSON renders decimal values with 12 significant digits.

## Minimal diagnostic negative models

No additional GPU negative control is needed for this source review. Two small CPU models establish that the selected values distinguish the intended defects:

| Case/model | Correct result | Lower-precision result |
|---|---:|---:|
| FP16/BF16 small increments; round C to FP16 after each MMA | 1025.00390625 | 1024 |
| TF32 small increments; round C to FP16 after each MMA | 1024.501953125 | 1024 |
| FP16 mantissa; replace A by 1 | 192.312744140625 | 192.25 |
| BF16 mantissa; replace A by 1 | 1088.751953125 | 1088.25 |
| TF32 mantissa; replace A by 1 | 160.1563720703125 | 160.125 |

Rounding the mantissa-test A values to nearest E4M3 or E5M2 gives 1, so the latter three models cover ordinary FP8 input substitution. The range checks use A=65536, above finite FP16's maximum 65504; a normal round-to-nearest conversion through FP16 produces infinity and fails the finiteness check. These are targeted sentinels, not proofs covering arbitrary values, signs, subnormals, layouts, or all possible emulations.
