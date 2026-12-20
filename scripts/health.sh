#!/usr/bin/env bash
set -euo pipefail

URL="http://localhost:8000/health"
DISK_LIMIT=80
status=0

disk=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
memory=$(free -m | awk '/^Mem:/ {print $7}')
load=$(cut -d ' ' -f 1 /proc/loadavg)

echo "$(date '+%F %T') disk=${disk}% free_memory=${memory}MB load=${load}"

if (( disk > DISK_LIMIT )); then
  echo "WARNING: disk is above ${DISK_LIMIT}%"
  status=1
fi

if curl -fsS --max-time 5 "$URL" > /dev/null; then
  echo "OK: app is healthy"
else
  echo "ERROR: app is not responding"
  status=1
fi

exit "$status"
