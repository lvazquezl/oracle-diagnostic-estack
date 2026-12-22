#!/usr/bin/env bash
# Valida que el Query Variant Resolver encuentre una variante compatible para Oracle 10g
# en cada logical query que declara cobertura para esa version, y que NO encuentre match para los
# que legitimamente no la cubren (docs/QUERY_VARIANTS.md, config/capability-matrix.yaml).
#
# PHASE 6 — FINAL PDB IDENTITY & PATCH-LEVEL RESOLVER HARDENING (# 21, # 24 del prompt): usa
# scripts/lib/version.sh (compartida con tests/test_sql_static_validator.sh y los tests de
# saved-state) en vez de un vernum() local — evita el anti-patrón "tests PASS, resolver capability
# missing" nombrado explícitamente en ese prompt.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/lib/version.sh"
FAIL=0
TARGET="10.2"
# CHG-ESTACK-B7-SECURITY-COVERAGE-001: variantes explícitas para las queries de TDE (11.2+), versiones de password (11.1+)
# y Data Redaction (12.1+), coherentes con su supported_oracle_versions.
EXPECTED_UNSUPPORTED="Q-DISC-RAC-001 Q-DISC-ASM-001 Q-RAC-TOPOLOGY-001 Q-RAC-SERVICES-001 Q-CDB-PDB-STATE-001 Q-CDB-PDB-SAVED-STATE-001 Q-CDB-PLUGIN-VIOLATIONS-001 Q-SEC-DEFAULT-ACCOUNTS-001 Q-DICT-VERIFY-001 Q-DICT-VERIFY-002 Q-DICT-VERIFY-003 Q-DICT-VERIFY-004 Q-DICT-VERIFY-005 Q-DICT-VERIFY-006 Q-DICT-VERIFY-007 Q-DISC-ARCHITECTURE-001 Q-SEC-UNIFIED-AUDIT-TRAIL-001 Q-SEC-UNIFIED-AUDIT-POLICIES-001 Q-ASM-TOPOLOGY-001 Q-SEC-DATA-REDACTION-POLICIES-001 Q-SEC-ENCRYPTED-TABLESPACES-001 Q-SEC-TDE-WALLET-001 Q-SEC-PASSWORD-VERSIONS-001 Q-SEC-TDE-MASTER-KEYS-001 Q-CDB-LOCKDOWN-001 Q-CDB-RESOURCE-MANAGER-001 Q-ASM-DISKS-001 Q-ORA-AUTOTASK-001 Q-ORA-ALERTLOG-SUMMARY-001 Q-NET-LISTENER-LOG-SUMMARY-001 Q-NET-LISTENER-NETWORK-001"
# CHG-ESTACK-E-OS-ALERT-LISTENER-001: V$DIAG_ALERT_EXT está documentada desde 12.2 y V$LISTENER_NETWORK desde 11.2; antes, el
# respaldo es el script de SO certificado (os.get_alert_log_error_summary, os.get_listener_status).
# CHG-ESTACK-C-NEW-QUERIES-001: AutoTask (DBA_AUTOTASK_*) existe desde 11.1; en 10g la recolección automática es un job del Scheduler.
# CHG-ESTACK-ASSESSMENT-ACCURACY-001: Q-ASM-TOPOLOGY-001 pasó a variante explícita 11.1+ (ya declaraba supported_oracle_versions desde 11g).
# CHG-ESTACK-PDB-COVERAGE-001: Q-SEC-UNIFIED-AUDIT-TRAIL-001 y Q-SEC-UNIFIED-AUDIT-POLICIES-001 pasaron de implicit_full_range
# (12.1+) a variantes explícitas; la auditoría unificada no existe antes de 12.1.
# CHG-ESTACK-DISC-ARCHITECTURE-001: piso 11.2 (como Q-DISC-RAC-001).
# CHG-ESTACK-ORA19C-LAB-006: Q-DICT-VERIFY-00N se generan desde views.yaml SÓLO para 19c (la lista embebida
# depende de la versión); otra versión requiere su propia variante generada (CHG-REQ-LAB-MULTIVERSION).
# Q-SEC-DEFAULT-ACCOUNTS-001 agregada por PHASE 8 — SECURITY QUERY COMPATIBILITY, ORACLE NET
# EVIDENCE & STATIC VALIDATOR HARDENING: pasó de implicit_full_range (fuera del alcance de este
# test, que sólo itera queries con 'variants:' explícito) a variants explícitas (legacy_11g
# 11.0-11.2 / modern_12plus 12.1-23.0) al dividirse por el boundary real de ORACLE_MAINTAINED.
# DBA_USERS_WITH_DEFPWD no existe en 10g (verificado WebSearch) — 10g sigue legítimamente
# UNSUPPORTED para esta query, documentado desde su creación ("not_certified_queries" en el
# propio archivo).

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
    echo "[PASS] $qid — el Resolver encuentra una variante compatible para 10g"
  elif [ "$match" -eq 0 ] && [ "$is_expected_unsupported" -eq 1 ]; then
    echo "[PASS] $qid — sin variante para 10g, esperado (capability UNSUPPORTED/PARTIALLY_SUPPORTED documentado)"
  else
    echo "[FAIL] $qid — match=$match, esperado unsupported=$is_expected_unsupported (inconsistente con config/capability-matrix.yaml)"
    FAIL=1
  fi
done

exit $FAIL
