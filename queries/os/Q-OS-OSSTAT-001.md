---
query_id: Q-OS-OSSTAT-001
version: 1.0.0

domain: os
purpose: Estadísticas del host vistas por la instancia (V$OSSTAT) — CPUs, memoria física y libre, swap, carga y tiempos de CPU acumulados desde el arranque; lista cerrada de estadísticas

supported_oracle_versions: [10g, 11g, 12c, 18c, 19c, 21c, 23ai]
supported_os: [todas]
supported_architectures: [Standalone, RAC]

container_scope: ANY_CONTAINER
database_role_scope: ANY

objects_accessed: [V$OSSTAT]
privileges_required: [SELECT on V$OSSTAT]

risk_class: R0
cost_class: LOW

timeout_seconds: 10
max_rows: 30
max_output_bytes: 8192

sensitivity: LOW
sanitization_required: true

license_requirements: none

execution_mode: READ_ONLY

variants:
  - variant_id: Q-OS-OSSTAT-001-V1
    label: all_versions
    oracle_versions: {min: "10.2", max: "23.0"}
    container_scope: ANY_CONTAINER
    sql_block: "Variant V1 (all_versions, 10.2–23.0: V$OSSTAT)"

tests: [tests/test_no_write_operations.sh, tests/test_query_limits.sh, tests/test_collector_factory.sh]
status: active
---

# Statement / procedure (read-only) — Variant V1 (all_versions, 10.2–23.0: V$OSSTAT)

```sql
SELECT o.stat_name, o.value AS stat_value, o.cumulative
FROM   v$osstat o
WHERE  o.stat_name IN ('NUM_CPUS', 'NUM_CPU_CORES', 'NUM_CPU_SOCKETS', 'NUM_LCPUS', 'NUM_VCPUS',
                       'PHYSICAL_MEMORY_BYTES', 'FREE_MEMORY_BYTES', 'INACTIVE_MEMORY_BYTES', 'SWAP_FREE_BYTES',
                       'LOAD', 'BUSY_TIME', 'IDLE_TIME', 'IOWAIT_TIME', 'SYS_TIME', 'USER_TIME',
                       'RSRC_MGR_CPU_WAIT_TIME', 'VM_IN_BYTES', 'VM_OUT_BYTES')
ORDER  BY o.stat_name
```

# Notes by version

`V$OSSTAT` y su columna `CUMULATIVE` existen desde 10.2. Las estadísticas disponibles dependen de la versión y la plataforma: una que no aparece es "no reportada por la plataforma", nunca 0.

# Notes by platform

Linux reporta `FREE_MEMORY_BYTES`, `INACTIVE_MEMORY_BYTES` y `SWAP_FREE_BYTES`; otras plataformas reportan subconjuntos. `VM_IN_BYTES`/`VM_OUT_BYTES` son paginación de swap acumulada desde el arranque. HugePages, THP y límites de procesos no están en `V$OSSTAT`: salen de los scripts de SO del lote E.

# Container / role scope notes

Describe el host de la instancia; en RAC, el de la instancia a la que se conecta el gateway.

# Cost classification rationale

`LOW`: vista en memoria de pocas filas.

# License notes

Ninguna (`V$OSSTAT` no es parte del Diagnostics Pack; `DBA_HIST_OSSTAT` sí, y no se usa).

# Sanitization notes

`stat_name` es una lista cerrada (enum) y `stat_value` es numérico. Los tiempos son centésimas de segundo acumuladas desde el arranque: el porcentaje de CPU ocupada se deriva como `BUSY_TIME / (BUSY_TIME + IDLE_TIME)` y describe el promedio desde el arranque, no el momento actual.

# Evolution via `/change query`

1.0.0 CHG-ESTACK-E-OS-ALERT-LISTENER-001: creación (lote E, host visto desde la base).
