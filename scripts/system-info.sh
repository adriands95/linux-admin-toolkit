#!/usr/bin/env bash
# system-info.sh - Print a summary of host, OS, CPU, memory, disk, and uptime.
# Usage: ./system-info.sh
set -euo pipefail

echo "=== System Information ==="
echo "Hostname:   $(hostname)"
echo "OS:         $(. /etc/os-release && echo "$PRETTY_NAME")"
echo "Kernel:     $(uname -r)"
echo "Uptime:     $(uptime -p | sed 's/^up //')"
echo "CPU cores:  $(nproc)"
echo
echo "=== Memory ==="
free -h | awk 'NR==1 || /Mem:/ || /Swap:/'
echo
echo "=== Disk Usage ==="
df -h --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs
echo
echo "=== Load Average ==="
cut -d' ' -f1-3 /proc/loadavg
