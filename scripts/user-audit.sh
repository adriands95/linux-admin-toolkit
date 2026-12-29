#!/usr/bin/env bash
# user-audit.sh - List human user accounts, their shells, sudo access, and last login.
# Usage: sudo ./user-audit.sh
set -euo pipefail

echo "=== Human User Accounts (UID >= 1000) ==="
printf "%-16s %-8s %-18s %-10s %s\n" "USER" "UID" "SHELL" "SUDO" "LAST LOGIN"
while IFS=: read -r user _ uid _ _ _ shell; do
    if [[ "$uid" -ge 1000 && "$uid" -lt 65534 ]]; then
        if id -nG "$user" 2>/dev/null | grep -qw sudo; then sudo_access="yes"; else sudo_access="no"; fi
        last_login=$(lastlog -u "$user" 2>/dev/null | awk 'NR==2 {print $4, $5, $6, $9}')
        [[ "$last_login" == *"Never"* || -z "$last_login" ]] && last_login="never"
        printf "%-16s %-8s %-18s %-10s %s\n" "$user" "$uid" "$shell" "$sudo_access" "$last_login"
    fi
done < /etc/passwd
echo
echo "=== Accounts With UID 0 (should only be root) ==="
awk -F: '$3 == 0 {print $1}' /etc/passwd
echo
echo "=== Users With Empty Passwords ==="
if [[ $EUID -eq 0 ]]; then
    awk -F: '$2 == "" {print $1}' /etc/shadow || true
    echo "(none listed above = good)"
else
    echo "Run with sudo to check /etc/shadow."
fi
