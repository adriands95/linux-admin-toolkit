# Linux Admin Toolkit

A collection of Bash scripts for routine Linux system administration tasks: host inventory, account auditing, authentication log review, service health checks, disk usage reporting, and rotated log cleanup. Written for and used in a home lab running Ubuntu Server, the same environment that hosts a self-hosted osTicket help desk.

Each script is standalone, takes optional arguments with sensible defaults, and prints a plain-text report suitable for terminal review or redirection to a file.

## Scripts

| Script | Purpose |
| --- | --- |
| `scripts/system-info.sh` | Hostname, OS, kernel, uptime, CPU, memory, disk, and load average summary |
| `scripts/user-audit.sh` | Human accounts (UID 1000+), shells, sudo membership, last login, UID 0 accounts, and empty-password check |
| `scripts/failed-login-report.sh` | Failed SSH password attempts from the auth log, grouped by source IP and targeted username |
| `scripts/service-health.sh` | Active/enabled state of key services plus any failed systemd units |
| `scripts/disk-usage-report.sh` | Filesystem usage, largest directories under a path, and largest log files |
| `scripts/log-cleanup.sh` | Finds rotated logs older than a given age; dry run by default, deletes only with `--apply` |

## Usage

```bash
chmod +x scripts/*.sh

# Host summary
./scripts/system-info.sh

# Account audit (sudo required for the empty-password check)
sudo ./scripts/user-audit.sh

# Failed SSH logins, default log or a rotated one
sudo ./scripts/failed-login-report.sh
sudo ./scripts/failed-login-report.sh /var/log/auth.log.1

# Service health, defaults or a custom list
./scripts/service-health.sh
./scripts/service-health.sh ssh apache2 mysql

# Disk report for a specific path
./scripts/disk-usage-report.sh /var 15

# Preview rotated logs older than 30 days, then delete
./scripts/log-cleanup.sh 30
sudo ./scripts/log-cleanup.sh 30 --apply
```

## Design Notes

- **Safe by default.** The only destructive script, `log-cleanup.sh`, runs as a dry run unless `--apply` is passed explicitly. Everything else is read-only.
- **Strict mode.** Every script uses `set -euo pipefail` so failures surface immediately instead of producing partial or misleading reports.
- **Standard tools only.** Scripts rely on core utilities (`awk`, `grep`, `du`, `df`, `systemctl`, `lastlog`) available on a stock Ubuntu Server install. No external dependencies.
- **Least privilege.** Scripts run unprivileged where possible and state clearly when sudo is needed, such as reading `/etc/shadow` or `/var/log/auth.log`.

## Environment

- Ubuntu Server (home lab virtual machine)
- Bash 5.x
- systemd

## Skills Demonstrated

- Bash scripting: functions of argument parsing, conditionals, loops, arrays, pipelines, and text processing with `awk`, `grep`, and `sort`
- Linux account administration and security auditing (UID ranges, sudo group membership, password status)
- Authentication log analysis for brute-force detection
- systemd service management and failed-unit triage
- Disk capacity management and log rotation hygiene
