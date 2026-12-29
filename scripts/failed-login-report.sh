#!/usr/bin/env bash
# failed-login-report.sh - Summarize failed SSH login attempts from the auth log.
# Usage: sudo ./failed-login-report.sh [logfile]
# Default logfile: /var/log/auth.log
set -euo pipefail

LOG="${1:-/var/log/auth.log}"
if [[ ! -r "$LOG" ]]; then
    echo "Cannot read $LOG. Try running with sudo, or pass a log file path." >&2
    exit 1
fi

echo "=== Failed Login Summary: $LOG ==="
total=$(grep -c "Failed password" "$LOG" || true)
echo "Total failed password attempts: $total"
echo
echo "--- Top source IPs ---"
grep "Failed password" "$LOG" | grep -oE 'from [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' \
    | awk '{print $2}' | sort | uniq -c | sort -rn | head -10 || true
echo
echo "--- Top targeted usernames ---"
grep "Failed password" "$LOG" | grep -oE 'for (invalid user )?[A-Za-z0-9._-]+' \
    | awk '{print $NF}' | sort | uniq -c | sort -rn | head -10 || true
echo
echo "--- Most recent 5 attempts ---"
grep "Failed password" "$LOG" | tail -5 || true
