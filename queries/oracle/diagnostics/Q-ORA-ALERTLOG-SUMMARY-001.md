---
query_id: Q-ORA-ALERTLOG-SUMMARY-001
version: 1.0.0

domain: oracle
purpose: Resumen del alert log de la instancia en los últimos 7 días leído por SQL (V$DIAG_ALERT_EXT) — conteo por código ORA- y fila ALL de volumen total; nunca el texto del mensaje

supported_oracle_versions: [12c, 18c, 19c, 21c, 23ai]
supported_os: [todas]
supported_architectures: [Standalone, RAC]

container_scope: ANY_CONTAINER
database_role_scope: ANY

objects_accessed: [V$DIAG_ALERT_EXT]
privileges_required: [SELECT on V$DIAG_ALERT_EXT]

risk_class: R0
cost_class: MEDIUM

timeout_seconds: 60
max_rows: 200
max_output_bytes: 65536

sensitivity: LOW
sanitization_required: true

license_requirements: none

execution_mode: READ_ONLY

variants:
  - variant_id: Q-ORA-ALERTLOG-SUMMARY-001-V1
    label: diag_alert_ext_12_2plus
    oracle_versions: {min: "12.2", max: "23.0"}
    container_scope: ANY_CONTAINER
    sql_block: "Variant V1 (diag_alert_ext_12_2plus, 12.2–23.0: V$DIAG_ALERT_EXT)"

tests: [tests/test_no_write_operations.sh, tests/test_query_limits.sh, tests/test_collector_factory.sh, tests/test_os_human_scripts.sh]
status: active
---

# Statement / procedure (read-only) — Variant V1 (diag_alert_ext_12_2plus, 12.2–23.0: V$DIAG_ALERT_EXT)

```sql
WITH e AS (SELECT d.error_code,
                  EXTRACT(DAY FROM d.age) * 24 + EXTRACT(HOUR FROM d.age) + EXTRACT(MINUTE FROM d.age) / 60 AS age_hours
           FROM  (SELECT REGEXP_SUBSTR(a.message_text, 'ORA-[0-9]{5}') AS error_code,
                         SYSTIMESTAMP - a.originating_timestamp AS age
                  FROM   v$diag_alert_ext a
                  WHERE  a.component_id = 'rdbms'
                  AND    a.originating_timestamp > SYSTIMESTAMP - INTERVAL '7' DAY) d)
SELECT 'ALL' AS error_code,
       NVL(SUM(CASE WHEN e.age_hours <= 24 THEN 1 ELSE 0 END), 0) AS messages_24h,
       COUNT(*) AS messages_7d,
       ROUND(MIN(e.age_hours), 1) AS hours_since_last
FROM   e
UNION ALL
SELECT e.error_code,
       SUM(CASE WHEN e.age_hours <= 24 THEN 1 ELSE 0 END),
       COUNT(*),
       ROUND(MIN(e.age_hours), 1)
FROM   e
WHERE  e.error_code IS NOT NULL
GROUP  BY e.error_code
ORDER  BY 3 DESC, 1
```

# Notes by version

Privilegio: `SELECT_CATALOG_ROLE` no cubre `V$DIAG_ALERT_EXT` en 19.32 (el lab respondió ORA-00942). Hace falta un grant explícito, que otorga el DBA: `GRANT SELECT ON SYS.V_$DIAG_ALERT_EXT TO <usuario de diagnóstico>` (`CONTAINER=ALL` en un usuario común). Sin él, el respaldo es el script de SO.

`V$DIAG_ALERT_EXT` está documentada desde 12.2; en 11g y 12.1 no se certifica y la query queda `UNSUPPORTED`. Ahí, el respaldo es el script de SO `os.get_alert_log_error_summary` ejecutado por el DBA (ver [docs/E_OS_ALERT_LISTENER.md](../../../docs/E_OS_ALERT_LISTENER.md)).

# Notes by platform

Ninguna: la vista lee el `log.xml` del ADR en cualquier plataforma.

# Container / role scope notes

Desde `CDB$ROOT` la vista muestra el alert log de la instancia completa; desde una PDB, sólo los mensajes de esa PDB. En 19c la vista no tiene `ADR_HOME` (el lab respondió ORA-00904), así que la query no puede separar homes: si la misma `diagnostic_dest` aloja otras bases, sus mensajes `rdbms` podrían sumarse y el especialista lo declara como limitación. Las edades se calculan con intervalos `TIMESTAMP WITH TIME ZONE`, sin depender de la zona horaria de la sesión.

# Cost classification rationale

`MEDIUM`: la vista lee el `log.xml` del ADR. El filtro de 7 días acota las filas, pero no evita leer el archivo; `timeout_seconds` es 60.

# License notes

Ninguna.

# Sanitization notes

Sólo sale el primer código `ORA-NNNNN` de cada mensaje (`error_code`, vocabulario de Oracle, `KEEP`) y conteos y horas calculados en la base. `MESSAGE_TEXT` nunca sale de la base: puede contener nombres de objetos, rutas, hosts o SQL. `ALL` cuenta todos los mensajes de la ventana, con o sin código: si vale 0, el alert log no es visible por SQL o no hubo mensajes, y nunca se concluye "sin errores".

# Evolution via `/change query`

1.0.0 CHG-ESTACK-E-OS-ALERT-LISTENER-001: creación; en el lab se retiró `ADR_HOME` (ORA-00904 en 19.32) y la fila `ALL` pasó de `ROLLUP` a un agregado sin `GROUP BY`, porque Oracle no genera el total de `ROLLUP` sobre cero filas y el log vacío devolvía 0 filas (lote E, alert log por SQL).
