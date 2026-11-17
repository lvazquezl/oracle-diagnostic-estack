#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_oracle_process_summary (Linux).
# Run it as the Oracle software owner (never root), with ORACLE_BASE set. It counts the processes of the owner of the
# oldest ora_pmon_ process and looks for process-creation failures (ORA-27300/27301/27302) in the last 20000 lines
# of that instance's alert log. Prints one CSV row to stdout; changes nothing.
set -u
export LC_ALL=C
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
count=""
fork=""
pid=$(pgrep -o -f '^ora_pmon_' 2>/dev/null)
if [ -n "$pid" ] && [ -r "/proc/$pid/status" ]; then
  uid=$(awk '/^Uid:/ {print $2}' "/proc/$pid/status")
  count=$(ps -e -o uid= 2>/dev/null | awk -v u="$uid" '$1 == u {n++} END {print n + 0}')
  sid=$(ps -o args= -p "$pid" | sed -n 's/^ora_pmon_\([A-Za-z0-9_+$#-]*\).*/\1/p')
  if [ -n "$sid" ] && [ -n "${ORACLE_BASE:-}" ]; then
    for log in "$ORACLE_BASE"/diag/rdbms/*/"$sid"/trace/alert_"$sid".log; do
      if [ -r "$log" ]; then
        if tail -n 20000 "$log" | grep -q -E 'ORA-2730[012]'; then fork="true"; else fork="false"; fi
        break
      fi
    done
  fi
fi
echo "observed_at_utc,fork_failures_observed,oracle_process_count"
echo "$now,$fork,$count"
