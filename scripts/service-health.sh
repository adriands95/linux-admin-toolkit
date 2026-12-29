#!/usr/bin/env bash
# service-health.sh - Check the status of key services and report failed units.
# Usage: ./service-health.sh [service ...]
# Default services: ssh cron systemd-journald
set -euo pipefail

SERVICES=("$@")
[[ ${#SERVICES[@]} -eq 0 ]] && SERVICES=(ssh cron systemd-journald)

echo "=== Service Health ==="
for svc in "${SERVICES[@]}"; do
    state=$(systemctl is-active "$svc" 2>/dev/null || true)
    enabled=$(systemctl is-enabled "$svc" 2>/dev/null || true)
    printf "%-24s active: %-10s enabled: %s\n" "$svc" "$state" "$enabled"
done
echo
echo "=== Failed Units ==="
failed=$(systemctl --failed --no-legend --plain 2>/dev/null || true)
if [[ -z "$failed" ]]; then
    echo "No failed units."
else
    echo "$failed"
fi
