#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_time_sync_status (Linux).
# Any unprivileged user may run it. It detects the running time daemon with pgrep, asks timedatectl whether the clock
# is synchronized and, with chronyd, reads the current offset from "chronyc -n tracking" (a read-only query).
# Prints one CSV row to stdout; changes nothing.
set -u
export LC_ALL=C
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
svc="none"
for d in chronyd ntpd systemd-timesyncd; do
  if pgrep -x "$d" >/dev/null 2>&1; then svc="$d"; break; fi
done
sync="UNKNOWN"
if command -v timedatectl >/dev/null 2>&1; then
  case "$(timedatectl show -p NTPSynchronized --value 2>/dev/null)" in
    yes) sync="YES" ;;
    no) sync="NO" ;;
  esac
fi
offset=""
if [ "$svc" = "chronyd" ] && command -v chronyc >/dev/null 2>&1; then
  offset=$(chronyc -n tracking 2>/dev/null | awk '/^System time/ {v = $4 * 1000; if ($6 == "slow") v = -v; printf "%.3f", v}')
fi
echo "observed_at_utc,time_sync_service,synchronized,offset_ms"
echo "$now,$svc,$sync,$offset"
