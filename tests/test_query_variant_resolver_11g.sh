#!/usr/bin/env bash
# Valida que el Query Variant Resolver encuentre una variante compatible para Oracle 11g
# (representado como 11.2, Oracle 11gR2) en cada logical query que declara cobertura para esa
# version, y que NO encuentre match para los que legitimamente no la cubren (docs/QUERY_VARIANTS.md,
# config/capability-matrix.yaml).
#
# PHASE 6 — FINAL PDB IDENTITY & PATCH-LEVEL RESOLVER HARDENING (# 21, # 24 del prompt): usa
# scripts/lib/version.sh en vez de un vernum() local — mismo criterio que test_query_variant_
# resolver_10g.sh.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/lib/version.sh"
FAIL=0
TARGET="11.2"
# CHG-ESTACK-B7-SECURITY-COVERAGE-001: variantes explícitas para las queries de TDE (11.2+), versiones de password (11.1+)
# y Data Redaction (12.1+), coherentes con su supported_oracle_versions.
EXPECTED_UNSUPPORTED="Q-CDB-PDB-STATE-001 Q-CDB-PDB-SAVED-STATE-001 Q-CDB-PLUGIN-VIOLATIONS-001 Q-DICT-VERIFY-001 Q-DICT-VERIFY-002 Q-DICT-VERIFY-003 Q-DICT-VERIFY-004 Q-DICT-VERIFY-005 Q-DICT-VERIFY-006 Q-DICT-VERIFY-007 Q-SEC-UNIFIED-AUDIT-TRAIL-001 Q-SEC-UNIFIED-AUDIT-POLICIES-001 Q-SEC-DATA-REDACTION-POLICIES-001 Q-SEC-TDE-MASTER-KEYS-001 Q-CDB-LOCKDOWN-001 Q-CDB-RESOURCE-MANAGER-001 Q-ORA-ALERTLOG-SUMMARY-001 Q-NET-LISTENER-LOG-SUMMARY-001"
# CHG-ESTACK-E-OS-ALERT-LISTENER-001: V$DIAG_ALERT_EXT está documentada desde 12.2 y V$LISTENER_NETWORK desde 11.2; antes, el
# respaldo es el script de SO certificado (os.get_alert_log_error_summary, os.get_listener_status).
# CHG-ESTACK-ORA19C-LAB-006: Q-DICT-VERIFY-00N se generan desde views.yaml SÓLO para 19c (la lista embebida
# depende de la versión); otra versión requiere su propia variante generada (CHG-REQ-LAB-MULTIVERSION).

for f in $(grep -rl '^variants:' "$ROOT/queries" --include='Q-*.md' 2>/dev/null); do
  qid=$(grep -m1 '^query_id:' "$f" | awk '{print $2}')
  ranges=$(grep -oE 'oracle_versions: \{min: "[^"]+", max: [^}]+\}' "$f")
  match=0
  while IFS= read -r r; do
    m=$(echo "$r" | grep -oE 'min: "[^"]+"' | grep -oE '"[^"]+"' | tr -d '"')
    x=$(echo "$r" | grep -oE 'max: [^}]+' | sed -E 's/max: *"?//; s/"?$//')
    if version_in_range "$TARGET" "$m" "$x"; then match=1; fi
  done <<< "$ranges"

  is_expected_unsupported=0
  for u in $EXPECTED_UNSUPPORTED; do [ "$u" = "$qid" ] && is_expected_unsupported=1; done

  if [ "$match" -eq 1 ] && [ "$is_expected_unsupported" -eq 0 ]; then
    echo "[PASS] $qid — el Resolver encuentra una variante compatible para 11g"
  elif [ "$match" -eq 0 ] && [ "$is_expected_unsupported" -eq 1 ]; then
    echo "[PASS] $qid — sin variante para 11g, esperado (capability UNSUPPORTED/PARTIALLY_SUPPORTED documentado)"
  else
    echo "[FAIL] $qid — match=$match, esperado unsupported=$is_expected_unsupported (inconsistente con config/capability-matrix.yaml)"
    FAIL=1
  fi
done

exit $FAIL
