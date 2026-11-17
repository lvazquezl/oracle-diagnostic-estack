#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_alert_log_error_summary (Linux).
# Fallback when the alert log cannot be read through SQL (11g, 12.1, or no access to V$DIAG_ALERT_EXT).
# Run it as the Oracle software owner (never root), with ORACLE_BASE set. It reads the last 50000 lines of the alert log
# of the oldest ora_pmon_ instance and prints, as CSV on stdout, how many times each ORA- code appears, plus an ALL row
# (lines with any ORA- code). Only codes and counts leave the host: never the message text. Changes nothing.
set -u
export LC_ALL=C
echo "error_code,occurrences,lines_scanned"
pid=$(pgrep -o -f '^ora_pmon_' 2>/dev/null)
sid=""
if [ -n "$pid" ]; then
  sid=$(ps -o args= -p "$pid" | sed -n 's/^ora_pmon_\([A-Za-z0-9_+$#-]*\).*/\1/p')
fi
if [ -n "$sid" ] && [ -n "${ORACLE_BASE:-}" ]; then
  for log in "$ORACLE_BASE"/diag/rdbms/*/"$sid"/trace/alert_"$sid".log; do
    if [ -r "$log" ]; then
      lines=$(tail -n 50000 "$log" | wc -l | awk '{print $1}')
      total=$(tail -n 50000 "$log" | grep -c -E 'ORA-[0-9]{5}')
      echo "ALL,$total,$lines"
      tail -n 50000 "$log" | grep -o -E 'ORA-[0-9]{5}' | sort | uniq -c | sort -rn | head -n 199 | awk -v l="$lines" '{print $2 "," $1 "," l}'
      exit 0
    fi
  done
fi
echo "ALL,0,0"
