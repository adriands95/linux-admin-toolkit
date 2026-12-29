#!/usr/bin/env bash
# disk-usage-report.sh - Show filesystem usage and the largest directories under a path.
# Usage: ./disk-usage-report.sh [path] [count]
# Defaults: path=/var, count=10
set -euo pipefail

TARGET="${1:-/var}"
COUNT="${2:-10}"

if [[ ! -d "$TARGET" ]]; then
    echo "Not a directory: $TARGET" >&2
    exit 1
fi

echo "=== Filesystem Usage ==="
df -h --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs
echo
echo "=== Largest $COUNT directories under $TARGET ==="
du -h --max-depth=2 "$TARGET" 2>/dev/null | sort -rh | head -n "$COUNT"
echo
echo "=== Largest log files ==="
find /var/log -type f -printf '%s %p\n' 2>/dev/null | sort -rn | head -5 \
    | awk '{printf "%.1f MB  %s\n", $1/1048576, $2}'
