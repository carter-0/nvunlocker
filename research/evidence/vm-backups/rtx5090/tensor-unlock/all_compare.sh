#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
trap 'bash /root/tensor-unlock/next-step/all.sh enable' EXIT
bash next-step/all.sh restore > /tmp/next-all-restore.log 2>&1
bash next-step/all.sh status
./precision_cycles_probe 4 8191 1 > /tmp/next-all-stock-tensor.jsonl
(cd pmu-unlock && python3 dmabuf_probe_next.py) > /tmp/next-all-stock-dmabuf.jsonl
bash next-step/all.sh enable > /tmp/next-all-enable.log 2>&1
bash next-step/all.sh status
./precision_cycles_probe 4 8191 1 > /tmp/next-all-enabled-tensor.jsonl
(cd pmu-unlock && python3 dmabuf_probe_next.py) > /tmp/next-all-enabled-dmabuf.jsonl
bash next-step/all.sh enable
