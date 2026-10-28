#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
trap 'bash /root/tensor-unlock/next-step/manage.sh enable' EXIT
timeout 45 ./sparse_bf16_gemm_next 4096 > /tmp/next-sparse-gemm-unlocked-before.jsonl
cat /tmp/next-sparse-gemm-unlocked-before.jsonl
bash next-step/manage.sh restore > /tmp/next-sparse-gemm-stock-control.log 2>&1
timeout 45 ./sparse_bf16_gemm_next 4096 > /tmp/next-sparse-gemm-stock.jsonl
cat /tmp/next-sparse-gemm-stock.jsonl
bash next-step/manage.sh enable > /tmp/next-sparse-gemm-unlocked-control.log 2>&1
timeout 45 ./sparse_bf16_gemm_next 4096 > /tmp/next-sparse-gemm-unlocked.jsonl
cat /tmp/next-sparse-gemm-unlocked.jsonl
