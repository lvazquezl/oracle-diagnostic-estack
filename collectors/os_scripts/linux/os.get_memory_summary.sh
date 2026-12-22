#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_memory_summary (Linux).
# Any unprivileged user may run it. It reads /proc/meminfo and the transparent hugepage setting under /sys and prints
# one CSV row to stdout: memory and swap in MB and percent, HugePages and THP. Changes nothing.
set -u
export LC_ALL=C
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
row=",,,,,,"
if [ -r /proc/meminfo ]; then
  row=$(awk '
  /^MemTotal:/        {mt = $2}
  /^MemAvailable:/    {ma = $2}
  /^SwapTotal:/       {st = $2}
  /^SwapFree:/        {sf = $2}
  /^HugePages_Total:/ {ht = $2}
  /^HugePages_Free:/  {hf = $2}
  /^Hugepagesize:/    {hs = $2}
  END {
    map = (mt > 0 && ma != "") ? sprintf("%.1f", ma * 100 / mt) : ""
    sup = (st > 0) ? sprintf("%.1f", (st - sf) * 100 / st) : ((st == 0 && st != "") ? "0.0" : "")
    printf "%d,%s,%d,%s,%s,%s,%s", mt / 1024, map, st / 1024, sup, ht, hf, hs
  }' /proc/meminfo)
fi
thp="not_applicable"
if [ -r /sys/kernel/mm/transparent_hugepage/enabled ]; then
  thp=$(sed -n 's/.*\[\([a-z]*\)\].*/\1/p' /sys/kernel/mm/transparent_hugepage/enabled)
  case "$thp" in
    always|madvise|never) ;;
    *) thp="unknown" ;;
  esac
fi
echo "observed_at_utc,mem_total_mb,mem_available_percent,swap_total_mb,swap_used_percent,hugepages_total,hugepages_free,hugepage_size_kb,thp_enabled"
echo "$now,$row,$thp"
