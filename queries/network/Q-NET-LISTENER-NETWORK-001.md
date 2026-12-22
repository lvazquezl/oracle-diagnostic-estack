---
query_id: Q-NET-LISTENER-NETWORK-001
version: 1.0.0

domain: network
purpose: Registro de la instancia en los listeners (V$LISTENER_NETWORK) — conteo por tipo (local, remoto, servicio) y protocolo (TCP, TCPS, IPC); nunca la dirección, el puerto ni el nombre del servicio

supported_oracle_versions: [11g, 12c, 18c, 19c, 21c, 23ai]
supported_os: [todas]
supported_architectures: [Standalone, RAC]

container_scope: ANY_CONTAINER
database_role_scope: ANY

objects_accessed: [V$LISTENER_NETWORK]
privileges_required: [SELECT on V$LISTENER_NETWORK]

risk_class: R0
cost_class: LOW

timeout_seconds: 15
max_rows: 50
max_output_bytes: 8192

sensitivity: LOW
sanitization_required: true

license_requirements: none

execution_mode: READ_ONLY

variants:
  - variant_id: Q-NET-LISTENER-NETWORK-001-V1
    label: listener_network_11_2plus
    oracle_versions: {min: "11.2", max: "23.0"}
    container_scope: ANY_CONTAINER
    sql_block: "Variant V1 (listener_network_11_2plus, 11.2–23.0: V$LISTENER_NETWORK)"

tests: [tests/test_no_write_operations.sh, tests/test_query_limits.sh, tests/test_collector_factory.sh]
status: active
---

# Statement / procedure (read-only) — Variant V1 (listener_network_11_2plus, 11.2–23.0: V$LISTENER_NETWORK)

```sql
SELECT n.listener_type, n.protocol, COUNT(*) AS entries
FROM  (SELECT CASE l.type WHEN 'LOCAL LISTENER' THEN 'LOCAL_LISTENER'
                          WHEN 'REMOTE LISTENER' THEN 'REMOTE_LISTENER'
                          WHEN 'SERVICE NAME' THEN 'SERVICE_NAME'
                          ELSE 'OTHER' END AS listener_type,
              CASE WHEN l.type = 'SERVICE NAME' THEN 'NONE'
                   WHEN REPLACE(UPPER(l.value), ' ', '') LIKE '%(PROTOCOL=TCPS)%' THEN 'TCPS'
                   WHEN REPLACE(UPPER(l.value), ' ', '') LIKE '%(PROTOCOL=TCP)%' THEN 'TCP'
                   WHEN REPLACE(UPPER(l.value), ' ', '') LIKE '%(PROTOCOL=IPC)%' THEN 'IPC'
                   ELSE 'OTHER' END AS protocol
       FROM   v$listener_network l) n
GROUP  BY n.listener_type, n.protocol
ORDER  BY 1, 2
```

# Notes by version

`V$LISTENER_NETWORK` desde 11.2.

# Notes by platform

Ninguna: describe lo que la instancia registra (`LOCAL_LISTENER`, `REMOTE_LISTENER` y servicios), no el estado del proceso listener. El estado del listener (arriba o abajo, servicios que realmente atiende) sale del script de SO `os.get_listener_status`.

# Container / role scope notes

Desde `CDB$ROOT` incluye los servicios de las PDB.

# Cost classification rationale

`LOW`: vista en memoria de pocas filas.

# License notes

Ninguna.

# Sanitization notes

`VALUE` (direcciones, puertos, hosts, nombres de servicio) nunca sale de la base: sólo el tipo, el protocolo como palabra cerrada y el conteo. `TCPS` en 0 es un dato de seguridad (sin cifrado de transporte en el registro).

# Evolution via `/change query`

1.0.0 CHG-ESTACK-E-OS-ALERT-LISTENER-001: creación (lote E, registro en el listener).
