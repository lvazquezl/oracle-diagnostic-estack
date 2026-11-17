---
query_id: Q-NET-LISTENER-LOG-SUMMARY-001
version: 1.0.0

domain: network
purpose: Resumen del log del listener en los últimos 7 días leído por SQL (V$DIAG_ALERT_EXT, componente tnslsnr) — conteo por código TNS- y fila ALL de volumen; nunca el texto, la IP ni el host del cliente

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
  - variant_id: Q-NET-LISTENER-LOG-SUMMARY-001-V1
    label: diag_alert_ext_12_2plus
    oracle_versions: {min: "12.2", max: "23.0"}
    container_scope: ANY_CONTAINER
    sql_block: "Variant V1 (diag_alert_ext_12_2plus, 12.2–23.0: V$DIAG_ALERT_EXT tnslsnr)"

tests: [tests/test_no_write_operations.sh, tests/test_query_limits.sh, tests/test_collector_factory.sh, tests/test_os_human_scripts.sh]
status: active
---

# Statement / procedure (read-only) — Variant V1 (diag_alert_ext_12_2plus, 12.2–23.0: V$DIAG_ALERT_EXT tnslsnr)

```sql
SELECT CASE WHEN GROUPING(e.error_code) = 1 THEN 'ALL' ELSE e.error_code END AS error_code,
       SUM(CASE WHEN e.age_hours <= 24 THEN 1 ELSE 0 END) AS messages_24h,
       COUNT(*) AS messages_7d,
       ROUND(MIN(e.age_hours), 1) AS hours_since_last,
       COUNT(DISTINCT e.adr_home) AS adr_homes
FROM  (SELECT d.error_code, d.adr_home,
              EXTRACT(DAY FROM d.age) * 24 + EXTRACT(HOUR FROM d.age) + EXTRACT(MINUTE FROM d.age) / 60 AS age_hours
       FROM  (SELECT REGEXP_SUBSTR(a.message_text, 'TNS-[0-9]{5}') AS error_code,
                     a.adr_home,
                     SYSTIMESTAMP - a.originating_timestamp AS age
              FROM   v$diag_alert_ext a
              WHERE  a.component_id = 'tnslsnr'
              AND    a.originating_timestamp > SYSTIMESTAMP - INTERVAL '7' DAY) d) e
GROUP  BY ROLLUP (e.error_code)
HAVING GROUPING(e.error_code) = 1 OR e.error_code IS NOT NULL
ORDER  BY GROUPING(e.error_code) DESC, COUNT(*) DESC, 1
```

# Notes by version

`V$DIAG_ALERT_EXT` desde 12.2. En 11g y 12.1 el respaldo es el script de SO `os.get_listener_status`.

# Notes by platform

La vista sólo ve el log del listener cuando su ADR home está bajo el mismo `diagnostic_dest` de la instancia. Con Grid Infrastructure el listener suele correr desde el home de Grid, con otro `ADR_BASE`, y entonces la fila `ALL` sale en 0. Eso significa "no visible por SQL", nunca "sin errores": el especialista pide `os.get_listener_status`.

# Container / role scope notes

El log del listener no pertenece a un contenedor; se lee desde `CDB$ROOT`.

# Cost classification rationale

`MEDIUM`: el log del listener registra cada conexión y puede ser grande; el filtro de 7 días acota las filas, no la lectura. `timeout_seconds` es 60.

# License notes

Ninguna.

# Sanitization notes

Sólo sale el primer código `TNS-NNNNN` de cada mensaje y conteos. El texto del mensaje lleva IPs, hosts, programas y usuarios del cliente: nunca sale de la base. `messages_24h` de la fila `ALL` aproxima el volumen de conexiones.

# Evolution via `/change query`

1.0.0 CHG-ESTACK-E-OS-ALERT-LISTENER-001: creación (lote E, listener por SQL).
