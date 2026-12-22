#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_process_limits (Linux).
# Run it as the Oracle software owner (never root). It only reads /proc and /sys/fs/cgroup and prints one CSV row
# to stdout: the effective "Max processes" limit of the oldest ora_pmon_ process and how much of it the owner uses.
# It changes nothing and sends nothing over the network.
set -u
export LC_ALL=C
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
pct=""
src="unknown"
pid=$(pgrep -o -f '^ora_pmon_' 2>/dev/null)
if [ -n "$pid" ] && [ -r "/proc/$pid/limits" ] && [ -r "/proc/$pid/status" ]; then
  uid=$(awk '/^Uid:/ {print $2}' "/proc/$pid/status")
  lim=$(awk '/^Max processes/ {print $3}' "/proc/$pid/limits")
  case "$lim" in
    ''|*[!0-9]*) lim="" ;;
  esac
  if [ -n "$lim" ] && [ "$lim" -gt 0 ]; then
    used=$(ps -e -L -o uid= 2>/dev/null | awk -v u="$uid" '$1 == u {n++} END {print n + 0}')
    pct=$(awk -v a="$used" -v b="$lim" 'BEGIN {printf "%.1f", a * 100 / b}')
    src="rlimit_nproc"
  else
    cg=$(awk -F: '$2 == "pids" || $2 == "" {print $3; exit}' "/proc/$pid/cgroup" 2>/dev/null)
    for dir in "/sys/fs/cgroup$cg" "/sys/fs/cgroup/pids$cg"; do
      if [ -n "$cg" ] && [ -r "$dir/pids.max" ] && [ -r "$dir/pids.current" ]; then
        max=$(cat "$dir/pids.max")
        cur=$(cat "$dir/pids.current")
        case "$max$cur" in
          ''|*[!0-9]*) ;;
          *) pct=$(awk -v a="$cur" -v b="$max" 'BEGIN {printf "%.1f", a * 100 / b}'); src="cgroup_pids_max" ;;
        esac
        break
      fi
    done
  fi
fi
echo "observed_at_utc,nproc_utilization_percent,limit_source"
echo "$now,$pct,$src"
