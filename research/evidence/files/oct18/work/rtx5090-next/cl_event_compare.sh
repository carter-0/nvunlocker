#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
cleanup() {
  python3 glx_server.py stop
  bash next-step/workstation.sh enable
}
trap cleanup EXIT
for state in pro-before stock pro-after; do
  if [ "$state" = stock ]; then
    bash next-step/workstation.sh restore > /tmp/next-cl-event-state-$state.log 2>&1
  elif [ "$state" = pro-after ]; then
    bash next-step/workstation.sh enable > /tmp/next-cl-event-state-$state.log 2>&1
  fi
  python3 glx_server.py start
  DISPLAY=:99 timeout 30 python3 glx_cl_window_event.py > /tmp/next-cl-event-$state.jsonl 2>&1
  cat /tmp/next-cl-event-$state.jsonl
  python3 glx_server.py stop
done
