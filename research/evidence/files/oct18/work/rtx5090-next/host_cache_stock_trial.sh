#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
restore() {
    trap - EXIT
    bash next-step/all.sh enable
    bash next-step/all.sh status
}
trap restore EXIT
bash next-step/all.sh restore
PROBE_STATE=stock_default LD_PRELOAD=/root/tensor-unlock/libowned_host_cache_next.so ./host_cache_frontier_next > next-host-stock-default.jsonl 2> next-host-stock-default.log
PROBE_STATE=stock_cached HOST_CACHE_ENABLE=1 LD_PRELOAD=/root/tensor-unlock/libowned_host_cache_next.so ./host_cache_frontier_next > next-host-stock-cached.jsonl 2> next-host-stock-cached.log
