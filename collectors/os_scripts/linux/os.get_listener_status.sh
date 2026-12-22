#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_listener_status (Linux).
# Run it as the owner of the listener (the Grid Infrastructure owner when the listener runs from the Grid home; never
# root), with lsnrctl of that home in PATH. It runs only "lsnrctl status" for the default listener and prints one CSV
# row to stdout: whether it answers, how many services and endpoints it has and how many endpoints use TCPS.
# Addresses, ports, hosts and service names are counted, never printed. Changes nothing.
set -u
export LC_ALL=C
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
up="UNKNOWN"
services=""
endpoints=""
tcps=""
if command -v lsnrctl >/dev/null 2>&1; then
  out=$(lsnrctl status 2>&1)
  if printf '%s\n' "$out" | grep -q '^STATUS of the LISTENER'; then
    up="YES"
    services=$(printf '%s\n' "$out" | grep -c '^Service "')
    eps=$(printf '%s\n' "$out" | awk '/^Listening Endpoints Summary/ {f = 1} /^(Services Summary|The listener supports)/ {f = 0} f')
    endpoints=$(printf '%s\n' "$eps" | grep -c -i '(PROTOCOL=')
    tcps=$(printf '%s\n' "$eps" | grep -c -i '(PROTOCOL=tcps)')
  elif printf '%s\n' "$out" | grep -q -E 'TNS-1254[1-2]|TNS-12560|TNS-00511'; then
    up="NO"
  fi
fi
echo "observed_at_utc,listener_up,services_registered,endpoints,tcps_endpoints"
echo "$now,$up,$services,$endpoints,$tcps"
