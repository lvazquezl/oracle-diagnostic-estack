---
query_id: Q-DICT-VERIFY-004
version: 1.0.0

domain: oracle
purpose: "Verificación del diccionario del e-stack contra el catálogo real (parte 4/7: PDB_PLUG_IN_VIOLATIONS.STATUS … V$BACKUP_DEVICE.DEVICE_TYPE) — la base compara y devuelve sólo discrepancias"

supported_oracle_versions: [19c]
supported_os: [todas]
supported_architectures: [standalone, rac]

container_scope: ANY_CONTAINER
database_role_scope: ANY

objects_accessed: [DBA_TAB_COLUMNS, DBA_SYNONYMS]
privileges_required: [SELECT on DBA_TAB_COLUMNS, SELECT on DBA_SYNONYMS]

risk_class: R0
cost_class: MEDIUM

timeout_seconds: 30
max_rows: 120
max_output_bytes: 16384

sensitivity: LOW
sanitization_required: true

license_requirements: none

execution_mode: READ_ONLY

# GENERADO por scripts/dict_verify/generate.py desde compatibility/oracle-dictionary/views.yaml — NO editar a mano.
# CHG-ESTACK-ORA19C-LAB-006. La lista embebida es la del diccionario para 19c; otra versión requiere su propia
# variante generada (CHG-REQ-LAB-MULTIVERSION).
variants:
  - variant_id: Q-DICT-VERIFY-004-V1
    label: oracle_19c
    oracle_versions: {min: "19.0", max: "19.0"}
    container_scope: ANY_CONTAINER
    sql_block: "Variant V1 (oracle_19c, generated)"

tests: [tests/test_no_write_operations.sh, tests/test_sql_static_validator.sh, tests/test_dict_verify_queries_match_dictionary.sh, tests/test_p15_oracle_lab_adapter.sh]
status: active
---

# Statement / procedure (read-only) — Variant V1 (oracle_19c, generated)

```sql
WITH s AS (SELECT 'PDB_PLUG_IN_VIOLATIONS.STATUS PDB_PLUG_IN_VIOLATIONS.TIME PDB_PLUG_IN_VIOLATIONS.TYPE PROXY_USERS.* PROXY_USERS.AUTHENTICATION PROXY_USERS.CLIENT PROXY_USERS.FLAGS PROXY_USERS.PROXY REDACTION_COLUMNS.* REDACTION_COLUMNS.COLUMN_NAME REDACTION_COLUMNS.FUNCTION_TYPE REDACTION_COLUMNS.OBJECT_NAME REDACTION_COLUMNS.OBJECT_OWNER REDACTION_POLICIES.* REDACTION_POLICIES.ENABLE REDACTION_POLICIES.OBJECT_NAME REDACTION_POLICIES.OBJECT_OWNER REDACTION_POLICIES.POLICY_NAME ROLE_ROLE_PRIVS.* ROLE_SYS_PRIVS.* ROLE_TAB_PRIVS.* STATS$SNAPSHOT.* STATS$SYSTEM_EVENT.* UNIFIED_AUDIT_TRAIL.* UNIFIED_AUDIT_TRAIL.ACTION_NAME UNIFIED_AUDIT_TRAIL.DBUSERNAME UNIFIED_AUDIT_TRAIL.EVENT_TIMESTAMP UNIFIED_AUDIT_TRAIL.OBJECT_NAME UNIFIED_AUDIT_TRAIL.OBJECT_SCHEMA UNIFIED_AUDIT_TRAIL.RETURN_CODE V$ACTIVE_INSTANCES.* V$ACTIVE_INSTANCES.CON_ID V$ACTIVE_INSTANCES.INST_NAME V$ACTIVE_INSTANCES.INST_NUMBER V$ACTIVE_SESSION_HISTORY.* V$ARCHIVED_LOG.* V$ARCHIVED_LOG.APPLIED V$ARCHIVED_LOG.ARCHIVED V$ARCHIVED_LOG.BACKUP_COUNT V$ARCHIVED_LOG.COMPLETION_TIME V$ARCHIVED_LOG.DELETED V$ARCHIVED_LOG.FIRST_TIME V$ARCHIVED_LOG.NAME V$ARCHIVED_LOG.NEXT_TIME V$ARCHIVED_LOG.RESETLOGS_CHANGE# V$ARCHIVED_LOG.SEQUENCE# V$ARCHIVED_LOG.STANDBY_DEST V$ARCHIVED_LOG.STATUS V$ARCHIVED_LOG.THREAD# V$ARCHIVE_DEST.* V$ARCHIVE_DEST.AFFIRM V$ARCHIVE_DEST.ARCHIVER V$ARCHIVE_DEST.DEST_ID V$ARCHIVE_DEST.DEST_NAME V$ARCHIVE_DEST.STATUS V$ARCHIVE_DEST.TARGET V$ARCHIVE_DEST.TRANSMIT_MODE V$ARCHIVE_DEST.VALID_NOW V$ARCHIVE_DEST_STATUS.* V$ARCHIVE_DEST_STATUS.DEST_ID V$ARCHIVE_DEST_STATUS.ERROR V$ARCHIVE_DEST_STATUS.RECOVERY_MODE V$ARCHIVE_DEST_STATUS.STATUS V$ARCHIVE_GAP.* V$ARCHIVE_GAP.HIGH_SEQUENCE# V$ARCHIVE_GAP.LOW_SEQUENCE# V$ARCHIVE_GAP.THREAD# V$ASM_CLIENT.* V$ASM_CLIENT.DB_NAME V$ASM_CLIENT.GROUP_NUMBER V$ASM_CLIENT.INSTANCE_NAME V$ASM_CLIENT.SOFTWARE_VERSION V$ASM_CLIENT.STATUS V$ASM_DISK.* V$ASM_DISK.FAILGROUP V$ASM_DISK.HEADER_STATUS V$ASM_DISK.MODE_STATUS V$ASM_DISK.MOUNT_STATUS V$ASM_DISK.PATH V$ASM_DISK.READ_ERRS V$ASM_DISK.STATE V$ASM_DISK.WRITE_ERRS V$ASM_DISKGROUP.* V$ASM_DISKGROUP_STAT.* V$ASM_DISK_STAT.* V$ASM_DISK_STAT.FAILGROUP V$ASM_DISK_STAT.GROUP_NUMBER V$ASM_DISK_STAT.HEADER_STATUS V$ASM_DISK_STAT.MODE_STATUS V$ASM_DISK_STAT.READ_ERRS V$ASM_DISK_STAT.STATE V$ASM_DISK_STAT.TOTAL_MB V$ASM_DISK_STAT.WRITE_ERRS V$ASM_OPERATION.* V$BACKUP_DATAFILE.* V$BACKUP_DATAFILE.BLOCKS V$BACKUP_DATAFILE.BLOCK_SIZE V$BACKUP_DATAFILE.CHECKPOINT_TIME V$BACKUP_DATAFILE.COMPLETION_TIME V$BACKUP_DATAFILE.FILE# V$BACKUP_DATAFILE.INCREMENTAL_LEVEL V$BACKUP_DATAFILE.USED_CHANGE_TRACKING V$BACKUP_DEVICE.* V$BACKUP_DEVICE.DEVICE_NAME V$BACKUP_DEVICE.DEVICE_TYPE' AS l FROM dual),
e AS (SELECT REGEXP_SUBSTR(l, '[^ ]+', 1, LEVEL) AS p FROM s CONNECT BY LEVEL <= REGEXP_COUNT(l, '[^ ]+')),
x AS (SELECT SUBSTR(p, 1, INSTR(p, '.') - 1) AS view_name, SUBSTR(p, INSTR(p, '.') + 1) AS column_name FROM e),
o AS (SELECT x.view_name, x.column_name, NVL(y.table_owner, '-') AS obj_owner, NVL(y.table_name, x.view_name) AS obj_name
      FROM x LEFT JOIN dba_synonyms y ON y.owner = 'PUBLIC' AND y.synonym_name = x.view_name AND y.table_owner IN ('SYS', 'AUDSYS', 'PERFSTAT'))
SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM dba_tab_columns d WHERE d.owner IN ('SYS', 'AUDSYS', 'PERFSTAT') AND d.table_name = o.obj_name
                             AND (o.obj_owner = '-' OR d.owner = o.obj_owner))
            THEN 'VIEW_NOT_FOUND' ELSE 'COLUMN_NOT_FOUND' END AS finding,
       o.view_name, o.column_name, CAST(1 AS NUMBER(10)) AS tokens
FROM   o
WHERE  NOT EXISTS (SELECT 1 FROM dba_tab_columns d WHERE d.owner IN ('SYS', 'AUDSYS', 'PERFSTAT') AND d.table_name = o.obj_name
                   AND (o.obj_owner = '-' OR d.owner = o.obj_owner) AND (o.column_name = '*' OR d.column_name = o.column_name))
UNION ALL
SELECT 'CHECKED', '*', '*', CAST(COUNT(*) AS NUMBER(10)) FROM o;
```

Parte 4 de 7: 105 tokens `VISTA.COLUMNA` (o `VISTA.*` = la vista misma) sobre 24 vistas. Devuelve una fila
por token **no encontrado** (`VIEW_NOT_FOUND` si la vista no existe para los owners `SYS`, `AUDSYS`, `PERFSTAT`; si no,
`COLUMN_NOT_FOUND`) y siempre una fila `CHECKED` con el total de tokens verificados. Un diccionario correcto responde
sólo la fila `CHECKED`.

- Cada nombre se resuelve por su sinónimo público (`DBA_SYNONYMS`, destino acotado a los mismos owners); sin sinónimo, se busca el objeto con ese nombre. Así `V$X` llega a su objeto real aunque no se llame `V_$X`.
- La comparación ocurre en la base: la respuesta nunca contiene el catálogo, sólo discrepancias.

# Notes by version

Generada para 19c (`min_version` ≤ 19 en el diccionario). `REGEXP_SUBSTR`/`REGEXP_COUNT` existen desde 11g.

# Notes by platform

Ninguna.

# Container / role scope notes

`ANY_CONTAINER`. El lab la ejecuta desde `CDB$ROOT`, donde viven los objetos de `SYS`.

# Cost classification rationale

`MEDIUM`: 105 búsquedas por nombre en el catálogo (`DBA_SYNONYMS`, `DBA_TAB_COLUMNS`), sin datos de aplicación.

# License notes

Ninguna.

# Sanitization notes

`finding`, `view_name` y `column_name` son **enums** cuyos valores permitidos son exactamente los de esta parte del
diccionario: KEEP sin riesgo, y cualquier otro valor se descarta. `tokens` es un entero.

# Limitations

Sólo verifica que lo declarado exista (no detecta columnas reales ausentes de listas exhaustivas). No incluye
tokens que el guard de solo lectura rechazaría por contener palabras reservadas (hoy: `V$LOCK`).

# Evolution via `/change query`

Se regenera con `python3 -m scripts.dict_verify.generate --write` al cambiar el diccionario.
