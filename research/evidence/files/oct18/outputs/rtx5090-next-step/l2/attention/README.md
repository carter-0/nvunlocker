# PyTorch attention with extended L2 retention

See [the comparison and limitations](../README.md#pytorch-flashattention-comparison). This uses unmodified PyTorch FlashAttention; the CUDA helper only configures the cache policy and generates competing streaming traffic. The script applies and restores the validated 14-way hardware quota through the adjacent `retention.py` controller.

The tested VM has an isolated environment at `/root/tensor-unlock/next-attention-venv`, containing PyTorch `2.11.0+cu128` from the [official CUDA 12.8 wheel index](https://pytorch.org/get-started/previous-versions/). NumPy is not needed. Run with GPU applications stopped before enabling or restoring LTC host access:

```sh
cd /root/tensor-unlock/next-step/l2/attention
/usr/local/cuda/bin/nvcc -O3 -std=c++17 -arch=sm_120a --shared --cudart=shared \
  -Xcompiler=-fPIC -Xlinker=-rpath,/usr/local/cuda/lib64 \
  helper.cu -o libattention_cache_helper.so
bash ../access.sh enable
/root/tensor-unlock/next-attention-venv/bin/python probe.py
/root/tensor-unlock/next-attention-venv/bin/python probe.py --tuned
/root/tensor-unlock/next-attention-venv/bin/python probe.py --nearby
bash ../access.sh restore
```

The first mode compares ordinary caching, full persistence at the normal limit, the extended quota, and restoration. `--tuned` checks fractional access-policy hit ratios and streaming misses. `--nearby` checks values around the best ordinary configuration, with before/after references. Every run reports attention-only and combined times and checks all output elements across states. CPU float64 attention checks two complete query heads independently.

The controller remains pinned to the tested GPU. Do not run these experiments concurrently with another GPU workload. The scripts restore their own quota; `access.sh restore` closes the separately enabled LTC permission after the application exits.
