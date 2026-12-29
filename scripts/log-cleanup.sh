#!/usr/bin/env bash
# log-cleanup.sh - Find (and optionally delete) rotated logs older than N days.
# Usage: ./log-cleanup.sh [days] [--apply]
# Default: 30 days, dry run. Nothing is deleted without --apply.
set -euo pipefail

DAYS=30
APPLY=false
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=true ;;
        ''|*[!0-9]*) echo "Usage: $0 [days] [--apply]" >&2; exit 1 ;;
        *) DAYS="$arg" ;;
    esac
done

echo "=== Rotated logs older than $DAYS days ==="
mapfile -t files < <(find /var/log -type f \( -name '*.gz' -o -name '*.[0-9]' \) -mtime +"$DAYS" 2>/dev/null)
if [[ ${#files[@]} -eq 0 ]]; then
    echo "None found."
    exit 0
fi
printf '%s\n' "${files[@]}"
total=$(du -ch "${files[@]}" 2>/dev/null | tail -1 | cut -f1)
echo
echo "Files: ${#files[@]}  Total size: $total"

if $APPLY; then
    echo "Deleting..."
    rm -f "${files[@]}"
    echo "Done."
else
    echo "Dry run only. Re-run with --apply to delete."
fi
