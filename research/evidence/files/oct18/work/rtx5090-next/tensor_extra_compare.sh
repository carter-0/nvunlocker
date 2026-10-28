#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
trap 'bash /root/tensor-unlock/next-step/manage.sh enable' EXIT
bash next-step/manage.sh restore > /tmp/next-tensor-extra-stock-control.log 2>&1
timeout 45 ./tensor_extra_next 8192 > /tmp/next-tensor-extra-stock.jsonl
cat /tmp/next-tensor-extra-stock.jsonl
bash next-step/manage.sh enable > /tmp/next-tensor-extra-unlocked-control.log 2>&1
timeout 45 ./tensor_extra_next 8192 > /tmp/next-tensor-extra-unlocked.jsonl
cat /tmp/next-tensor-extra-unlocked.jsonl
