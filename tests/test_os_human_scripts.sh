#!/usr/bin/env bash
# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS scripts for the human route and lot E SQL (no Oracle, no host access).
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
PYTHONDONTWRITEBYTECODE=1 python3 -m tests.p21.check_os_human_scripts 2>&1 | tee "$LOG" | grep --line-buffered -E '^\[(PASS|FAIL|SKIP)\]|checks OK|Error'
RC=${PIPESTATUS[0]}
if [ "$RC" -ne 0 ]; then
  tail -n 40 "$LOG"
  echo "[FAIL] check_os_human_scripts (exit $RC)"
  exit 1
fi
echo "[PASS] check_os_human_scripts"
exit 0
