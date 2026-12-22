# CHANGELOG

Versionado semántico del e-stack. Cambios por artefacto individual (agente/skill/query/workflow/policy) se versionan por separado según `EVOLUTION.md`; este changelog cubre el repositorio en su conjunto.

## [Unreleased]

### `/change security|compatibility|documentation` — CHG-ESTACK-FIELD-VALIDATION-FRESHNESS-001 — el gateway usa el registro de validaciones vigente

Rama `change/field-validation-freshness` sobre `main` (`b3d22d7`). Origen: REC-0015 de `ANA-20261019-001`, donde un gateway iniciado antes del merge de la v0.29.0 reportó 13 collectors validados como `DOCUMENTATION_ONLY`. Ver `docs/FIELD_VALIDATION_FRESHNESS.md`.

#### Changed

- El gateway relee `config/field-validation-registry.json` en cada llamada si cambió en disco. Una validación agregada o retirada rige sin reiniciar el proceso; un archivo roto o borrado falla cerrado.
- `field_validation` agrega `registry_sha256`, y `diagnostics.list_capabilities` agrega `field_validation_registry` (estado, `sha256`, recargas y conteos, sin rutas).

### `/change query|security|compatibility|documentation` — CHG-ESTACK-B7-SECURITY-COVERAGE-001 — lote B7: cobertura de seguridad

Rama `change/b7-security-coverage` sobre `change/field-validation-freshness`. Origen: la cobertura por dominio de `ANA-20261020-001` (Seguridad PARTIAL, TDE NOT_ASSESSED). Ver `docs/B7_SECURITY_COVERAGE.md`.

#### Added

- Lote B7: 16 queries de seguridad certificadas, reescritas y expuestas por el gateway: cuentas, privilegios de sistema y de objeto, roles, `PUBLIC`, DB links, parámetros de seguridad, versiones de verificadores, TDE (keystore, tablespaces y columnas), Data Redaction, DV y OLS. El catálogo pasa de 74 a 90 collectors.
- `oracle_role` en `ORACLE_TERM_FIELDS`, solo con nombres de roles mantenidos por Oracle.
- P18: toda variante declarada de todo collector debe interpretarse y resolver en su versión mínima y máxima.
- `link_scope` (`PUBLIC`/`PRIVATE`) en `Q-SEC-DB-LINKS-001`: enmascarar al dueño ocultaba que un link es público (revisión de especialistas en el lab).
- Validación en campo: los 16 collectors de B7 y las 5 sondas del diccionario, en `LAB-OL8-19C-CDBROOT-ASM`.

#### Changed

- `security/database-vault-awareness`, `security/ols-awareness` y `security/data-redaction-awareness` 1.1.0: leer el estado de la opción no requiere licencia (decisión humana del 2026-10-27); usarla sigue requiriéndola y se reporta `REQUIRES_REVIEW`.
- Las 16 queries pasan a `CDB_*` por contenedor (12.1+), conteos en vez de listas, fechas como horas y grantees de Oracle excluidos desde 12.1.0.2. `host`/`username` de DB links y la ruta del keystore nunca salen de la base.
- DV, OLS y Data Redaction: `license_requirements: none` para la lectura de su estado. El uso de la opción sigue requiriendo licencia.

#### Fixed

- El validador estático ya no toma `SUBSTR`, `INSTR`, `TRIM`, `UPPER`, `IS` y `EXISTS` como columnas.
- `V$ENCRYPTION_WALLET.WALLET_TYPE` registrada desde 12.1 (no 11.2).


### `/change skill|workflow|query|policy|security|documentation` — CHG-ESTACK-TDE-POSTURE-001 — postura TDE en toda revisión

Rama `change/tde-posture` sobre `change/b7-security-coverage`. Origen: pedido del DBA de que toda revisión valide si hay algo de TDE configurado, sin depender de la licencia, para detectar riesgos, malas configuraciones y mejoras. Ver `docs/TDE_POSTURE.md`.

#### Added

- `Q-SEC-TDE-MASTER-KEYS-001` (lote B8T): llaves maestras por contenedor, llaves sin respaldo y horas desde la activación más reciente, sin identificadores, etiquetas ni fechas. El catálogo pasa de 90 a 91 collectors.
- `security/tde-awareness` 1.1.0: postura por contenedor (`NOT_CONFIGURED`, `CONFIGURED_NOT_IN_USE`, `IN_USE`, `UNDETERMINED`) y hallazgos `TDE-01`..`TDE-13` como riesgo, mala configuración, mejora o revisión de licencia.
- `tests/test_tde_posture.sh` y un caso P18 de la postura.

#### Changed

- `/assessment` y `/healthcheck` evalúan la postura TDE como paso fijo, aunque el alcance no sea seguridad y aunque la opción no esté licenciada: leer no es usar. Nunca `LICENSE_RESTRICTED`; si TDE está en uso, `TDE-12` pide `LICENSE_CHECK_REQUIRED`.
- `Q-SEC-TDE-WALLET-001` 2.1.0: V3 (12.2+) con `keystore_mode`. `Q-SEC-SECURITY-PARAMETERS-001` 2.1.0: `encrypt_new_tablespaces`, `tde_configuration` y `wallet_root` (este último solo como configurado o no).
- `policies/licensing-awareness-policy.md`: leer el estado de una opción no es usarla.
- `queries/REGISTRY.md`: la licencia de las lecturas de TDE queda en `none`, como sus contratos.
### `/change query|security|compatibility|skill|documentation` — CHG-ESTACK-B8-OPS-COVERAGE-001 — lote B8: RMAN, multitenant, ASM y locks

Rama `change/b8-ops-coverage` sobre `main` (`af0ec38`). Origen: 31 queries certificadas de RMAN, multitenant, rendimiento y ASM que el gateway no exponía. Ver `docs/B8_OPS_COVERAGE.md`.

#### Added

- Lote B8: 10 queries expuestas por el gateway; el catálogo pasa de 91 a 101 collectors. Siete reescritas como agregados en la base: cobertura de backup de archivelogs por thread, de datafiles por contenedor, piezas de backup por dispositivo y estado, lockdown profiles, directivas de Resource Manager con el plan activo, salud de discos ASM por failure group y enqueue locks por tipo y modo. Tres sin cambio de SQL: saved state de PDBs, consumo de recursos por PDB y sesiones por PDB.
- P18: el lote B8 no selecciona rutas, handles, tags, nombres de archivo, `SID`, `SQL_ID` ni identificadores de objeto, y todo nombre sale enmascarado.

#### Changed

- La defensa de solo lectura del gateway acepta `lock` precedido de `$` (las vistas `V$LOCK`/`GV$LOCK`); `LOCK TABLE` sigue rechazado. Las sondas del diccionario ahora verifican también `V$LOCK`.
- `Q-ASM-DISKS-001` lee `V$ASM_DISK_STAT` (sin discovery de discos) y baja a costo `LOW`.
- 10 skills de RMAN, ASM, multitenant y locking (1.1.0) documentan la forma de la evidencia del gateway y de qué collector sale el detalle que ya no se expone.

#### Removed

- Validaciones en campo de `Q-DICT-VERIFY-001`..`005` hasta revalidarlas en el lab (el diccionario cambió).

## [0.29.0] — 2026-10-08 — `v0.29.0-assessment-accuracy` — 1 cambio: exactitud del assessment

El assessment detecta por sí mismo un desfase entre el reloj del host de la base y el del gateway, y declara qué contenedores ve realmente la cuenta de diagnóstico. También dice en qué diskgroup están datafiles, redo, controlfile y FRA. Se corrigieron el conteo de switches de redo y un error del resolver de variantes que dejaba sin resolver algunas queries en 11g. La revisión por especialistas pasa a ser un paso fijo de `/assessment`. El catálogo llega a 74 collectors.

Aprobado por revisión humana. Regresión local (macOS, bash 5.3): 973/973. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|skill|security|compatibility|documentation` — CHG-ESTACK-C-NEW-QUERIES-001 — lote C: queries nuevas para los dominios sin evidencia

Rama `change/c-new-queries` sobre `main` (`be64435`). Origen: la cobertura por dominio de `ANA-20261020-001`, donde X (estadísticas) quedó `NOT_ASSESSED` y A, C, J, K, L, V, W y Z `PARTIAL` porque ninguna query certificada cubría esos datos. Validado en el lab: 11 queries y 7 sondas `FIELD_VALIDATED`. Ver `docs/C_NEW_QUERIES.md`.

#### Added

- 11 queries certificadas nuevas, agregadas en la base y expuestas por el gateway (lotes C y CL): modo de la base y edición, historial de arranques (AWR, Diagnostics Pack), parches de datapatch, uso de features, estadísticas del optimizer, mantenimiento automático, Scheduler y `DBMS_JOB`, estadísticas de UNDO, pico de TEMP, componentes de la SGA y work areas de PGA. El catálogo pasa de 101 a 114 collectors, incluidas dos sondas nuevas del diccionario.
- Skill `oracle/optimizer-statistics` 1.0.0: área 19 de `oracle-dba-analyst` (2.1.0), activa en `/healthcheck`.
- `feature_name` en `ORACLE_TERM_FIELDS`: nombre de feature definido por Oracle; `FEATURE_INFO` nunca se selecciona.

#### Changed

- 10 skills agregan la evidencia nueva como opcional, con su lógica de hallazgos: `oracle/database-state`, `oracle/archive`, `oracle/instance`, `oracle/components`, `oracle/jobs`, `oracle/undo`, `oracle/temp`, `performance/sga`, `performance/pga` y `security/licensing-gates`. El uso de features se reporta como `LICENSE_CHECK_REQUIRED`, nunca como incumplimiento.
- `open_mode` acepta `READ ONLY WITH APPLY`.
- Sondas del diccionario `Q-DICT-VERIFY-001`..`005` regeneradas y `006`/`007` nuevas; revalidadas en el lab junto con las 11 queries (el registro de validaciones pasa de 91 a 109).

#### Fixed

- `Q-PERF-WORKAREA-001` agrega en dos vistas en línea: el lab devolvió ORA-00937 (subconsulta escalar junto a un agregado sin `GROUP BY`).
- `oracle/undo` compara la consulta más larga con la retención ajustada máxima, no con la mínima, que puede ser 0 y daba un falso positivo. También documenta que desde `CDB$ROOT` no se ve el UNDO de las PDB, aun con undo local.
- `security/licensing-gates` no marca las features `(system)`, que son uso de Oracle.
- `oracle/database-state` trata `block_change_tracking` nulo como no observado.

### `/change compatibility|documentation|skill|workflow` — CHG-ESTACK-D-COMPLETE-WITHIN-POLICY-001 — lote D: cobertura por dominio con `COMPLETE_WITHIN_POLICY`

Rama `change/d-complete-within-policy` sobre `main` (`09ab88d`). Origen: en `ANA-20261020-001` la cobertura por dominio se armó a mano y `PARTIAL` mezclaba lo que falta con lo que la política excluye para siempre (texto SQL, binds, valores de texto de parámetros). Validado en el lab: recorrido de los 114 collectors y cobertura calculada y revisada. Ver `docs/D_COMPLETE_WITHIN_POLICY.md` y `docs/ASSESSMENT_COVERAGE_MODEL.md`.

#### Added

- `config/assessment-coverage-model.json`: 28 dominios y 127 ítems, con los collectors que cubren cada ítem, la topología a la que aplica y las exclusiones por política (4 categorías, cada una con su política).
- `scripts/assessment_coverage/evaluate.py`: calcula `COMPLETE`, `COMPLETE_WITHIN_POLICY`, `PARTIAL`, `NOT_ASSESSED` o `NOT_APPLICABLE` por dominio desde el estado de cada collector, la topología y el `license_status`. `INSUFFICIENT_EVIDENCE` solo lo asigna la revisión de especialistas.
- Suite P20 (`tests/test_assessment_coverage.sh`).
- El evaluador acepta el estado `DEGRADED` del gateway (evidencia con limitaciones, por ejemplo truncada): cuenta como obtenido y queda marcado "con limitaciones". Lo encontró el lab.

#### Changed

- El documento de assessment acepta `domain_coverage` y rechaza la cobertura no ganada: `COMPLETE_WITHIN_POLICY` sin exclusión, `PARTIAL` sin lo que falta, una revisión que sube un estado. `documentation/assessment-report` 1.1.0.
- `workflows/assessment.md` 1.2.0: la cobertura por dominio es un paso fijo; un dominio sin acceso queda `PARTIAL` o `NOT_ASSESSED` en lugar de `UNDETERMINED`.

### `/change query|security|compatibility|skill|workflow|documentation` — CHG-ESTACK-E-OS-ALERT-LISTENER-001 — lote E: alert log, listener y SO, primero por SQL

Rama `change/e-os-alert-listener` sobre `main` (`1cdbfb7`). Origen: el plan de lotes (E) y la cobertura del lote D en el lab (`OS` `NOT_ASSESSED`; D4, H3 y NET3 dependían de adaptadores `CONTRACT_ONLY`). Decisión del DBA: primero SQL; si el ambiente no alcanza, scripts de SO de ejecución manual. Ver `docs/E_OS_ALERT_LISTENER.md`.

#### Added

- 4 queries certificadas y sus collectors (fábrica, lote E): `Q-ORA-ALERTLOG-SUMMARY-001` y `Q-NET-LISTENER-LOG-SUMMARY-001` (`V$DIAG_ALERT_EXT`, 12.2+, códigos `ORA-`/`TNS-` y fila `ALL`), `Q-NET-LISTENER-NETWORK-001` (`V$LISTENER_NETWORK`, tipo y protocolo) y `Q-OS-OSSTAT-001` (`V$OSSTAT`, lista cerrada). `error_code` entra a `ORACLE_TERM_FIELDS`.
- 11 scripts de SO de solo lectura (6 Linux, 5 Windows) en `collectors/os_scripts/`, registrados con hash en `config/os-scripts.json`; `human_evidence request --os-collector` y su ingesta (`human_evidence/os_scripts.py`) con guard estático. 4 collectors `semantic_os` nuevos (`os.get_memory_summary`, `os.get_time_sync_status`, `os.get_listener_status`, `os.get_alert_log_error_summary`), que el gateway nunca ejecuta en un target real.
- Cobertura: estados `HUMAN_REPORTED` y `NOT_VISIBLE`, `manual_fallback` y `manual_request`; ítems W6, NET5, NET6 y OS5 (131 ítems).
- P21 (`tests/test_os_human_scripts.sh`).

#### Changed

- `workflows/assessment.md` 1.3.0, `oracle/diagnostics` 1.1.0, `network/listeners` 1.1.0, `os/memory` 2.1.0, `os/time-sync` 1.0.1, `os/hugepages` y `os/process-limits` (parche); orquestador.
- `Q-DICT-VERIFY-001..006` regeneradas (3 vistas nuevas en `views.yaml`); sus validaciones en campo se retiran hasta revalidarlas.
- `fixture-cdb-root-19c`: presupuesto de 100 llamadas (el catálogo de ese target superó las 50).

#### Fixed (lab)

- `Q-ORA-ALERTLOG-SUMMARY-001` y `Q-NET-LISTENER-LOG-SUMMARY-001` ya no seleccionan `ADR_HOME`: en 19.32 `V$DIAG_ALERT_EXT` no la tiene (ORA-00904).
- Las dos consultas de log devuelven siempre la fila `ALL`: Oracle no genera el total de `ROLLUP` con cero filas de entrada, y un log vacío devolvía 0 filas.
- Notas de privilegio de las dos: hace falta un grant explícito sobre `SYS.V_$DIAG_ALERT_EXT`, porque `SELECT_CATALOG_ROLE` no la cubre en 19.32 (ORA-00942).

#### Validated (lab)

- `LAB-OL8-19C-CDBROOT-ASM`: las 4 queries nuevas y `Q-DICT-VERIFY-001..006` `FIELD_VALIDATED`; barrido de 113 collectors, 112 `OK` y 1 `DEGRADED` conocido.
- Los 6 scripts de Linux corridos por el DBA, ingeridos sin valores descartados y `LAB_VALIDATED`. El dominio OS pasa de `NOT_ASSESSED` a `COMPLETE`.

### `/change query|security|compatibility|documentation` — CHG-ESTACK-ASSESSMENT-ACCURACY-001 — exactitud del assessment

Rama `change/assessment-accuracy` sobre `main` (`230ae4b`). Integrada a `main` vía PR #41 (merge `0facc67`). Aprobación humana registrada: `AUTH-ASSESSMENT-ACCURACY-001`, revisor `REV-DBAMANAGER`, `2026-10-08T20:13:24Z`, contra el digest `042e8de9…3dec01` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Origen: la revisión por especialistas de `ANA-20261008-001`. Validado en el lab: 13 collectors `FIELD_VALIDATED`. Ver `docs/ASSESSMENT_ACCURACY.md`.

#### Added

- `Q-DISC-CLOCK-001` y `clock_check` en el gateway: desfase entre el reloj del host de la base y el del gateway, con limitación `CLOCK_SKEW` si supera 300 s.
- `Q-CDB-CONTAINER-DATA-001`: contenedores que alcanza la cuenta de diagnóstico.
- Columnas nuevas:
  - `con_id` en undo y password file;
  - `oracle_maintained` en proxy y directorios;
  - en ASM, `group_number` y si cada diskgroup contiene datafiles, redo, controlfile o FRA.
- `/assessment`: la revisión por especialistas es un paso fijo, hecha con roles en el mismo contexto.
- El catálogo pasa de 72 a 74 collectors.

#### Fixed

- `Q-ORA-REDO-SWITCH-24H-001` 2.0.0: reportaba 0 switches porque no contaba el log actual.
- Resolver de variantes: un máximo de 4 componentes (por ejemplo `12.1.0.1`) nunca aplicaba, y `Q-SEC-DEFAULT-ACCOUNTS-001` fallaba cerrado en 11g.

## [0.28.0] — 2026-10-07 — `v0.28.0-pdb-coverage` — 1 cambio: el assessment cubre la PDB de aplicación

En un CDB, el assessment ya evalúa también la PDB de aplicación en objetos, jobs, componentes y seguridad. Además expone 7 queries certificadas que no se recolectaban: estado de PDBs, servicios, plug-in violations, políticas de auditoría, perfiles de contraseña, usuarios del password file y configuración RMAN. Ninguna deja salir texto libre, fechas absolutas, rutas ni nombres propios. El catálogo llega a 72 collectors.

Aprobado por revisión humana. Regresión local (macOS, bash 5.3): 973/973. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|security|compatibility|documentation` — CHG-ESTACK-PDB-COVERAGE-001 — la PDB de aplicación entra al assessment

Rama `change/pdb-coverage` sobre `main` (`d3f2818`). Integrada a `main` vía PR #39 (merge `30b18a9`). Aprobación humana registrada: `AUTH-PDB-COVERAGE-001`, revisor `REV-DBAMANAGER`, `2026-10-07T20:22:55Z`, contra el digest `c15f00f5…934228c8` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Origen: la revisión por 11 especialistas del assessment `ANA-20261007-001`, que mostró que, desde `CDB$ROOT`, los collectors de objetos, jobs, componentes y seguridad solo veían el root. Validado en el lab: 21 collectors `FIELD_VALIDATED` en `LAB-OL8-19C-CDBROOT-ASM`. Ver `docs/PDB_COVERAGE.md`.

#### Added

- Variantes 12.1+ sobre vistas `CDB_*` con `con_id` en 9 queries: objetos inválidos, inventario, jobs, componentes, privilegios de roles (solo roles propios), roles anidados, directorios (ya sin `directory_path`), auditoría unificada (19c+) y auditoría tradicional.
- Lote B5: 7 queries certificadas ya existentes, expuestas por la fábrica:
  - estado de PDBs y servicios;
  - plug-in violations (resumen, sin texto libre);
  - políticas de auditoría (solo nombres `ORA_*` o `CUSTOM`);
  - perfiles de contraseña (límites clasificados);
  - usuarios del password file;
  - configuración RMAN (sin valores crudos).

  El catálogo pasa de 65 a 72 collectors.
- `ORACLE_TERM_FIELDS` admite `policy_name`, `cause` y `config_name`.
- 8 vistas `CDB_*` en el registro del diccionario. `CDB_UNIFIED_AUDIT_TRAIL` se acota a 19c porque no está documentada en 12.2.

#### Fixed

- `Q-SEC-UNIFIED-AUDIT-POLICIES-001` 2.0.0: la 1.0.0 usaba `ENTITY_NAME` también en 12.1, donde la columna es `USER_NAME`.

#### Changed

- Privilegio nuevo para la cuenta de diagnóstico: `GRANT SELECT ON SYS.PDB_PLUG_IN_VIOLATIONS`.
- Siguen limitados al root, porque no existe vista `CDB_*`: cuentas con credencial por defecto, proxy y políticas de auditoría habilitadas.

## [0.27.0] — 2026-10-07 — `v0.27.0-awr-window-deltas` — 1 cambio: consultas AWR con ventana corregidas

Las consultas AWR con ventana (`:window_start`/`:window_end`) que usan los skills de rendimiento y la ruta humana ya calculan la carga real de cada intervalo. Antes sumaban contadores acumulados desde el arranque y daban cifras infladas; además, la de esperas fallaba en 10g. El validador estático y una prueba nueva evitan que el error vuelva a entrar.

Aprobado por revisión humana. Regresión local (macOS, bash 5.3): 973/973. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|compatibility` — CHG-ESTACK-AWR-BIND-QUERIES-001 — consultas AWR con ventana: deltas en lugar de acumulados

Rama `change/awr-bind-queries` sobre `main` (`83427df`). Integrada a `main` vía PR #37 (merge `068e718`). Aprobación humana registrada: `AUTH-AWR-BIND-QUERIES-001`, revisor `REV-DBAMANAGER`, `2026-10-07T01:50:11Z`, contra el digest `93bc6b8f…6c5cfa07` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Verificado en el lab por la ruta humana: `EVD-HR-20261007-003643-22008f` y `EVD-HR-20261007-003643-70d31e` (`HUMAN_REPORTED`); la query queda `DOCUMENTATION_ONLY` en el registro, que sólo admite corridas del gateway. Ver `docs/AWR_BIND_QUERIES.md`.

#### Fixed

- `Q-PERF-WAIT-AWR-001` 3.0.0: sumaba los valores acumulados de todos los snapshots de la ventana. Ahora calcula `MAX − MIN` por arranque y evento, con `dbid` en el join. La V1 de 10.2 usaba `time_waited_micro_fg`, que no existe en 10g: ahora hay V1 (10.2), V2 (11g) y V3 (12.1+, `con_dbid = dbid`).
- `Q-PERF-DBTIME-001` 2.0.0: devolvía acumulados y calculaba `elapsed_sec` como un `INTERVAL`. Ahora da deltas por arranque, segundos numéricos y `snap_id`, con `dbid` en el join y variantes V1/V2.

#### Added

- `tests/test_awr_cumulative_counters_use_deltas.sh`: toda query de `DBA_HIST_SYS_TIME_MODEL`/`DBA_HIST_SYSTEM_EVENT` debe calcular deltas por arranque y unir por `dbid`.
- `RISKY_COLUMNS` del validador estático: `time_waited_micro_fg` (11g+) y `con_dbid` (12.1+).

## [0.26.0] — 2026-10-06 — `v0.26.0-awr-licensed` — 1 cambio: AWR y ASH con licencia confirmada

El e-stack recolecta evidencia histórica de rendimiento (AWR) y de la última hora (ASH) sin intervención del DBA, pero **sólo en targets con la licencia confirmada por un humano**. `CONTROL_MANAGEMENT_PACK_ACCESS` no cuenta como prueba. Las consultas nuevas calculan deltas entre snapshots dentro de cada arranque en lugar de sumar contadores acumulados. El catálogo llega a 65 collectors.

Aprobado por revisión humana. Regresión local (macOS, bash 5.3): 972/972. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|security|compatibility|documentation` — CHG-ESTACK-AWR-LICENSED-001 — gate de licencias y lote B4 de AWR/ASH

Rama `change/awr-licensed` sobre `main` (`c8df388`). Integrada a `main` vía PR #35 (merge `1ccb552`). Licencia Diagnostics + Tuning del lab confirmada por el revisor humano (2026-10-06). Validado en el lab: los 4 collectors de AWR/ASH corren en real y quedan `FIELD_VALIDATED` en `LAB-OL8-19C-CDBROOT-ASM`. Aprobación humana registrada: `AUTH-AWR-LICENSED-001`, revisor `REV-DBAMANAGER`, `2026-10-06T20:38:35Z`, contra el digest `be60ecac…bfa8bcbd` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/AWR_LICENSED.md`.

#### Added

- Gate de licencias: el gateway responde `LICENSE_RESTRICTED` si alguna clave de `license_requirements` no está `CONFIRMED` en el target. Tuning Pack exige también Diagnostics Pack. En la ruta humana, `--license-confirmed` y `--confirmed-by` son obligatorios y quedan en la procedencia.
- Lote B4: `Q-PERF-AWR-DBTIME-24H-001`, `Q-PERF-AWR-TOPSQL-24H-001`, `Q-PERF-AWR-WAITS-24H-001` y `Q-PERF-ASH-1H-001`, con deltas correctos entre snapshots y por arranque, ventana fija y sin binds. El catálogo pasa a 65 collectors.
- Fixture `fixture-licensed-19c` y `fixture_target` por lote en la fábrica de collectors.

#### Fixed

- `license_requirements` en forma de lista ya no provoca `E_INTERNAL` en el gateway.
- `Q-PERF-WAIT-ASH-001` 2.2.0: un comentario con `;` salió del bloque SQL.

#### Notes

- Con carga casi nula, AWR registra deltas de DB CPU mayores que los de DB time. Se verificó contra los valores crudos de `DBA_HIST_SYS_TIME_MODEL`: no es un error de la query, y quedó documentado como regla de interpretación.

## [0.25.0] — 2026-10-06 — `v0.25.0-security-assessment` — 1 cambio: assessment de seguridad completo con la cuenta de mínimo privilegio

El assessment de seguridad funciona con la cuenta de diagnóstico de mínimo privilegio. Se corrigió lo que mostró la corrida sobre LAB19S desde Windows:
- privilegios y roles de toda la base, no sólo de la sesión;
- resúmenes de auditoría unificada y tradicional sin filas crudas;
- Data Redaction, Database Vault y directorios, que antes no resolvían;
- cuentas con credenciales por defecto.

Seis de estas queries son collectors (lote B3) y quedan validadas en el lab; el catálogo llega a 61 collectors. En la ruta humana, las queries con binds ya aceptan parámetros tipados: 124 de 132 se pueden pedir en 19c.

Aprobado por revisión humana. Regresión local (macOS, bash 5.3): 972/972. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|security|documentation` — CHG-ESTACK-SEC-QUERIES-001 — consultas de seguridad, parámetros tipados y lote B3

Rama `change/sec-queries` sobre `main` (`6a9e652`). Integrada a `main` vía PR #33 (merge `eec2e38`). Validado en el lab: los 6 collectors de seguridad corren en real y quedan `FIELD_VALIDATED` en `LAB-OL8-19C-CDBROOT-ASM`. Aprobación humana registrada: `AUTH-SEC-QUERIES-001`, revisor `REV-DBAMANAGER`, `2026-10-06T18:21:20Z`, contra el digest `fdbcd32a…c9966e63` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/SEC_QUERIES.md`.

#### Fixed

- `Q-SEC-ROLE-SYSTEM-PRIVILEGES-001` y `Q-SEC-NESTED-ROLE-GRANTS-001` 2.0.0: leen todos los roles (`DBA_*`), no sólo los de la sesión.
- `Q-SEC-UNIFIED-AUDIT-TRAIL-001` y `Q-SEC-TRADITIONAL-AUDIT-001` 2.0.0: resúmenes de 7 días sin binds ni filas crudas. La unificada antes no resolvía.
- `Q-SEC-DATA-REDACTION-POLICIES-001` 3.0.0, `Q-SEC-DATABASE-VAULT-STATUS-001` 2.0.0 y `Q-SEC-DIRECTORIES-001` 2.0.0: una sola sentencia; antes no resolvían.

#### Added

- `human_evidence request --param NOMBRE=VALOR`: parámetros tipados (`config/query-parameters.json`) para queries con binds. Los faltantes se rechazan; el SQL renderizado se verifica en `ingest`. Cobertura en 19c: 124/132.
- Lote B3: 6 collectors de seguridad (privilegios y roles, auditoría, directorios, cuentas con credenciales por defecto). El catálogo pasa a 61.
- `oracle_term` también en los campos `privilege` y `action_name`.
- Privilegios documentados: `AUDIT_VIEWER` y `SELECT ON DBA_USERS_WITH_DEFPWD`.

## [0.24.0] — 2026-10-03 — `v0.24.0-portable-performance` — 2 cambios: lote B2 de rendimiento y recolección real en Windows, Linux y macOS

El e-stack es **portable de punta a punta**: el adaptador real recolecta evidencia sin intervención del DBA desde Windows, Linux y macOS.

- **Oracle Wallet (SEPS) en los tres sistemas:** el e-stack nunca ve la contraseña. El modo Thick queda acotado a ese proveedor, por aprobación del revisor.
- **Llavero de macOS:** sigue igual, en modo Thin.
- **Privacidad de archivos:** se verifica con ACL nativas en Windows y con dueño y permisos en POSIX.
- **Rendimiento sin licencia:** suma 16 collectors sin Diagnostics Pack (esperas, DB time, I/O, memoria, parses, top SQL por `sql_id`, bloqueos, TEMP, paralelo, redo), validados en campo. El catálogo pasa de 39 a 55 collectors.
- **Prueba real desde Windows:** sobre LAB19S, sin contraseñas en el proceso.
- **Correcciones del catálogo:** se arreglaron 9 queries, 4 de ellas detectadas en la corrida sobre LAB19S.

Los 2 cambios fueron aprobados por revisión humana. Regresión local (macOS, bash 5.3): 972/972. CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14.

### `/change query|security|documentation` — CHG-ESTACK-COLLECTOR-FACTORY-B2 — lote B2 de rendimiento

Rama `change/collector-factory-b2` sobre `main` (`5c6e2d3`). Integrada a `main` vía PR #30 (merge `46e14fa`). Validado en el lab: los 16 collectors y `Q-ORA-SPFILE-001` quedan `FIELD_VALIDATED` en `LAB-OL8-19C-CDBROOT-ASM`, tras tres pasadas que corrigieron duplicados por contenedor (`FILESTAT`, `TOPSQL`) y una vista no registrada (`WAIT-CLASS`). Aprobación humana registrada: `AUTH-COLLECTOR-FACTORY-B2`, revisor `REV-DBAMANAGER`, `2026-10-02T16:57:02Z`, contra el digest `e2811fe8…3ae56a58` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/COLLECTOR_FACTORY_B2.md`.

#### Added

- Lote B2: 16 collectors de rendimiento sin Diagnostics Pack. El catálogo pasa de 39 a 55. Cubren esperas por evento y por clase, DB time, I/O por archivo, library cache, PGA, SGA, shared pool, redo, parses, top SQL por `sql_id`, bloqueos, TEMP, paralelo y log switches en 24 h.
- Queries nuevas: `Q-PERF-WAIT-SYSTEM-001`, `Q-PERF-WAIT-CLASS-001` y `Q-ORA-REDO-SWITCH-24H-001`.
- Tipos de campo `oracle_term` (`event`, `namespace`) y `sql_id` (`sql_id`, `waiter_sql_id`), que se pueden conservar sólo en esos campos.

#### Fixed

- `Q-PERF-HARDPARSE-001` 1.1.0: nunca se resolvía, porque el guard veta la palabra `execute` en `execute count`.
- `Q-PERF-PARALLEL-001` 1.1.0: referenciaba `SERVER_NAME` y `SQL_ID`, que `V$PX_SESSION` no tiene.
- `Q-PERF-IO-FILESTAT-001` 1.3.0: sin ruta de archivo; la latencia ahora sí está en ms (antes, centésimas de segundo); sin filas duplicadas en un CDB.
- `Q-PERF-TOPSQL-CURRENT-001` 1.2.0: agrega `con_id`, porque en un CDB hay una fila por contenedor.
- `Q-PERF-TEMP-001` 1.2.0: sin la dirección `RAW` `session_addr`.
- `Q-ORA-SPFILE-001` 1.2.0: siempre devuelve el conteo, aunque no haya parámetros modificados.
- `Q-PERF-DBTIME-CURRENT-001` 1.1.0 (ORA-00937) y `Q-ORA-PROCESSES-SUMMARY-001` 1.0.1 (ORA-00923, faltaba `FROM dual`): detectados en la ejecución sobre LAB19S desde Windows.
- Saneador: los identificadores Oracle legibles de 20 caracteres o más (por ejemplo, owners) se enmascaran en lugar de descartarse.

### `/change security|compatibility|documentation` — CHG-ESTACK-LAB-PORTABLE-001 — recolección real en Windows, Linux y macOS (Oracle Wallet)

Rama `change/lab-portable` sobre `main` (`46e14fa`, con B2). CI en verde en ubuntu, macOS y Windows con Python 3.13 y 3.14. Integrada a `main` vía PR #31 (merge `8b3ed0a`). Validado en real: el lab desde macOS con el llavero, sin cambios, y LAB19S desde Windows con el Wallet (`check` PASS, `FIELD_VALIDATED_OTHER_CONTEXT`). Aprobación humana registrada: `AUTH-LAB-PORTABLE-001`, revisor `REV-DBAMANAGER`, `2026-10-02T21:47:22Z`, contra el digest `190a4fe2…a97948b0` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/LAB_PORTABLE.md`.

#### Added

- Proveedor de credencial `oracle_wallet` (SEPS): conexión por alias TNS con autenticación externa, sin contraseña en el proceso.
  - Usa modo Thick **solo** para este proveedor (aprobado por el revisor).
  - Valida el Wallet privado, que `sqlnet.ora` apunte a ese Wallet con `WALLET_OVERRIDE`, que exista el alias y que la configuración de red no la puedan modificar otros usuarios.
- `mcp_gateway_lab/filesec.py`: verificación portable de privacidad de archivos (POSIX por dueño y permisos; Windows por dueño y ACL con la API nativa).
- `tests/test_lab_portable.sh` (P19, 12 casos en los tres sistemas, 15 mutaciones detectadas).
- CI con Python 3.13 y 3.14 en ubuntu, windows y macos.

#### Changed

- El lanzador del lab ya no rechaza Windows. Las pruebas del lab (P15) corren en los tres sistemas.
- `human_evidence` verifica que los archivos crudos, tokens y claves queden privados también en Windows; si no, los borra y rechaza la operación.
- El llavero de macOS sigue igual (Thin).

## [0.23.0] — 2026-09-30 — `v0.23.0-collector-factory` — 2 cambios: fábrica de collectors (lote B1) y evidencia reportada por humano

El stack **obtiene la evidencia por sí mismo**: el gateway ejecuta el SELECT certificado con el usuario de diagnóstico de sólo lectura, sanea localmente y entrega `EVD-*`. El DBA sólo crea ese usuario y registra el target, una vez por base.

- La fábrica de collectors genera collectors desde queries certificadas, por lotes gobernados.
- El lote B1 cubre Oracle Core y tablespaces para `/healthcheck`: 18 collectors, `FIELD_VALIDATED` en el lab. El catálogo pasa de 21 a 39 collectors y el lab, de 16 a 34 habilitados.
- Para una query sin collector, o una base a la que el stack no llega, queda la ruta de respaldo: el DBA ejecuta el SQL certificado y el CSV se sanea localmente como `HUMAN_REPORTED`.

Los 2 cambios fueron aprobados por revisión humana. Regresión local (macOS, bash 5.3): 971/971; CI de las PR #27 y #28 en verde en los tres sistemas.

### `/change query|security|documentation` — CHG-ESTACK-COLLECTOR-FACTORY-B1 — fábrica de collectors, lote B1 (Oracle Core y tablespaces)

Rama `change/collector-factory-b1` sobre `main` (`9ba2a17`), integrada a `main` vía PR #27 (merge `6f09471`). Validado en el lab: los 18 collectors corren con datos reales y quedan `FIELD_VALIDATED` en `LAB-OL8-19C-CDBROOT-ASM`. La primera pasada detectó fechas crudas rechazadas por el adaptador y un `FROM dual` faltante; se corrigieron antes de aprobar. Aprobación humana registrada: `AUTH-COLLECTOR-FACTORY-B1`, revisor `REV-DBAMANAGER`, `2026-09-30T18:01:57Z`, contra el digest `eac464b6…fd0255b` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/COLLECTOR_FACTORY.md`.

#### Added

- `python3 -m scripts.collector_factory.generate [--check|--write]`:
  - genera collectors del gateway desde queries certificadas, a partir de una base de conocimiento de columnas y de lotes;
  - incluye un control de deriva.
- Lote B1: 18 collectors para `/healthcheck` Oracle Core y tablespaces, que llevan el catálogo a 39.
  - Los carga `mcp_gateway/catalog/collectors.factory.json` con las mismas reglas de default-deny.
  - Los implementa el adaptador `oracle_sql` del lab, con alias de columna.
- Tipo de campo `parameter_name`: se puede conservar (`KEEP`) sólo en un campo con ese nombre y con forma de nombre de parámetro Oracle.
- `tests/test_collector_factory.sh` (P18, 12 casos, 9 mutaciones detectadas).

#### Changed

- Las queries de collectors seleccionan sólo lo que exponen: columnas calculadas en la base **sustituyen** a fechas crudas, rutas y texto libre.
  - Edades en horas en `Q-DISC-INSTANCE-001`, `Q-ORA-INSTANCE-STATE-001`, `Q-ORA-JOBS-SUMMARY-001`, `Q-ORA-DIAGNOSTICS-ADR-001` y `Q-ORA-ARCHIVE-001`.
  - `Q-ORA-ARCHIVE-001` agrega además el tipo de destino y el indicador de error.
  - `Q-ORA-PARAMETERS-001` y `Q-ORA-SPFILE-001` descomponen el valor en número, flag, versión o palabra clave.

#### Fixed

- `Q-ORA-UNDO-001` 1.0.1: faltaba `FROM dual` (ORA-00923), detectado en la primera ejecución real en el lab.

### `/change security|documentation` — CHG-ESTACK-HUMAN-EVIDENCE-001 — evidencia reportada por humano

Rama `change/human-evidence` sobre `main` (`6f09471`, con B1), integrada a `main` vía PR #28 (merge `0245579`). Es la ruta de respaldo: para queries sin collector o bases a las que el stack no puede conectarse. Aprobación humana registrada: `AUTH-HUMAN-EVIDENCE-001`, revisor `REV-DBAMANAGER`, `2026-09-30T22:00:14Z`, contra el digest `13b45f65…d008c7bf` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/HUMAN_EVIDENCE.md`.

#### Added

- `python -m human_evidence request|ingest`:
  - `request` genera el script SQL*Plus con el SELECT certificado exacto (116 de 129 queries en 19c).
  - `ingest` sanea localmente el CSV del DBA a `evidence/sanitized/EVD-HR-*.json`, con nivel `HUMAN_REPORTED` y techo `PROBABLE_CAUSE`.
- Saneamiento por columna:
  - el spec del collector del gateway es la autoridad cuando existe; si no, se aplican los overrides y después la heurística;
  - los valores con forma de secreto se descartan y las rutas, IPs y hosts se enmascaran;
  - los alias HMAC son estables por scope.
- `config/human-evidence-policies.json` y `tests/test_human_evidence.sh` (P17, 18 casos, 11 mutaciones detectadas).
- Integración con la fábrica B1: catálogo combinado, alias de columna del lab y validación de forma por tipo del spec.
- Nivel `HUMAN_REPORTED` en la política de validación en campo, `docs/CONTRACTS.md` y el orquestador, que puede emitir solicitudes de evidencia cuando falta el collector.

## [0.22.0] — 2026-09-29 — `v0.22.0-observed-context` — 6 cambios: pseudo-columnas, arquitectura observada, RU observado, revalidación LAB-007, TEMP por PDB, SIGPIPE en tests

El contexto del ambiente pasa de declarado a **observado**:
- la discovery detecta RAC, ASM, Data Guard, rol y familia de SO;
- la identidad aporta el RU;
- la validación en campo usa lo observado y reporta toda diferencia con lo declarado.

El diccionario coincide con el catálogo real de 19c salvo Statspack, que no está instalado. 5 queries más pasan a `FIELD_VALIDATED` en el lab. La suite queda sin fallos aleatorios por SIGPIPE. Los 6 cambios fueron aprobados por revisión humana. Regresión local (macOS, bash 5.3): 969/969; CI de `main` en verde en los tres sistemas.

### `/change compatibility|documentation` — CHG-ESTACK-DICT-PSEUDO-COLUMNS-001 — valores de fila en lugar de pseudo-columnas

Rama `change/dict-pseudo-columns` sobre `main` (`ca8a26b`), integrada a `main` vía PR #20 (merge `f5a057a`). Validado en el lab (19c): la verificación del diccionario sólo reporta Statspack (no instalado). `Q-DICT-VERIFY-*` revalidadas en campo con su SQL nuevo. Aprobación humana registrada: `AUTH-DICT-PSEUDO-COLUMNS-001`, revisor `REV-DBAMANAGER`, `2026-09-29T00:37:12Z`, contra el digest `6560fd0c…799e5ac` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/DICT_PSEUDO_COLUMNS.md`.

#### Fixed

- Diccionario: `V$DATAGUARD_STATS.TRANSPORT_LAG`/`APPLY_LAG` y `V$PGASTAT.PGA_AGGREGATE_LIMIT_ROW` no eran columnas. Los valores que filtran las queries pasan a `row_values:`.

#### Added

- `row_values:` en `compatibility/oracle-dictionary/views.yaml` y `tests/test_dictionary_row_values.sh`.

### `/change query|compatibility|security` — CHG-ESTACK-DISC-ARCHITECTURE-001 — arquitectura observada frente a la declarada

Rama `change/disc-architecture` sobre `change/dict-pseudo-columns` (`4cca5cb`), integrada a `main` vía PR #21 (merge `72e973c`). Validado en el lab (19c): la arquitectura observada coincide con la declarada (ASM, sin RAC ni Data Guard, PRIMARY, LINUX). El primer intento mostró que los nombres de plataforma no se pueden listar de antemano, así que la familia de SO se calcula en la base. Aprobación humana registrada: `AUTH-DISC-ARCHITECTURE-001`, revisor `REV-DBAMANAGER`, `2026-09-29T02:06:54Z`, contra el digest `fadf6bf3…4f199a1e` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/DISC_ARCHITECTURE.md`.

#### Added

- `Q-DISC-ARCHITECTURE-001`: hechos agregados de RAC, ASM, rol/Data Guard y familia de SO (calculada en la base), sin nombres. `mcp_gateway/architecture.py` los deduce. `diagnostics.collect` agrega `architecture_check` y la limitación `DECLARED_ARCHITECTURE_MISMATCH`, y con datos REAL la validación en campo usa lo observado en esa sesión. `mcp_gateway_lab` 0.6.0.

### `/change compatibility|documentation` — CHG-ESTACK-VALIDATION-RU-001 — Release Update observado para la validación en campo

Rama `change/validation-ru` sobre `change/disc-architecture` (`c2d8a36`), integrada a `main` vía PR #22 (merge `9c4ef7c`). Validado en el lab (19c): RU observado 19.32 igual al declarado; la identidad y la arquitectura siguen `FIELD_VALIDATED`. Aprobación humana registrada: `AUTH-VALIDATION-RU-001`, revisor `REV-DBAMANAGER`, `2026-09-29T03:08:26Z`, contra el digest `14b4f979…e1dab6ec` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/VALIDATION_RU.md`.

#### Added

- `release_update_check` en el `collect` de `Q-DISC-IDENTITY-001`: el RU observado (18c+) reemplaza al declarado para la validación en campo de la sesión, y la diferencia se reporta con `DECLARED_RELEASE_UPDATE_MISMATCH`.

### `/change query|security` — CHG-ESTACK-LAB-REVALIDATE-007 — revalidación en el lab de las queries corregidas en LAB-007

Rama `change/lab-revalidate-007` sobre `change/validation-ru` (`1c41e31`), integrada a `main` vía PR #23 (merge `69edc88`). Validado en el lab (19c): las 3 queries corregidas en LAB-007 pasan a `FIELD_VALIDATED`. Aprobación humana registrada: `AUTH-LAB-REVALIDATE-007`, revisor `REV-DBAMANAGER`, `2026-09-29T03:53:33Z`, contra el digest `7cc271f8…41ce37ca` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/LAB_REVALIDATE_007.md`.

#### Added

- Collectors `Q-RMAN-BACKUP-DEVICE-001`, `Q-SEC-PROXY-AUTHENTICATION-001` y `Q-ASM-TOPOLOGY-001` (nombres MASK), en el gateway y en el lab (`mcp_gateway_lab` 0.7.0).

#### Changed

- Sanitizador: `identifier` admite un `+` inicial (convención de ASM).
- `Q-ASM-TOPOLOGY-001`: familia `11g` canónica (piso 11.2 sin cambios).

### `/change query|skill` — CHG-ESTACK-CDB-TEMP-USAGE-001 — uso de TEMP por PDB sin `JOIN` por número de archivo

Rama `change/cdb-temp-usage` sobre `change/lab-revalidate-007` (`bd39a30`), integrada a `main` junto con PR #25 (merge `00000b4`; la rama de #25 la contenía, y GitHub cerró la PR #24 como integrada). Validado en el lab (19c): uso de TEMP de `PRUEBAS` no nulo desde root; `Q-CDB-TEMP-001` y las 5 `Q-DICT-VERIFY` regeneradas quedan `FIELD_VALIDATED`. Aprobación humana registrada: `AUTH-CDB-TEMP-USAGE-001`, revisor `REV-DBAMANAGER`, `2026-09-29T04:36:11Z`, contra el digest `dfc5dd3d…380f6dc6` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/CDB_TEMP_USAGE.md`.

#### Fixed

- `Q-CDB-TEMP-001` 2.0.0 (breaking): uso de TEMP por PDB y tablespace desde `GV$SORT_SEGMENT`. `V$TEMP_SPACE_HEADER`, consultada desde root, sólo expone el root (confirmado en el lab), y por eso la 1.0.0 devolvía uso nulo. Diccionario: + `V$SORT_SEGMENT`/`GV$SORT_SEGMENT`. Skill `multitenant/pdb-temp` 1.1.0; collector habilitado en el lab (`mcp_gateway_lab` 0.8.0).

### `/change documentation|compatibility` — CHG-ESTACK-TEST-SIGPIPE-001 — tests sin tuberías hacia `grep -q`

Rama `change/test-sigpipe` sobre `change/cdb-temp-usage` (`d565237`), integrada a `main` vía PR #25 (merge `00000b4`). La PR se integró 5 s después de abrirse, antes de que terminara su CI; la CI de `main` sobre `00000b4` pasó en ubuntu, macos y windows. Aprobación humana registrada: `AUTH-TEST-SIGPIPE-001`, revisor `REV-DBAMANAGER`, `2026-09-29T19:54:04Z`, contra el digest `a5306538…cc7124` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/TEST_SIGPIPE.md`.

#### Fixed

- Fallos aleatorios por SIGPIPE bajo `pipefail` (`echo: write error: Broken pipe` en la CI de macOS): 396 tuberías hacia `grep -q` reescritas en 296 tests (here-string o `grep -c >/dev/null`), con las 4943 líneas de verificación idénticas antes y después.

#### Added

- `tests/test_no_pipe_into_early_exit_grep.sh`.

## [0.21.0] — 2026-09-28 — `v0.21.0-field-validation-matrix` — `/change compatibility|documentation|security` — CHG-ESTACK-VALIDATION-MATRIX-001 — validación en campo por query y contexto

Rama `change/validation-matrix` sobre `main` (`3e8f8e0`), commit `d290505`, integrada a `main` vía PR #18 (merge `72da5bb`); CI en verde en ubuntu, macos y windows antes del merge. Aprobación humana registrada: `AUTH-VALIDATION-MATRIX-001`, revisor `REV-DBAMANAGER`, `2026-09-28T19:10:11Z`, contra el digest `7252a507…d5c6201` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/FIELD_VALIDATION_MATRIX.md`.

### Added

- `config/field-validation-registry.json` y `mcp_gateway/field_validation.py`: niveles `FIELD_VALIDATED` / `FIELD_VALIDATED_OTHER_CONTEXT` / `DOCUMENTATION_ONLY` por query (atada a su `query_sha256`) y contexto. El contexto cubre versión con RU, contenedor, rol, RAC, ASM, Data Guard y SO. Carga inicial: 11 queries validadas en el lab 19c.
- `field_validation` en `diagnostics.collect`, `get_evidence` y `describe_collector`. En `analyze_incident`, techo `PROBABLE_CAUSE` y limitación `EVIDENCE_NOT_FIELD_VALIDATED` por evidencia no validada en campo.
- `policies/field-validation-policy.md`. `validation_level` en el Result Package (`docs/CONTRACTS.md`, orquestador, `CLAUDE.md`).
- Targets: campos opcionales `os` y `release_update`.

### Regression

- macOS con bash 5.3: 966/966 antes y 967/967 después.

## [0.20.0] — 2026-09-27 — `v0.20.0-dictionary-19c-fixes` — CHG-ESTACK-ORA19C-LAB-005 + CHG-ESTACK-ORA19C-LAB-007

El diccionario y las queries certificadas quedan coherentes con el catálogo real de 19c: la verificación en el lab reporta sólo los 5 hallazgos esperados (Statspack no instalado y 3 pseudo-columnas, `CHG-REQ-DICT-PSEUDO-COLUMNS`). Seis queries que fallaban en Oracle real quedan corregidas. Ambos cambios aprobados por revisión humana, con CI en verde en ubuntu, macos y windows antes de cada merge. Regresión local (macOS, bash 5.3): 966/966.

### `/change query|compatibility|skill` — CHG-ESTACK-ORA19C-LAB-005 — `V$BACKUP_REDOLOG` sin `COMPLETION_TIME`

Rama `change/dict-backup-redolog-v2` sobre `0.19.0` (el trabajo original de `change/dict-backup-redolog`, `f565d7d`, reaplicado), commits `dfd17ba`, `1516670` y `073efc8`, integrada a `main` vía PR #15 (merge `16d006e`). Validado en el lab (19c): la verificación del diccionario ya no reporta `V$BACKUP_REDOLOG.COMPLETION_TIME` (476 tokens, 12 discrepancias restantes → `CHG-REQ-DICT-19C-FIXES`). Aprobación humana registrada: `AUTH-ORA19C-LAB-005`, revisor `REV-DBAMANAGER`, `2026-09-27T04:45:18Z`, contra el digest `85c3e5ad…2a45c1f1f` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Origen:
`CHG-REQ-DICT-BACKUP-REDOLOG`, detectado al validar CHG-ESTACK-ORA19C-LAB-004 en el lab. Ver `docs/ORACLE19C_LAB_DICT_FIX.md`.

#### Fixed

- `compatibility/oracle-dictionary/views.yaml`: se retira `V$BACKUP_REDOLOG.completion_time`, declarada por error desde Fase 7. La vista no tiene esa
  columna (Oracle Database Reference 19c; confirmado en Oracle real).
- `Q-RMAN-ARCHIVELOG-BACKUP-001` **2.0.0 (breaking)**: se retira `completion_time` de V1 y V2. En Oracle real fallaba con `ORA-00904` en 10g–23ai.
  Sigue respondiendo qué secuencias tienen backup, por thread.

#### Changed

- `rman/backup-freshness` 1.1.0: la frescura de archivelog proviene de `Q-RMAN-BACKUP-FRESHNESS-001` (antigüedad calculada en la base), no de
  `Q-RMAN-ARCHIVELOG-BACKUP-001`. `rman/archivelog-backup` no cambia (sólo usa `backed_up` por secuencia).

#### Added

- `tests/test_backup_redolog_has_no_completion_time.sh`: guardia de regresión que revisa cada tramo `UNION [ALL]` de cada sentencia certificada
  sobre `v$backup_redolog` y el diccionario; probada con mutaciones.

#### Regression

- `Q-DICT-VERIFY-001` … `-005` regeneradas: `V$BACKUP_REDOLOG.COMPLETION_TIME` sale del diccionario, así que la verificación en el lab deja de reportarla.
- Errata del registro original: los "13 fallos preexistentes" eran exclusivos de macOS con bash 3.2, y ahí el validador estático no validaba (ver 0.18.0).

### `/change query|compatibility|skill` — CHG-ESTACK-ORA19C-LAB-007 — correcciones del diccionario y de 5 queries (19c)

Rama `change/dict-19c-fixes` sobre LAB-005 (`073efc8`), commits `33bf6f6` y `f3953a1` (más `8ac9c19`, merge de `main`), integrada a `main` vía PR #16 (merge `acc606f`). Validado en el lab (19c): 487 tokens, sólo quedan los 5 hallazgos esperados (Statspack y pseudo-columnas); `GV$GES_STATISTICS` era un falso positivo del verificador anterior. Aprobación humana registrada: `AUTH-ORA19C-LAB-007`, revisor `REV-DBAMANAGER`, `2026-09-27T05:22:22Z`, contra el digest `9eb0d4e1…1c68ecbf` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/ORACLE19C_LAB_DICT_19C_FIXES.md`.

#### Fixed

- 5 queries certificadas que fallaban en Oracle real, a 2.0.0 (breaking): `Q-RMAN-BACKUP-DEVICE-001` (sin `physical_device_name`), `Q-SEC-PROXY-AUTHENTICATION-001` (`FLAGS` desde 11.2 en lugar de `authorization_constraint`; skill `security/proxy-authentication` 1.1.0), `Q-SEC-DATA-REDACTION-POLICIES-001` (sin `REDACTION_COLUMNS.policy_name`), `Q-ASM-TOPOLOGY-001` (`V$ASM_CLIENT` en lugar de `GV$ASM_INSTANCE`), `Q-RAC-GES-GCS-001` (`GV$SYSSTAT` en lugar de `GV$GCS_STATISTICS`).
- Diccionario: retira columnas y vistas inexistentes; `V$STANDBY_LOG.groups` → `group#`.
- Verificador del diccionario: resuelve nombres por sinónimo público (`DBA_SYNONYMS`) en lugar de suponer `V$X → V_$X`.

#### Added

- `tests/test_no_known_nonexistent_views.sh`: las vistas confirmadas como inexistentes no pueden volver.

## [0.19.0] — 2026-09-26 — `v0.19.0-ci-dictionary-verify` — CHG-ESTACK-CI-MATRIX-001 + CHG-ESTACK-ORA19C-LAB-006

Dos cambios aprobados por revisión humana e integrados por separado: la suite corre en CI en Windows, Linux y macOS, y el diccionario se verifica contra el catálogo real de 19c. `main` pasa la suite completa en los tres sistemas. Regresión local (macOS, bash 5.3): 964/964.

### `/change security|documentation` — CHG-ESTACK-CI-MATRIX-001 — suite en CI: Windows, Linux y macOS

Rama `change/ci-matrix` sobre `main` (`ab6c90c`), commits `f00f0f5`, `1ba3722`, `d9be79d` y `215f72c`, integrada a `main` vía PR #12 (merge `70e2f31`). Validado en GitHub Actions: 963/963 en ubuntu, macos y windows (ejecución 2, `1ba3722`). Aprobación humana registrada: `AUTH-CI-MATRIX-001`, revisor `REV-DBAMANAGER`, `2026-09-26T04:46:29Z`, contra el digest `5c1282f8…79dc9ef` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/CI_MATRIX.md`.

#### Added

- `.github/workflows/tests.yml`: `tests/run-all.sh` en `ubuntu-latest`, `windows-latest` y `macos-latest` (bash ≥ 4 vía Homebrew), con Python 3.13. Solo lectura (`contents: read`), sin secretos, sin lab y con acciones fijadas por SHA.
- `tests/test_ci_workflow_is_read_only.sh`: guard de seguridad de los workflows (12 mutaciones detectadas).

#### Fixed

- P15 en Linux (defecto de 0.18.0 detectado por la primera ejecución de la CI): 4 casos que lanzan el CLI lab real con `macos_keychain` salen como `[SKIP]` explícito fuera de macOS (`macos_test`).
- `release_readiness` en Windows: `bash`/`git` se resuelven por PATH. `subprocess` elegía `System32\bash.exe` (lanzador de WSL) y el log de evidencia salía vacío.
- Workflow en macOS: solo se expone `bash` de Homebrew; antes también tapaba el `python3` 3.13 de `setup-python`.

#### Regression

- macOS con bash 5.3: 962/962 antes y 963/963 después.

### `/change query|compatibility|security` — CHG-ESTACK-ORA19C-LAB-006 — verificación del diccionario contra el catálogo real (19c)

Rama `change/lab-dict-verify` sobre `main` (`ab6c90c`), commits `ddd7cac`, `05640eb` y `51e9df2` (más `7badd7f`, merge de `main` con el conflicto de `CHANGELOG.md` resuelto), integrada a `main` vía PR #13 (merge `996ebbb`); CI en verde en ubuntu, macos y windows antes del merge. Validado en el lab (19c, `CDB$ROOT`, con `SELECT_CATALOG_ROLE`): 477 pares verificados, 13 discrepancias, incluido el control positivo `V$BACKUP_REDOLOG.COMPLETION_TIME`; 6 afectan a queries certificadas (`CHG-REQ-DICT-19C-FIXES`). Aprobación humana registrada: `AUTH-ORA19C-LAB-006`, revisor `REV-DBAMANAGER`, `2026-09-26T04:46:29Z`, contra el digest `6d9da119…6177e8` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/ORACLE19C_LAB_DICT_VERIFY.md`.

#### Added

- `Q-DICT-VERIFY-001` … `-005`, **generadas** desde `compatibility/oracle-dictionary/views.yaml` por `scripts/dict_verify/generate.py`. La base compara 477 pares `VISTA.COLUMNA` declarados para 19c contra `DBA_TAB_COLUMNS` y devuelve sólo discrepancias (`COLUMN_NOT_FOUND`/`VIEW_NOT_FOUND`) + una fila `CHECKED`. Nombres como enums acotados al diccionario; cada sentencia cabe en el techo de 4000 caracteres del lanzador lab.
- Collectors en el gateway (fixture sintético) y en el adaptador lab (`mcp_gateway_lab` `0.5.0`); registro de readiness con 85 componentes.
- `tests/test_dict_verify_queries_match_dictionary.sh`: guard de deriva entre el diccionario, las queries y los collectors.

## [0.18.0] — 2026-09-24 — `v0.18.0-portability` — `/change compatibility|documentation` — CHG-ESTACK-PORTABILITY-001 — portabilidad Windows/macOS/Linux

Rama `change/portability-001` sobre `main` (`a00ea2c`), commits `476fe03`, `11a71dc` y `afd5c7b`, integrada a `main` vía PR #10 (merge `20c817a`). Validado en Windows (Git Bash 5.3: 961/962, el único fallo es `test_p14_mutation_controls` en suite, que aislado pasa, igual que en la línea base) y en macOS (957/962: 5 FAIL explícitos por bash < 4). Aprobación humana registrada: `AUTH-PORTABILITY-001`, revisor `REV-DBAMANAGER`, `2026-09-24T22:13:34Z`, contra el digest `435b2511…71b691` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`). Ver `docs/PORTABILITY_CHG001.md`.

### Fixed

- `test_sql_static_validator`: `SYSDATE`, `SYSTIMESTAMP`, `KEEP`, `DENSE_RANK`, `FIRST` y `LAST` ya no se toman por columnas (falsos positivos en Windows desde 0.17.0).
- Tests con `\s` en ERE, `grep '…\|…'` en BRE o `` \` `` en el patrón, que no son portables entre GNU y BSD: `*_no_delegation_loop` ×5, `test_pdb_*_columns_valid` ×2, `test_rman_*_variant_*` ×5, `test_hugepages_calculation` y `test_collectors_are_allowlisted` (este último en GNU grep no revisaba ninguna fila).
- `mcp_gateway_lab`: fuera de POSIX, y con `macos_keychain` fuera de macOS, rechaza con texto fijo en vez de un traceback. P15 marca los casos POSIX-only como `[SKIP]` explícito, con 2 casos nuevos que corren en toda plataforma.

### Changed

- `test_sql_static_validator` y `test_fixture_query_variant_resolution` fallan explícitamente con bash < 4 (macOS `/bin/bash` 3.2), donde antes pasaban sin validar.

### Errata

- Los "13 fallos preexistentes" que declaran 0.15.0–0.17.0 eran exclusivos de macOS, y los PASS del validador estático que se citan en macOS no validaron columnas.
## [0.17.0] — 2026-09-23 — `v0.17.0-oracle19c-lab-rman` — `/change query|security` — CHG-ESTACK-ORA19C-LAB-004 — lote 2 RMAN: frescura de backups y resumen de jobs

Rama `change/lab-rman-freshness` sobre `main` (`cdd6f62`), commit `c1fcf82`, integrada a `main` vía PR #8 (merge `dad3def`). Aprobación humana
registrada: `AUTH-ORA19C-LAB-004`, revisor `REV-DBAMANAGER`, `2026-09-23T19:40:02Z`, contra el digest `f9e9e27c…1fddaf`. El motor informa
`APPROVED_BY_HUMAN` con verificación `STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`: comprueba la estructura y el digest, no la identidad del firmante. Validado
en el lab desde `CDB$ROOT`: frescura con 5 filas (sin backups de datos ni de archivelogs; un autobackup de controlfile/SPFILE de hace ~25 h) y
jobs con 0 filas, confirmado por el DBA. El primer intento reveló que `V$BACKUP_REDOLOG` no tiene `COMPLETION_TIME`; la query se corrigió antes de
certificarse, y el defecto previo del diccionario y de `Q-RMAN-ARCHIVELOG-BACKUP-001` queda como `CHG-REQ-DICT-BACKUP-REDOLOG`. Origen: REC-0009 / FND-0008 de `ANA-20260922-002`; decisión del DBA: opción C
(antigüedad calculada en la base, sin fechas absolutas). Ver `docs/ORACLE19C_LAB_RMAN.md`.

### Added

- Queries certificadas `Q-RMAN-BACKUP-FRESHNESS-001` (horas desde el último full/level 0, incremental, archivelog, controlfile y SPFILE, sobre
  `V$BACKUP_DATAFILE`/`V$BACKUP_REDOLOG`/`V$BACKUP_SET`/`V$BACKUP_SPFILE`) y `Q-RMAN-JOB-SUMMARY-001` (por `INPUT_TYPE` sobre
  `V$RMAN_BACKUP_JOB_DETAILS`). Variante única `V1` `10.2`–`23.0`, sin Top-N ni `CON_ID`. Las 14 `Q-RMAN-*` existentes no cambian.
- Ambas en el catálogo del gateway (fixture sintético en `fixture-primary-19c`) y en el adaptador lab (`mcp_gateway_lab` `0.4.0`); registro de
  readiness con 80 componentes.

### Regression

- 949/962 antes y después, con los mismos 13 fallos preexistentes. P15: adapter 21 → 23, security 30 → 32 casos.

## [0.16.0] — 2026-09-23 — `v0.16.0-oracle19c-lab-domains` — `/change security|compatibility` — CHG-ESTACK-ORA19C-LAB-003 — lote 1 de dominios en el lab: tablespaces/TEMP por PDB y FRA

Rama `change/lab-domains-batch1` sobre `main` (`053e461`), commit `1a7d11d`, integrada a `main` vía PR #6 (merge `b885e90`). Aprobación humana
registrada: `AUTH-ORA19C-LAB-003`, revisor `REV-DBAMANAGER`, `2026-09-23T18:00:27Z`, contra el digest `6506894a…d795c`. El motor informa
`APPROVED_BY_HUMAN` con verificación `STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`: comprueba la estructura y el digest, no la identidad del firmante.
Validado en el lab desde `CDB$ROOT`: tablespaces de `PRUEBAS` (`con_id` 3) y FRA con evidencia REAL. `Q-CDB-TEMP-001` devolvió asignación sin uso,
así que no se habilita en el lab (decisión del DBA). Origen: REC-0002 de `ANA-20260922-002`.
Ver `docs/ORACLE19C_LAB_DOMAINS.md`.

### Added

- Collectors `Q-CDB-TABLESPACES-001`, `Q-CDB-TEMP-001` (`CDB_ROOT_ONLY`) y `Q-RMAN-FRA-USAGE-001` en el catálogo del gateway; en el adaptador lab
  (`mcp_gateway_lab` `0.3.0`) sólo tablespaces y FRA. Nombres de tablespace MASK; la ruta de la FRA y el `autoextend` (poco fiable en la query certificada) no se exponen.
- Target fixture SYNTHETIC `fixture-cdb-root-19c` con los 3 collectors; registro de readiness con 78 componentes.
- `evaluate_capability`: `CDB_ROOT_ONLY` → `NOT_APPLICABLE` fuera de `CDB_ROOT`, `ENVIRONMENT_UNKNOWN` si el contenedor es desconocido.

### Changed

- Techos del perfil lab: `max_rows` 5 → 200, `max_output_bytes` 4096 → 65536, `call_timeout_ms` 10000 → 20000. Cada llamada sigue aplicando
  min(perfil, query certificada, collector).

### Fixed

- Filas de más en el lab (desde LAB-001): el adapter trae `max_rows + 1` filas para detectar truncamiento y el gateway las devolvía todas sin
  avisar. Ahora el gateway aplica el `row_cap` del adapter y marca `ROWS_TRUNCATED_TO_LIMIT`.

### Deferred

- `CHG-REQ-LAB-RMAN-TIMESTAMPS` (jobs/estado RMAN: `DATE` sin zona horaria), `CHG-REQ-QUERY-CDB-TEMP-USAGE` (join con
  `GV$TEMP_SPACE_HEADER` sin uso desde root), `CHG-REQ-QUERY-CDB-TBS-AUTOEXTEND`, `CHG-REQ-TEST-BSD-GREP`
  (los 5 `test_rman_*_variant_*` fallan en macOS por `grep '\|'`, no por el catálogo).

### Regression

- 949/962 antes y después, con los mismos 13 fallos preexistentes. P15: adapter 18 → 21, security 27 → 30 casos.

## [0.15.0] — 2026-09-23 — `v0.15.0-oracle19c-lab` — `/change security|compatibility` — CHG-ESTACK-ORA19C-LAB-002 — `Q-ORA-RESOURCE-LIMITS-001` en el adaptador `oracle_sql` de laboratorio

Rama `feature/oracle19c-readonly-lab`, junto con CHG-ESTACK-ORA19C-LAB-001 en el commit `d56f95d`, integrada a `main` vía PR #3 (merge `7eb585f`).
Aprobación humana registrada: `AUTH-ORA19C-LAB-002`, revisor `REV-DBAMANAGER`, `2026-09-23T15:16:57Z`, contra el digest
`22cb98cb…c39d6`. El motor informa `APPROVED_BY_HUMAN` con verificación `STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`: comprueba la estructura y el
digest, no la identidad del firmante. Tag `v0.15.0-oracle19c-lab` sobre `8a62cdd` (PR #4). Validado en el lab: una sesión en la PDB no ve filas de `V$RESOURCE_LIMIT` (FAIL para `PDB`). Por decisión del DBA,
el target lab pasó a `CDB$ROOT` con usuario común `C##` y nueva autorización humana; desde root, evidencia REAL de 4 filas de instancia
(`docs/ORACLE19C_LAB_COLLECTORS.md` §6, §9b). Pendiente
de HUMAN REVIEW. Sin commit, merge, tag ni despliegue. Origen: `ANA-20260922-002` (REC-0001 parcial, REC-0005). Ver `docs/ORACLE19C_LAB_COLLECTORS.md`.

### Added

- `mcp_gateway_lab` `0.2.0`: `Q-ORA-RESOURCE-LIMITS-001` en `SUPPORTED_COLLECTORS`. Sigue la misma secuencia de guardas (sólo lectura →
  sesión/privilegios → identidad → query), y se habilita sólo si el targets file privado lo lista y el DBA otorgó `SELECT` sobre `V_$RESOURCE_LIMIT`.
  `Q-ORA-PROCESSES-SUMMARY-001` se descartó por mínimo privilegio (decisión del DBA): no se implementa y el lanzador lo rechaza.
- `sqlsource`: resolución de la variante **implícita** (`docs/QUERY_VARIANTS.md`), sólo con una entrada `implicit_full_range` +
  `COMPATIBLE` de `config/query-compatibility-matrix.yaml` para el mismo archivo y la versión cubierta; si no, falla cerrado.
- Conversión tipada en el adaptador para campos `integer`/`integer_or_unlimited` que Oracle devuelve como `VARCHAR2` con relleno (dígitos estrictos
  → `int`, `UNLIMITED`). Cualquier otro valor lo descarta el sanitizer.
- Pruebas P15: adapter 14 → 18 y security 22 → 27 casos (incluye target `CDB_ROOT` con usuario común y rechazo de sesión que cae en una PDB). Mutaciones detectadas: variante implícita sin `COMPATIBLE`, sin rango, conversión laxa,
  query antes de la identidad, estado de adapter sin `implemented_collectors`.

### Fixed

- `diagnostics.describe_collector` (`mcp_gateway/adapters.py`, `gateway.py`): `adapter_status` refleja el registro vivo por colector
  (`LAB_ENABLED` / `UNSUPPORTED` en el lab). Antes publicaba el `DISABLED` estático de `collectors.json` (FND-0004 de `ANA-20260922-002`). El runtime
  por defecto responde igual que antes.

### Deferred (CHG-REQ propuestos, sin implementar)

- `CHG-REQ-LAB-ALERTLOG` (alert log vía `V$DIAG_ALERT_EXT` o adapter de archivos), `CHG-REQ-LAB-DOMAINS` (tablespaces/RMAN/PDB/seguridad por
  lotes), `CHG-REQ-LAB-CONTAINER` (contexto de contenedor como evidencia).

### Regression

- 949/962 antes y después. Los 13 fallos son los mismos, preexistentes y ajenos a este cambio.

## [0.15.0] — 2026-09-22 — `v0.15.0-oracle19c-lab` — `/change security|compatibility` — CHG-ESTACK-ORA19C-LAB-001 — adaptador `oracle_sql` de laboratorio (Oracle 19c, sólo lectura)

Rama `feature/oracle19c-readonly-lab`, commit `d56f95d`, integrada a `main` vía PR #3 (merge `7eb585f`). Aprobación humana en la sesión `/change`
(conversacional; no es un registro externo verificable: el motor sólo registró `AUTH-*` para LAB-002). Gobernanza `GOV-LAB-ORA19C-001` / `RSK-010`
(`config/governance/`) sigue sin aplicar, pendiente del revisor.
**No** declara preparación para producción: `READY_FOR_REAL_ENVIRONMENT_PILOT` sigue en `NO`. Ver `docs/ORACLE19C_LAB_ADAPTER.md`.

### Added

- `mcp_gateway_lab/` (paquete separado del runtime stdlib-only): `python -m mcp_gateway_lab {validate-config|check|serve}`. `OracleSqlAdapter`
  (`python-oracledb` thin): un target `NON_PRODUCTION` con autorización humana que vence (≤ 90 días); password desde el Keychain de macOS en cada
  conexión; `SET TRANSACTION READ ONLY`; guardas de sesión (`ISDBA`, cuentas de Oracle, privilegios de sistema ⊆ `CREATE SESSION`/`SELECT ANY
  DICTIONARY`); validación de servicio, versión, rol, contenedor y `db_name` antes de devolver evidencia; SQL certificado con hash verificado en
  cada llamada; límites de tiempo, filas, bytes, tipos y concurrencia; `rollback` + `close` siempre. Único colector: `Q-DISC-IDENTITY-001`.
- `tests/p15/` + `tests/test_p15_oracle_lab_adapter.sh` (14 casos funcionales) y `tests/test_p15_oracle_lab_security.sh` (22 casos negativos),
  con driver y Keychain simulados (sin Oracle, red ni Keychain real).
- `docs/ORACLE19C_LAB_ADAPTER.md`: alcance, controles, aprovisionamiento para ejecución humana del DBA, comandos macOS de instalación, configuración,
  prueba, registro en Claude Code, desconexión y retiro; gobernanza propuesta (`GOV-LAB-ORA19C-001`, `RSK-010`) para la revisión humana.

### Changed

- `mcp_gateway/common.py`: estado `AdapterStatus.LAB_ENABLED` (no es `VERIFIED_LAB`/`PILOT_VALIDATED`); errores fijos `E_TARGET_MISMATCH`,
  `E_PRIVILEGES_EXCESSIVE`, `E_AUTHORIZATION_EXPIRED`, `E_BUSY`.
- `mcp_gateway/catalog.py`: `evaluate_capability` acepta `LAB_ENABLED` como adaptador ejecutable.
- `mcp_gateway/gateway.py` / `server.py`: la procedencia (`FIXTURE`/`REAL`) y `collected_at_utc` se conservan en `get_evidence` y
  `analyze_incident`; en modo laboratorio, las instrucciones y las descripciones de tools no afirman datos sintéticos. El modo por defecto responde igual que antes.
- `.gitignore`: perfiles y targets privados de laboratorio.

## [0.14.1] — 2026-09-22 — `v0.14.1-mcp-meta-params` — `/change compatibility|security` — CHG-ESTACK-MCP-META-001 — MCP gateway acepta `_meta` en `tools/call`

Rama `change/mcp-gateway-meta-params` sobre `v0.14.0-production-readiness-governance`, integrada a `main` vía PR #1 (merge `0abaf73`),
tag `v0.14.1-mcp-meta-params`. Aprobación humana en la sesión `/change` (conversacional; no es un registro externo verificable).

### Fixed

- `mcp_gateway/server.py` (gateway `1.0.0` → `1.0.1`, PATCH): `tools/call` rechazaba la llave reservada MCP `params._meta`, que Claude Code
  envía en cada llamada, así que todas las herramientas respondían `-32602 parameters are invalid`. Ahora `_meta` se acepta sólo como objeto,
  no se inspecciona, no se registra y no se pasa al gateway. Cualquier otra llave extra, o un `_meta` que no sea objeto, se sigue rechazando con `-32602`.

### Tests

- `tests/p13/check_protocol.py`: nuevo caso `tool_calls_accept_the_reserved_meta_key_but_still_reject_any_other_extra_key` (verificado
  con control negativo: falla contra el servidor anterior). El caso existente que rechaza `extra` se conserva sin cambios.

## [Unreleased] — 2026-09-20 — PHASE 14 — PRODUCTION READINESS, GOVERNANCE & E-STACK EVOLUTION

Rama `phase/14-production-readiness-governance` sobre la baseline `v0.13.0-mcp-diagnostic-gateway`. Entrega la capa de decisión
para preparar un piloto autorizado: registro de capacidades verificable, gate de release ejecutable, paquete de evidencias con
identidad de árbol, gobierno de cambios y runbooks. **No** habilita adaptadores reales: `READY_FOR_REAL_ENVIRONMENT_PILOT` es `NO`.
Ver `docs/PHASE_14_PRODUCTION_READINESS_GOVERNANCE.md`.

### Added

- `release_readiness/` (stdlib): `run`/`verify` (fingerprint SHA-256 antes/después, conteo de scripts únicos, veredictos fail-closed, redacción de
  rutas personales), `gate` (10 comprobaciones que ejecutan código; informes JSON/Markdown sanitizados; exit 0/1/2), `registry-check`,
  `governance-check`, `snapshot`.
- `config/production-readiness-registry.json` (75 componentes verificados contra el código), `config/governance/risk-register.json`
  (RSK-001..009 con responsable por rol) y `config/governance/lifecycle-records.json`.
- `mcp_gateway/versions.py` (resolución numérica de versiones), límites configurables **sólo a la baja** (`--operation-timeout`,
  `--max-session-calls`, `--max-rows`, `--max-message-bytes`) y `missing_privileges` en destinos (`INSUFFICIENT_PRIVILEGES`).
- 6 documentos: `PRODUCTION_READINESS`, `OPERATIONS_RUNBOOK`, `SECURITY_AND_PRIVACY`, `RELEASE_AND_ROLLBACK`, `GOVERNANCE_AND_EVOLUTION`,
  `PILOT_ACCEPTANCE_CHECKLIST`, más `PHASE_14_PRODUCTION_READINESS_GOVERNANCE`.
- 10 suites `tests/test_p14_*.sh` (registro, empaquetador, gate, threat model, operabilidad, gobierno, empaquetado reproducible, integración
  13→11→12, controles de mutación, consistencia documental).

### Changed

- Fail closed en versiones: metadatos de versión ausentes soportan **cero** versiones (antes, todas); el colector de alert log se limita a 11g+
  (ADR); los destinos aceptan versiones completas normalizadas a su familia y rechazan `latest`.
- `agents/estack-evolution-architect.md`, `agents/knowledge-curator/AGENT.md`, `agents/change-advisor/AGENT.md`, `SECURITY.md`,
  `ARCHITECTURE.md`, `README.md`.
- `tests/p13/check_security.py`: un caso de versión de destino se ajustó al nuevo comportamiento (`19.3.0` ahora es `19c`; el caso hostil es `latest`).

### Limitaciones declaradas

- Los adaptadores contra Oracle/OS reales siguen `DISABLED`/`CONTRACT_ONLY`; sin piloto no hay `PILOT_VALIDATED` ni `CERTIFIED`.
- stdio local no autentica a la persona; las aprobaciones son estructurales; los hashes dan integridad, no autenticidad; validado sólo en
  Windows con Git Bash y Python 3.13.

## [Unreleased] — 2026-09-19 — PHASE 13 — MCP DIAGNOSTIC GATEWAY & LOCAL INTEGRATION

Rama `phase/13-mcp-diagnostic-gateway` sobre la baseline `v0.12.0-change-documentation-knowledge`. Entrega un servidor MCP local real
por stdio (`python -m mcp_gateway`, JSON-RPC 2.0, Python stdlib) con cinco tools semánticas estáticas y datos **sintéticos de fixture**.
Ver `docs/PHASE_13_MCP_DIAGNOSTIC_GATEWAY.md`.

### Added

- `mcp_gateway/`: servidor (handshake, ciclo de vida, límites de tamaño/profundidad/volumen), registro estático de tools con esquemas
  cerrados, catálogo de 7 colectores y destinos sintéticos, autorización por llamada (destino, colector, adaptador, versión, rol, licencia,
  presupuesto), pipeline de evidencia (validación → política KEEP/MASK/HASH/TOKENIZE/DROP con denegación por defecto → digest → referencia
  opaca → auditoría final), puente a `rca_engine` (Fase 11) y a `change_documentation_knowledge` (Fase 12), auditoría local sin argumentos.
- Adaptadores: `fixture` `VERIFIED_FIXTURE`; `oracle_sql` `DISABLED`; `oracle_diag_file` y `os_readonly` `CONTRACT_ONLY`.
  Integración con entornos reales: `NOT_INTEGRATION_TESTED`.
- 7 suites `tests/test_p13_*.sh` (unit, protocolo por subproceso real, tools E2E, sanitización, seguridad/adversarial, integración Fase 11/12,
  mutation controls) y el dominio `mcp-gateway` en la matriz de capacidades.
- `docs/PHASE_13_MCP_DIAGNOSTIC_GATEWAY.md`, `mcp/claude-code.mcp.example.json` (sin credenciales).

### Changed

- `mcp/README.md`, `mcp/tool-manifest.md`, `collectors/README.md`, `SECURITY.md`, `ARCHITECTURE.md`, `config/capability-matrix.yaml`,
  `docs/CAPABILITY_MATRIX.md` y `tests/test_capability_matrix_schema.sh` (20 dominios).

### Limitaciones declaradas

- stdio local no autentica a la persona; MCP local no implica modelo local; los adaptadores reales no existen; verificado sólo en
  Windows (Git Bash, Python 3.13); la resolución por variantes de query permanece `CONTRACT_ONLY`.

## [Unreleased] — 2026-09-19 — PHASE 12 — CHANGE ADVISORY, DOCUMENTATION & KNOWLEDGE LIFECYCLE

Rama `phase/12-change-documentation-knowledge` sobre la baseline `v0.11.0-incident-rca`. Implementa (no sólo declara) una capa
local, determinista y de sólo lectura que transforma la salida real de `rca_engine` en asesoría de cambio para ejecución humana,
documentos reproducibles y conocimiento con ciclo de vida. Ver `docs/PHASE_12_CHANGE_ADVISORY_DOCUMENTATION_KNOWLEDGE_LIFECYCLE.md`.

### Added

- `change_documentation_knowledge/` (Python stdlib, 12 módulos): adaptador de contrato Phase 11 → Phase 12, frontera de saneamiento,
  advisory `CHG` (`NOT_EXECUTED_BY_ESTACK`), gobierno de evolución del e-stack, fábrica de documentos (RCA técnico, resumen ejecutivo,
  advisory, assessment, post-incident review), candidatos/quality gate/duplicados y conflictos, KB local con versiones inmutables y
  transiciones atadas a un registro de autorización humano **externo**, retrieval local con `NO_CERTIFIED_MATCH`, CLI
  (`advise`, `document`, `kb-candidate`, `kb-add`, `kb-transition`, `kb-search`, `kb-status`, `kb-review-due`).
- 18 skills: `change/{operational-advisory,impact-and-risk,compatibility-and-license-gates,manual-execution-plan,rollback-and-validation,stack-evolution-handoff}`,
  `documentation/{incident-rca-report,assessment-report,change-advisory-report,executive-summary,evidence-traceability}`, dominio nuevo
  `knowledge/{candidate-extraction,quality-gate,duplicate-and-conflict-review,version-and-provenance,review-and-approval,deprecation-and-retirement,retrieval}`
  (334 → 352 skills activos).
- `workflows/knowledge.md` y `.claude/commands/knowledge.md` (`/knowledge` no existía).
- Fixtures sintéticos `tests/fixtures/p12/`, pruebas funcionales `tests/p12/*.py` (aserciones sobre el CLI/JSON/Markdown/KB reales, incluido un control de mutation testing) y 10 tests `tests/test_p12_*.sh`. Cierre de validación (SECURITY TEST COMPLETION): la suite de seguridad **no estaba bloqueada** (17 s, exit 0, 21 casos propios, 94 invocaciones del CLI); se corrigieron dos defectos del arnés medidos y reproducidos — (1) los wrappers acumulaban toda la salida en una variable de shell, de modo que una ejecución lenta parecía colgada: ahora transmiten en vivo con un temporal acotado, y `P12_TIMING=1` imprime nombre y duración por caso; (2) `check_security` importaba `check_knowledge` dentro de un test y ejecutaba 22 casos ajenos (43 reportados vs 21 definidos): `run_all` ejecuta ahora un snapshot de los casos propios y el helper `make_published` vive en el arnés (los 22 casos de conocimiento siguen ejecutándose en su propia suite). Test de regresión `tests/test_p12_harness_isolation.sh` (falló antes del cambio, pasa después).
- `docs/PHASE_12_CHANGE_ADVISORY_DOCUMENTATION_KNOWLEDGE_LIFECYCLE.md`, `templates/reports/phase12-document-structure.md`.

### Changed

- `change-advisor`, `technical-documentation-manager`, `knowledge-curator` → v2.0.0 con estructura de carpeta completa (mismo patrón que Fases 8-11);
  los manifests planos `agents/<id>.md` se eliminan; `agents/REGISTRY.md` y las referencias se actualizan. 18/18 agentes; orquestador intacto.
- `workflows/{change,document,recommend}.md` y `.claude/commands/{change,document,recommend}.md`: sección Fase 12 (dos planos de cambio, fábrica de documentos, advisory local).
- `skills/REGISTRY.md`, `agents/REGISTRY.md`, `config/capability-matrix.yaml` + `docs/CAPABILITY_MATRIX.md` (notas de `documentation` y `/change`, sin fila de dominio nueva),
  `docs/CONTRACTS.md`, `EVOLUTION.md`, `SECURITY.md`, `ARCHITECTURE.md`, `knowledge/errors/README.md`.
- `tests/test_document_traceability.sh`, `tests/test_no_promotion_without_human_review.sh`: apuntan a `agents/<id>/AGENT.md`.

### Limitaciones declaradas

- Sin autenticación/firma: una aprobación local es una declaración estructural (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`), no prueba de identidad; la publicación debe ser una acción manual verificable en el repositorio.
- Guía de impacto/rollback genérica por dominio; `FND` derivado por el adaptador (no nativo de `rca_engine`); sin binarios DOCX/XLSX/PDF/PPTX; orquestación por agente vivo `CONTRACT_ONLY` hasta el MCP Gateway.
- No se crea tag, merge, push ni se publica conocimiento; el tag propuesto `v0.12.0-change-documentation-knowledge` queda para decisión humana.

## [Unreleased] — 2026-09-19 — PHASE 11 — RCA SIGNATURE ALLOWLIST & OUTPUT LEAK PREVENTION MICRO-HARDENING

Micro-hardening acotado sobre `PHASE_11_RCA_STRUCTURED_EVIDENCE_SANITIZATION_HARDENING` (misma
rama `phase/11-incident-rca`). Cierra una fuga real y reproducida: `normalize_signature()`
aceptaba verbatim cualquier cadena de forma `UPPER_SNAKE_CASE` (3-64 caracteres) — un marcador
sintético como `SYNTHETIC_SECRET_DO_NOT_USE` coincidía con esa forma genérica y se filtraba
literal a JSON/Markdown. Ver
`docs/PHASE_11_RCA_SIGNATURE_ALLOWLIST_LEAK_PREVENTION_MICRO_HARDENING.md` para el reporte de
cierre completo.

### Added

- `rca_engine/sanitize.classify_signature()` — certificación por dos vías acotadas (código
  numérico tipado bajo prefijo fijo, o membresía exacta en el catálogo de reglas versionado) —
  nunca por forma genérica.
- `rca_engine/tokenization.derive_signature_token()` — token opaco para firmas no reconocidas.
- `rca_engine/rules.collect_certified_signatures()`.
- `common.SignatureStatus` (`CERTIFIED|UNRECOGNIZED_SIGNATURE|INSUFFICIENT_EVIDENCE`).
- 6 fixtures + 9 tests nuevos bajo `tests/test_rca_signature_*.sh`/`test_rca_unknown_signature_*.sh`/
  `test_rca_certified_signature_regression.sh`.
- `docs/PHASE_11_RCA_SIGNATURE_ALLOWLIST_LEAK_PREVENTION_MICRO_HARDENING.md`.

### Fixed

- `rca_engine/sanitize.py`: `normalize_signature()` (aceptación genérica por regex de forma) —
  reemplazado; una firma nunca certifica sólo por coincidir con una expresión regular de forma.
  Reproducido antes del fix (marcador sintético filtrado en JSON/Markdown con exit 0), corregido,
  re-verificado.

### Changed

- `NormalizedEvidence`/`TimelineEvent` (`rca_engine/common.py`): el campo único `signature` se
  reemplaza por `signature_status`/`canonical_signature`/`signature_token` — cambio de schema
  deliberado y documentado; `tests/test_rca_signature_safe_clustering.sh` extendido al nuevo
  schema (no reescrito desde cero).
- `rca_engine/rules.py`: `_symptom_matches()` ahora exige `signature_status == CERTIFIED` antes de
  comparar `canonical_signature` contra `signature_any` de una regla.
- `rca_engine/timeline.py`: agrupación/dedup usan `canonical_signature`/`signature_token` — nunca
  el texto crudo como clave serializable.
- `docs/INCIDENT_READONLY_SECURITY_MODEL.md` — sección de `signature` reescrita.

## [Unreleased] — 2026-09-18 — PHASE 11 — RCA STRUCTURED EVIDENCE SANITIZATION & OUTPUT LEAK PREVENTION HARDENING

Hardening de seguridad acotado sobre `PHASE_11_RCA_EXECUTION_EVIDENCE_VALIDATION_HARDENING`
(misma rama `phase/11-incident-rca`). Cierra una fuga real y reproducida: `target_id`,
`signature`, `source_id` y las claves/valores de `attributes` nunca se sanitizaban (el
sanitizador previo sólo cubría `summary`/`symptom_description`), y los mensajes de error de
intake ecoaban el valor crudo ofensivo. Ver
`docs/PHASE_11_RCA_STRUCTURED_EVIDENCE_SANITIZATION_HARDENING.md` para el reporte de cierre
completo.

### Added

- `rca_engine/tokenization.py` — tokens opacos deterministas para `target_id`/`source_id`,
  namespaced por `incident_id`.
- 13 fixtures nuevos bajo `tests/fixtures/rca_engine/` con el marcador sintético
  `SYNTHETIC_SECRET_DO_NOT_USE_8f2c` en cada campo de riesgo, separado y combinado.
- 12 tests ejecutables nuevos bajo `tests/test_rca_*.sh` (nombrados exactamente por el prompt de
  este hardening), incluyendo un caso de regresión propia detectado y corregido durante el
  desarrollo (heurística de token desnudo aplicada incorrectamente a nombres de clave legítimos).
- `docs/PHASE_11_RCA_STRUCTURED_EVIDENCE_SANITIZATION_HARDENING.md`.
- `rca_engine.cli --token-map` — mapa de tokens en archivo separado, nunca fusionado con
  `--out`/`--markdown`/`--manifest`.

### Fixed

- `rca_engine/sanitize.py`/`intake.py`: `target_id`, `signature`, `source_id`, `attributes`
  (claves y valores, incluidos anidados) nunca se sanitizaban — reescritos con
  `deep_sanitize()` recursivo, `sanitize_attributes()` (allowlist), `normalize_signature()` y
  tokenización.
- Mensajes de `IntakeError` (event_type inválido, evidence_id duplicado) ecoaban el valor crudo
  ofensivo hacia stderr — corregido para nunca ecoar.
- 2 falsos positivos de `tests/test_secret_detection.sh` contra prosa de este mismo hardening
  (menciona un patrón `password` seguido de `=` a modo de placeholder) — reformulados sin relajar el escáner.

### Changed

- `rca_engine/engine.py` — reordena: catálogo de reglas se carga antes que intake (el allowlist
  de atributos depende de él); `run_rca()` retorna ahora `(result, token_map)`.
- `docs/INCIDENT_READONLY_SECURITY_MODEL.md` — sección nueva de sanitización estructurada.

## [Unreleased] — 2026-09-17 — PHASE 11 — RCA EXECUTION & EVIDENCE VALIDATION HARDENING

Hardening acotado sobre el hardening anterior (misma rama `phase/11-incident-rca`), previo a
aprobar `v0.11.0-incident-rca`. Cierra la brecha entre los 34 skills `incident/*` declarativos y
un motor RCA local, ejecutable y verificable — mismo patrón que
`PHASE_10_FORECASTING_EXECUTION_NUMERICAL_VALIDATION_HARDENING` aplicó a `capacity_engine/`. Ver
`docs/PHASE_11_RCA_EXECUTION_EVIDENCE_VALIDATION_HARDENING.md` para el reporte de cierre completo.

### Added

- `rca_engine/` (13 módulos Python 3, sólo stdlib): `common.py`, `sanitize.py`, `intake.py`,
  `timeline.py`, `rules.py`, `hypothesis.py`, `causality.py`, `report.py`, `engine.py`, `cli.py`,
  `rules/default_rules.json` (catálogo versionado de 6 reglas allowlisted).
- `tests/lib/rca_engine_e2e_helpers.sh` — helper de invocación portable (mismo patrón de rutas
  relativas que `tests/lib/capacity_engine_e2e_helpers.sh`).
- 12 fixtures funcionales bajo `tests/fixtures/rca_engine/`.
- 20 tests ejecutables nuevos bajo `tests/test_rca_*.sh` (19 nombrados exactamente por el prompt
  de hardening + 1 control de mutation testing), todos invocando `rca_engine.cli` real.
- `docs/PHASE_11_RCA_EXECUTION_EVIDENCE_VALIDATION_HARDENING.md`.

### Fixed

- `tests/test_capability_matrix_schema.sh`: conteo de dominios hardcodeado en 18, no actualizado
  tras agregar la fila `incident` en la Fase 11 declarativa — corregido a 19 (detectado y
  corregido durante el gate final de la Fase 11 declarativa, re-verificado aquí).

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — fila `incident` extendida: 5
  capacidades pasan de `CONTRACT_DEFINED`/`DOCUMENTED_ONLY` a `LOCAL_RUNTIME_TESTED`/
  `IMPLEMENTED_AND_TESTED` (`incident/root-cause`, `incident/timeline`,
  `incident/hypothesis-generation`, `incident/hypothesis-testing`,
  `incident/contradiction-analysis`).

## [Unreleased] — 2026-09-17 — PHASE 11 — INCIDENT ANALYSIS & ROOT CAUSE AUTOMATION

Nuevo dominio transversal `incident` sobre baseline `v0.10.0-capacity-forecasting`: agente único
`incident-root-cause-analyst` (v2.0.0, deepening del manifest plano real de Foundation, mismo
patrón que Security/OS Platform/Capacity) y 34 skills `incident/*` completamente materializados
(Intake/Triage, Timeline/Evidence, Hypothesis/Causality/Root-Cause, Impact/Recovery/Correlación
general, 9 skills de correlación cross-domain con los especialistas de Fase 2-10, Output/Process).
Ver `docs/PHASE_11_INCIDENT_ANALYSIS_ROOT_CAUSE_AUTOMATION.md` para el reporte de cierre completo.

### Added

- `agents/incident-root-cause-analyst/` (manifest.yaml, routing.yaml, context-policy.yaml,
  collaboration.yaml, output-schema.yaml, AGENT.md, CHANGELOG.md, tests/README.md) — v2.0.0,
  `supersedes: agents/incident-root-cause-analyst.md` (Foundation v1.0.0).
- 34 skills `incident/*` (SKILL.md + manifest.yaml cada uno) — `intake`, `classification`,
  `severity-awareness`, `scope-identification`, `timeline`, `evidence-plan`,
  `evidence-correlation` (v2.0.0), `symptom-clustering`, `hypothesis-generation`,
  `hypothesis-testing`, `contradiction-analysis`, `root-cause` (v2.0.0, absorbe
  `skills/incident/root-cause-analysis.md` de Foundation), `contributing-factors`,
  `impact-analysis`, `blast-radius` (v2.0.0), `recovery-status`, `recurrence-awareness`,
  `known-error-correlation`, `change-correlation`, `capacity-correlation`,
  `performance-correlation`, `rac-correlation`, `dataguard-correlation`,
  `asm-storage-correlation`, `network-correlation`, `os-correlation`, `security-correlation`,
  `rman-correlation`, `multitenant-correlation`, `manual-remediation-plan`,
  `post-incident-review`, `lessons-learned` (v2.0.0), `incident-report`, `rca-report`.
- 12 documentos de modelo: `docs/INCIDENT_INTAKE_MODEL.md`, `docs/INCIDENT_EVIDENCE_MODEL.md`,
  `docs/INCIDENT_TIMELINE_MODEL.md`, `docs/INCIDENT_HYPOTHESIS_MODEL.md`,
  `docs/INCIDENT_CAUSALITY_MODEL.md`, `docs/INCIDENT_ROOT_CAUSE_MODEL.md`,
  `docs/INCIDENT_IMPACT_MODEL.md`, `docs/INCIDENT_PLAYBOOK_MODEL.md`,
  `docs/INCIDENT_MANUAL_REMEDIATION_MODEL.md`, `docs/INCIDENT_POSTMORTEM_MODEL.md`,
  `docs/INCIDENT_READONLY_SECURITY_MODEL.md`,
  `docs/PHASE_11_INCIDENT_ANALYSIS_ROOT_CAUSE_AUTOMATION.md`.
- ~32 fixtures bajo `tests/fixtures/incident/{oracle,rac,dataguard,rman,os,capacity,security}/`.
- 63 tests exactamente nombrados (Intake/Timeline/Hypotheses/Root Cause/Causality/Impact/
  Cross-domain/Playbooks/Safety/Traceability/Documentation) — 57 nuevos, 6 extendidos
  (`tests/test_no_arbitrary_sql.sh`, `tests/test_no_arbitrary_shell.sh`,
  `tests/test_no_parameter_change.sh`, `tests/test_no_network_change.sh`,
  `tests/test_no_failover_execution.sh`, `tests/test_no_switchover_execution.sh`).
- `incident:` block en `docs/TARGET_PROFILE.md` (`schema_version` 2.7.0 → 2.8.0).
- Fila `incident` en `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md`.

### Changed

- `skills/REGISTRY.md` — sección `## incident` de 8 skill_ids (1 activo) a 34 (todos activos);
  total de skills activos 301 → 334.
- `agents/REGISTRY.md` — fila `incident-root-cause-analyst` apunta a
  `agents/incident-root-cause-analyst/AGENT.md`.
- `workflows/incident.md` (v1.0.0 → v2.0.0), `workflows/rca.md` (v1.0.0 → v2.0.0) — secuencia de
  skills actualizada a la nueva estructura de 34 skills.
- `workflows/healthcheck.md` (v2.0.0 → v2.1.0) — agrega `/healthcheck incident`.
- `workflows/diagnose.md` (v1.1.0 → v1.2.0) — agrega routing `/diagnose incident`.
- `ARCHITECTURE.md` — principio # 33 (correlación temporal nunca es causación).
- `SECURITY.md` — caso concreto de evidencia por referencia y remediación manual en incidentes.
- `README.md` — sección Estado actualizada a Fase 11.

### Non-negotiables verificados

READ-ONLY ALWAYS, HUMAN-EXECUTED REMEDIATION ONLY incluso en escenarios de emergencia, CORRELATION
IS NOT CAUSATION, CAUSE/CONTRIBUTING-FACTOR/SYMPTOM distintos, UNCERTAINTY explícita (UNDETERMINED
como estado legítimo), TIMELINE trazable (clock skew nunca corregido silenciosamente), RCA
reproducible (hipótesis rechazadas siempre listadas), NO RMAN EXECUTION ni siquiera durante
investigación de incidente.

## [Unreleased] — 2026-09-17 — PHASE 10 — CLI END-TO-END & CROSS-PLATFORM PATH HARDENING

Hardening acotado sobre el hardening anterior (misma rama `phase/10-capacity-forecasting`), previo
a aprobar `v0.10.0-capacity-forecasting`. Corrige un defecto real de rutas en
`tests/test_capacity_engine_end_to_end.sh` detectado por revisión externa. Ver
`docs/PHASE_10_FORECASTING_EXECUTION_NUMERICAL_VALIDATION_HARDENING.md#addendum` para el reporte
de cierre completo.

### Fixed

- **`tests/test_capacity_engine_end_to_end.sh` construía rutas inválidas en POSIX sin `cygpath`**:
  concatenaba `"$WTMPDIR\\archivo.json"` incondicionalmente; en POSIX la barra invertida no es un
  separador, así que Python recibía un nombre de archivo literal con un `\` incrustado y fallaba
  con `FileNotFoundError`. Reproducido verbatim, corregido reescribiendo el test para pasar rutas
  **relativas** al CLI tras un `cd` al directorio de trabajo (bash builtin, resuelto correctamente
  por el SO sin importar el intérprete invocado después) — root cause eliminado por construcción,
  ya no depende de la disponibilidad de `cygpath`.

### Added

- `tests/lib/capacity_engine_e2e_helpers.sh` — helpers compartidos: `capacity_engine_run`,
  `capacity_engine_write_linear_fixture` (estrategia de rutas relativas), y
  `capacity_engine_to_interp_path` (fallback para ruta absoluta genuina, pregunta a `python3` su
  `sys.platform` real, nunca infiere desde `uname`/`$OSTYPE`, antes de decidir si usar
  `cygpath -w`).
- 5 tests nuevos: `tests/test_capacity_engine_end_to_end_linux_paths.sh` (reproduce el defecto de
  raíz + confirma el fix), `tests/test_capacity_engine_end_to_end_paths_with_spaces.sh`,
  `tests/test_capacity_engine_end_to_end_missing_fixture_fail_fast.sh`,
  `tests/test_capacity_engine_end_to_end_cli_nonzero_exit.sh`,
  `tests/test_capacity_engine_end_to_end_output_consistency.sh`.

### Changed

- `docs/PHASE_10_FORECASTING_EXECUTION_NUMERICAL_VALIDATION_HARDENING.md` — nuevo addendum
  documentando el defecto, el fix, los tests nuevos y las plataformas realmente ejecutadas en esta
  sesión (Windows 11 + Git Bash/Cygwin + Python 3.13.14 nativo `win32` — sin una corrida Linux/WSL
  independiente).

## [Unreleased] — 2026-09-16 — PHASE 10 — FORECASTING EXECUTION & NUMERICAL VALIDATION HARDENING

Hardening sobre la Fase 10 base (misma rama `phase/10-capacity-forecasting`), previo a aprobar
`v0.10.0-capacity-forecasting`. Cierra la brecha entre los contratos declarativos de
`skills/capacity/*` y un motor local ejecutable. Ver
`docs/PHASE_10_FORECASTING_EXECUTION_NUMERICAL_VALIDATION_HARDENING.md` para el reporte de cierre
completo.

### Added

- `capacity_engine/` — motor de forecasting local, determinista, Python 3 stdlib puro (sin
  numpy/scipy/pandas): `common.py` (ForecastResult y demás dataclasses/enums),
  `normalization.py` (validación de esquema/unidades/tiempo), `quality.py` (coverage/freshness/
  missingness/gaps/outliers), `segmentation.py` (detección de capacity_resize), `aggregation.py`
  (agregación diaria determinista), `stats.py` (OLS puro, intervalos de predicción, aritmética de
  meses calendario, outliers MAD), `trend.py` (clasificación de tendencia), `threshold.py`
  (cruce de umbral), `reconciliation.py` (SOURCE_CONFLICT sin promedio ciego), `engine.py`
  (`run_capacity_forecast`, orquestador), `report.py` (tabla de capacidad Markdown), `cli.py`
  (adaptador local invocable, `python3 -m capacity_engine.cli`).
- 18 tests numéricos ejecutables que corren el motor real y comparan salidas contra valores
  calculados independientemente: `tests/test_capacity_engine_{flat,decreasing,
  threshold_crossing,calendar,insufficient_history,missing_irregular_duplicates,outliers,
  resize_segmentation,source_conflict,units,interval_semantics,storage_layers,cpu_semantics,
  security,end_to_end,no_false_pass_mutation}.sh` — más `tests/test_forecast_linear_growth.sh` y
  `tests/test_forecast_reproducible_same_input.sh` endurecidos (ejecución real añadida, checks
  documentales originales conservados y etiquetados).
- `docs/PHASE_10_FORECASTING_EXECUTION_NUMERICAL_VALIDATION_HARDENING.md`.

### Changed

- `docs/CAPACITY_FORECASTING_MODEL.md`, `docs/CAPACITY_DATA_QUALITY_MODEL.md`,
  `docs/CAPACITY_THRESHOLD_MODEL.md`, `docs/CAPACITY_REPORTING_MODEL.md`,
  `docs/CAPABILITY_MATRIX.md`, `config/capability-matrix.yaml` — documentan el motor ejecutable y
  la distinción `CONTRACT_DEFINED`/`LOCAL_RUNTIME_TESTED`/`PRODUCTION_RUNTIME_CERTIFIED`;
  `/healthcheck capacity`/`/assessment capacity` (agente vivo, MCP Gateway) permanecen
  `CONTRACT_ONLY`/`NOT_RUNTIME_CERTIFIED`, nunca declarados como ejecutados.

## [Unreleased] — 2026-09-14 — PHASE 10 — CAPACITY MANAGEMENT & FORECASTING

Nueva fase sobre baseline `v0.9.0-os-platform`, rama `phase/10-capacity-forecasting`. Ver
`docs/PHASE_10_CAPACITY_MANAGEMENT_FORECASTING.md` para el reporte de cierre completo.

### Added

- `agents/capacity-analyst/` v2.0.0 — deepening del manifest plano real de Foundation v1.0.0
  (`supersedes`) a contrato estructurado completo (`AGENT.md`, `manifest.yaml`, `routing.yaml`,
  `context-policy.yaml`, `collaboration.yaml`, `output-schema.yaml`, `tests/README.md`,
  `CHANGELOG.md`) — único agente transversal del dominio `capacity`, nunca fragmentado por
  recurso/tecnología.
- 28 skills `capacity/<name>/{SKILL.md,manifest.yaml}` — `data-source-inventory`, `data-quality`,
  `normalization`, `cpu`, `memory`, `storage`, `oracle`, `asm`, `tablespace`, `os`, `windows`,
  `linux`, `sqlserver`, `vmware`, `horizontal`, `vertical`, `trend-analysis`, `forecasting`,
  `threshold-crossing`, `anomaly-awareness`, `seasonality-awareness`, `growth-rate`, `confidence`,
  `risk-classification`, `capacity-healthcheck`, `capacity-assessment`, `manual-capacity-plan`,
  `executive-summary` — reemplaza el modelo de 16 skill_ids `registered`-only de Foundation.
  `skills/capacity/forecast.md` (único activo previo, regresión lineal + umbrales de riesgo por
  headroom) se funde íntegramente como base MVP de `capacity/forecasting` v2.0.0.
- Common Metric Model (`capacity_metric`) transversal a Oracle/Linux/Windows/SQL Server/VMware;
  Source Adapter Contract (`read_only: true` fijo) para Site24x7/Prophecy/Reporting
  Services/evidencia Oracle/OS/telemetría VMware/SQL Server.
- Forecasting reproducible y confidence-aware: horizontes 1/3/6 meses desde el último dato válido,
  intervalos `lower/expected/upper`, `confidence: HIGH|MEDIUM|LOW|INSUFFICIENT` siempre con razón
  explícita, `forecast_contract_version`/`algorithm_version`/`input_evidence_ids`/`time_window`/
  `excluded_samples` para reproducibilidad completa.
- Threshold crossing (`DATE_ESTIMATED|NOT_EXPECTED_WITHIN_HORIZON|ALREADY_EXCEEDED|
  INSUFFICIENT_EVIDENCE|NON_MONOTONIC`), Capacity Risk Model (`HEALTHY|WATCH|WARNING|HIGH|
  CRITICAL|UNKNOWN`, siempre con `confidence` explícito), Horizontal/Vertical Decision Model
  (nunca decidido sólo por porcentaje de utilización).
- `docs/TARGET_PROFILE.md` `schema_version` 2.6.0→2.7.0 — bloque `capacity:` (thresholds,
  forecasting policy, source_priority).
- `workflows/healthcheck.md` (`/healthcheck capacity`), `workflows/assessment.md` (`/assessment
  capacity --period quarterly|semiannual`), `workflows/diagnose.md` (routing de 10 síntomas de
  capacidad).
- 13 documentos nuevos `docs/CAPACITY_*.md` + `docs/PHASE_10_CAPACITY_MANAGEMENT_FORECASTING.md`.
- 16 fixtures sintéticas (`tests/fixtures/capacity-*.yaml`, sin datos productivos) y 70 tests
  nuevos (normalization×5, data quality×6, CPU×5, memory×4, storage×5, Oracle/ASM/tablespace×5,
  forecasting×9, threshold×5, source reconciliation×4, horizontal/vertical×4, safety×8,
  cross-domain×5, reproducibility×5) — `tests/test_no_arbitrary_sql.sh`/
  `tests/test_no_arbitrary_shell.sh` (pre-existentes de Fase 4/9) extendidos con verificación de
  `capacity-analyst/manifest.yaml`, preservando su lógica original.
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — dominio `capacity` PARTIAL→
  SUPPORTED (10g-23ai).

## [Unreleased] — 2026-09-14 — PHASE 9 — PAM LIMITS POLICY SOURCE & PID CONTROLLER IDENTITY MICRO-HARDENING

Micro-hardening sobre la Fase 9 base + los dos hardenings previos (misma rama
`phase/9-os-platform`), previo a aprobar `v0.9.0-os-platform`. Ver
`docs/PHASE_9_PAM_POLICY_SOURCE_PID_CONTROLLER_IDENTITY_HARDENING.md` para el reporte de cierre
completo.

### Fixed

- **`pam_limits.so` custom `conf=` source no modelado**: `pam_limits.applicability ==
  APPLICABLE` se trataba como prueba de que `/etc/security/limits.conf`/`limits.d/*` eran la
  fuente de policy efectiva, sin parsear los argumentos reales de la invocación de
  `pam_limits.so`. Corregido: nuevo collector `get_pam_limits_policy_source(service)` parsea
  `conf=`/`debug=`/`set_all=`/`utmp_early=` y determina `mode: DEFAULT|CUSTOM_CONF|
  INSUFFICIENT_EVIDENCE|NOT_APPLICABLE` — con `conf=` presente, `limits.conf`/`limits.d` nunca se
  agregan como fuente concurrente; múltiples invocaciones preservadas por separado.
- **`TasksMax`/`pids.max` del mismo cgroup contados dos veces**: el Binding Constraint Model
  siempre listaba `SYSTEMD_TASKS_MAX` y `CGROUP_PIDS_MAX` como constraints independientes, incluso
  cuando resuelven al mismo control group. Corregido: nuevo collector `get_unit_cgroup_path(unit)`
  y PID Controller Canonical Model en `os/process-limits` — deduplica en un único constraint
  `PID_CONTROLLER` cuando `unit_cgroup_path_token == cgroup_path_token`; nodos `PARENT`/`CHILD`/
  `DELEGATED` con path distinto permanecen separados, nunca deduplicados por similitud numérica.
- Defecto de edición pre-existente en `skills/os/cgroups/SKILL.md` (secciones "Documentation
  requirements"/"Change history" duplicadas al final, con la segunda copia truncada) — corregido.

### Added

- Collectors `get_pam_limits_policy_source(service)`, `get_unit_cgroup_path(unit)` —
  `docs/OS_READONLY_COLLECTOR_MODEL.md`.
- PID Controller Canonical Model (`process_constraint_pid_controller`,
  `CONFIGURATION_EFFECTIVE_MISMATCH` a nivel de nodo) en `os/process-limits` v4.0.0.
- Cgroup hierarchy model (`cgroup_constraint`, `relation: UNIT|PARENT|CHILD|DELEGATED|OTHER`) en
  `os/cgroups` v3.0.0.
- 7 fixtures y 21 tests nuevos — ver el reporte de cierre.
- `docs/PHASE_9_PAM_POLICY_SOURCE_PID_CONTROLLER_IDENTITY_HARDENING.md`.

### Changed

- `os/systemd-limits` v3.0.0→v4.0.0, `os/process-limits` v3.0.0→v4.0.0, `os/ulimits`
  v3.0.0→v4.0.0, `os/cgroups` v2.0.0→v3.0.0.
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — dominio `os`: notas extendidas con
  PAM policy source/module arguments/PID controller identity/cgroup hierarchy.

## [Unreleased] — 2026-09-14 — PHASE 9 — PAM LIMITS APPLICABILITY & PROCESS CONSTRAINT SCOPE MICRO-HARDENING

Micro-hardening sobre la Fase 9 base + el hardening EFFECTIVE PROCESS LIMITS & SYSTEMD/PAM
SOURCE-OF-TRUTH (misma rama `phase/9-os-platform`), previo a aprobar `v0.9.0-os-platform`. Ver
`docs/PHASE_9_PAM_LIMITS_PROCESS_CONSTRAINT_SCOPE_HARDENING.md` para el reporte de cierre completo.

### Fixed

- **`os/systemd-limits` — `PAMName=` tratado como prueba suficiente de PAM applicability**: el
  hardening anterior corrigió el merge systemd/PAM pero introdujo este defecto propio —
  `pam_applicable: true` se derivaba de `PAMName=` confirmado sin verificar que `pam_limits.so`
  estuviera realmente cargado en la pila PAM efectiva del servicio. Corregido: nuevo modelo
  `pam_limits: {pam_session_present, pam_service, pam_limits_module_present, applicability}` con
  estados `APPLICABLE|NOT_APPLICABLE|INSUFFICIENT_EVIDENCE|NOT_ASSESSED`, determinado vía el nuevo
  collector `get_pam_limits_applicability(service)` (sigue `include`/`substack` con protección
  contra loops).
- **`os/cgroups` — regla de mínimo universal `min(nproc, TasksMax, pids.max)`**: v1.0.0 declaraba
  "el valor efectivo es el más restrictivo entre cgroup, nproc y TasksMax systemd", ignorando scope
  y membership de cada constraint. Corregido: `RLIMIT_NPROC`/`TasksMax`/`pids.max`/`pid_max` se
  modelan como constraints paralelos (scopes `USER`/`UNIT`/`CGROUP`/`HOST`) en el nuevo Binding
  Constraint Model de `os/process-limits` (`process_capacity`), que calcula la restricción
  vinculante real desde `applicability`+`scope`+`current_usage`+`headroom`+membership — nunca por
  comparación directa de valores configurados.

### Added

- Collector `get_pam_limits_applicability(service)` — `docs/OS_READONLY_COLLECTOR_MODEL.md`.
- Binding Constraint Model (`process_capacity: {constraints, binding_constraint}`) en
  `os/process-limits` v3.0.0; bloque `process_capacity`/`pam_limits` en
  `agents/os-platform-analyst/output-schema.yaml`.
- Manejo explícito de valores `UNLIMITED`/`FINITE`/`UNKNOWN` para constraints sin valor numérico.
- 7 fixtures y 19 tests nuevos — ver el reporte de cierre.
- `docs/PHASE_9_PAM_LIMITS_PROCESS_CONSTRAINT_SCOPE_HARDENING.md`.

### Changed

- `os/systemd-limits` v2.0.0→v3.0.0, `os/process-limits` v2.0.0→v3.0.0, `os/ulimits`
  v2.0.0→v3.0.0, `os/cgroups` v1.0.0→v2.0.0.
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — dominio `os`: notas extendidas con
  PAM session/pam_limits applicability/include-chain/binding-constraint.
- `tests/test_systemd_limits.sh`, `tests/test_systemd_service_does_not_assume_pam_limits.sh`,
  `tests/test_cgroup_pids_limit_awareness.sh` — aserciones actualizadas al nuevo modelo
  (`pam_limits:`/`pids_constraint:` reemplazan a `pam_applicable`/`pids_max`).

## [Unreleased] — 2026-09-14 — PHASE 9 — EFFECTIVE PROCESS LIMITS & SYSTEMD/PAM SOURCE-OF-TRUTH HARDENING

Hardening sobre la Fase 9 base (misma rama `phase/9-os-platform`), previo a aprobar
`v0.9.0-os-platform`. Ver `docs/PHASE_9_EFFECTIVE_PROCESS_LIMITS_SYSTEMD_PAM_HARDENING.md` para el
reporte de cierre completo.

### Fixed

- **`os/systemd-limits` — regla universal incorrecta de "mínimo entre systemd y limits.conf"**:
  un proceso lanzado directamente por systemd normalmente no pasa por una sesión PAM, así que
  `/etc/security/limits.conf` no aplica automáticamente — la regla combinaba ambas fuentes sin esa
  distinción. Corregido: PAM sólo se correlaciona con evidencia explícita de `PAMName=` en la
  unit; el valor efectivo real se prioriza desde el PID objetivo (`get_process_effective_limits`),
  nunca inferido calculando el mínimo entre fuentes configuradas. `docs/OS_KERNEL_LIMITS_MODEL.md`
  corregido en el mismo sentido.
- **`os/process-limits`/`os/open-files`/`os/ulimits` — diagnostic-user ulimit tratado
  implícitamente como evidencia Oracle**: el `ulimit -a`/`prlimit` del propio proceso de
  diagnóstico nunca representó explícitamente sólo su propio contexto — ahora `diagnostic_session_limits`
  queda separado y nunca alimenta `effective_limits`.

### Added

- Modelo `launch_context` (`SYSTEMD|PAM_LOGIN|PAM_SU|MANUAL_SHELL|ORACLE_CLUSTERWARE|OTHER|UNKNOWN`)
  en `os/process-limits` v2.0.0, determinado antes de interpretar cualquier fuente configurada.
- Collectors `get_process_effective_limits` (PID-scoped, `/proc/<pid>/limits`),
  `get_service_limit_configuration` (unit systemd allowlisted), `get_pam_limit_configuration`
  (claves acotadas) — `docs/OS_READONLY_COLLECTOR_MODEL.md`.
- Bloque `process_limits_assessment` en `agents/os-platform-analyst/output-schema.yaml`
  (`launch_context`, `effective_limits`, `configured_sources`, `conflicts`).
- Manual Collection Contract (`docs/OS_HARDENING_MANUAL_ACTION_MODEL.md`) — fallback
  `INSUFFICIENT_PRIVILEGES` sin escalamiento de privilegios, distinto de `manual_action`.
- 5 fixtures nuevas (systemd effective, PAM session, diagnostic-user mismatch, insufficient
  privileges, configuration/effective mismatch) y 18 tests nuevos — ver el reporte de cierre.
- `docs/PHASE_9_EFFECTIVE_PROCESS_LIMITS_SYSTEMD_PAM_HARDENING.md`.

### Changed

- `os/systemd-limits` v1.0.0→v2.0.0, `os/process-limits` v1.0.0→v2.0.0, `os/open-files`
  v1.0.0→v2.0.0, `os/ulimits` v1.0.0→v2.0.0.
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — dominio `os`: notas extendidas con
  el detalle de effective process limits/systemd/PAM/cgroup/Solaris/Windows/privilege escalation.
- `tests/test_systemd_limits.sh` — eliminada la aserción que institucionalizaba la regla
  incorrecta de mínimo universal.

## [Unreleased] — 2026-09-13 — PHASE 9 — OS PLATFORM DIAGNOSTICS & HARDENING

Sobre baseline `v0.8.0-security-compliance`, rama `phase/9-os-platform`. Ver `docs/PHASE_9_OS_PLATFORM_DIAGNOSTICS_HARDENING.md` para el reporte de cierre completo.

### Added

- `agents/os-platform-analyst/` — deepening de manifest plano de Foundation a contrato estructurado completo v2.0.0 (`AGENT.md`, `manifest.yaml`, `routing.yaml`, `context-policy.yaml`, `collaboration.yaml`, `output-schema.yaml`), mismo patrón que Security (Fase 8): `supersedes:` explícito, nunca reescrito desde cero. `agents/os-platform-analyst.md` (flat file de Foundation) eliminado, contenido preservado y ampliado.
- 45 skills `os/*` completamente materializados, reemplazando el modelo `os/<plataforma>/<skill>` de Foundation (18 skills × 5 plataformas, sólo `os/linux/memory` materializado) por un modelo domain-per-skill-id `os/<capability>` con platform-awareness vía campo `platforms:` en cada manifest — igual que `network/*`/`security/*`. `os/linux/memory.md` fusionado como base de `os/memory` v2.0.0.
- ~25 collectors OS semánticos (`docs/OS_READONLY_COLLECTOR_MODEL.md`), catalogados por Linux/Windows/Solaris — reutiliza (nunca duplica) los collectors ya certificados desde Fase 4 (`get_interfaces`, `get_routes`, `get_socket_summary`, `get_name_resolution`, `get_host_identity`).
- 7 docs de modelo: `docs/OS_PLATFORM_DIAGNOSTIC_MODEL.md`, `docs/ORACLE_HUGEPAGES_ASSESSMENT_MODEL.md`, `docs/OS_KERNEL_LIMITS_MODEL.md`, `docs/OS_NETWORK_DIAGNOSTIC_MODEL.md`, `docs/OS_STORAGE_FILESYSTEM_MODEL.md`, `docs/OS_HARDENING_MANUAL_ACTION_MODEL.md`, `docs/OS_READONLY_PRIVILEGES.md`.
- 26 fixtures (`tests/fixtures/*.yaml`) cubriendo Linux (Oracle Linux/RHEL/SUSE/LinuxONE), Solaris, Windows Server, y escenarios cross-domain (RAC interconnect, RMAN media manager, Data Guard network, security wallet).
- 67 tests nuevos cubriendo collector safety/agent contract, discovery/CPU/memoria, HugePages/THP, límites/IPC/AIO, puertos/red, filesystem/storage, time/SSH/grupos/procesos, integración cross-domain, sanitización, y contratos de collector por plataforma.
- Bloque `os_platform` en `docs/TARGET_PROFILE.md` (`schema_version` 2.5.0 → 2.6.0): `family`/`distribution`/`version`/`kernel`/`architecture`/`virtualization`/`oracle_home_owner`/`grid_home_owner`/`oracle_groups`/`expected_hugepages_policy`/`expected_thp_policy`/`expected_time_sync`/`expected_network_model` — sin secretos, campos `expected_*` nunca inventados sin declaración explícita del DBA.
- `/healthcheck os`, `/assessment os-platform` y routing de síntomas OS en `/diagnose` (`workflows/healthcheck.md`, `workflows/assessment.md`, `workflows/diagnose.md`).

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — dominio `os` pasa de `PARTIAL` a `SUPPORTED` (10g–23ai, `future_status: COMPATIBILITY_VALIDATION_REQUIRED`, mismo criterio que Data Guard/Multitenant/RMAN/Security). Linux `SUPPORTED`, Windows Server `SUPPORTED` (con sub-capacidades `PARTIALLY_SUPPORTED`/`NOT_APPLICABLE`), Solaris `PARTIALLY_SUPPORTED`, AIX/HP-UX fuera de alcance.
- `agents/REGISTRY.md`, `skills/REGISTRY.md` (`os` de 18×5 a 45 skills `active`) actualizados.

### Fixed

- Referencia obsoleta "entregables binarios (DOCX/XLSX/PDF/PPTX) son Fase 9" en `config/capability-matrix.yaml` y `templates/README.md` — factualmente incorrecta desde que la Fase 9 real pasó a ser OS Platform Diagnostics & Hardening; corregida a "fase de implementación aún no asignada".

## [Unreleased] — 2026-09-13 — PHASE 8 — FINAL DBA_USERS 12.1.0.2 SOURCE-OF-TRUTH CORRECTION

Corrección final sobre la Fase 8 base (misma rama `phase/8-security-compliance`), previo a aprobar `v0.8.0-security-compliance`. Ver `docs/PHASE_8_FINAL_DBA_USERS_12102_SOURCE_OF_TRUTH_CORRECTION.md` para el reporte de cierre completo.

### Fixed

- **`DBA_USERS.COMMON`/`DBA_USERS.ORACLE_MAINTAINED` — boundary de patch-level incorrecto**: corregidos de `min_version: "12.1"` (leído como 12.1.0.1, entrada de CHANGELOG del hardening anterior) a `"12.1.0.2"`. Verificado en el HTML crudo (curl, sin resumen de modelo intermedio) de la página oficial `docs.oracle.com/database/121/REFRN/.../DBA_USERS`: footnote oficial explícito "This column is available starting with Oracle Database 12c Release 1 (12.1.0.2)." adjunto a `COMMON`, `ORACLE_MAINTAINED`, `LAST_LOGIN` y `PROXY_ONLY_CONNECT` las cuatro. La conclusión "12.1.0.1" del hardening anterior se basó en evidencia indirecta (Security Guide sobre la arquitectura Multitenant, blog datado) que confundía la feature arquitectónica (GA 12.1.0.1) con la columna de diccionario específica que la expone vía SQL (12.1.0.2) — dos intentos previos de fetch de la misma página oficial no detectaron el footnote porque se pierde en la conversión HTML→texto de un resumen de modelo intermedio.
- **`Q-SEC-DEFAULT-ACCOUNTS-001`**: `V1` (`legacy_pre12102`) extendida de `max: "11.2"` a `max: "12.1.0.1"` (cerraba un gap real: 12.1-12.1.0.1 no tenía variante que lo cubriera). `V2` (`modern_12102plus`) movida de `min: "12.1"` a `min: "12.1.0.2"`.
- **`Q-SEC-ACCOUNT-INVENTORY-001`**: `V2` (`multitenant_pre12102`, 12.1-12.1.0.1) ya no selecciona `common`/`oracle_maintained` — sólo `authentication_type` (certificada independientemente, 11.2+). `V3` (12.1.0.2+) permanece con las tres columnas.

### Removed

- `tests/test_dba_users_common_12101_valid.sh`, `tests/test_dba_users_oracle_maintained_12101_valid.sh` — aserciones factualmente incorrectas, eliminadas (no renombradas con contenido preservado).

### Added

- `tests/test_dba_users_common_12101_invalid.sh`, `tests/test_dba_users_oracle_maintained_12101_invalid.sh` — reemplazan a los tests eliminados con la aserción correcta (`NOT_CERTIFIED` en 12.1.0.1).
- `docs/PHASE_8_FINAL_DBA_USERS_12102_SOURCE_OF_TRUTH_CORRECTION.md`.

## [Unreleased] — 2026-09-12 — PHASE 8 — SECURITY QUERY COMPATIBILITY, ORACLE NET EVIDENCE & STATIC VALIDATOR HARDENING

Hardening sobre la Fase 8 base (misma rama `phase/8-security-compliance`), previo a aprobar `v0.8.0-security-compliance`. Ver `docs/PHASE_8_SECURITY_QUERY_ORACLE_NET_STATIC_VALIDATOR_HARDENING.md` para el reporte de cierre completo.

### Fixed

- **Static Validator — gap sistémico para objetos sin `$`**: `tests/test_sql_static_validator.sh#extract_aliases()` sólo reconocía objetos `V$*`/`GV$*` — cualquier objeto `DBA_*`/`CDB_*`/`ALL_*`/`USER_*`/`ROLE_*`/`AUDIT_*`/`UNIFIED_*`/`REDACTION_*` nunca entraba en `alias_map`, así que su existencia de columna y version-gating nunca se validaban, en ninguna fase del catálogo (Oracle Core, Data Guard, Multitenant, RMAN, Security). Corregido dictionary-driven: un token es candidato a vista si contiene `$` o coincide exactamente con un objeto registrado en `compatibility/oracle-dictionary/views.yaml`.
- **`DBA_USERS.LAST_LOGIN` — boundary de patch-level incorrecto**: corregido de `min_version: "12.1"` a `"12.1.0.2"` (verificado WebSearch/WebFetch, múltiples fuentes independientes citando "12.1.0.2" explícitamente) — la columna NO existe en 12.1.0.1. `COMMON`/`ORACLE_MAINTAINED` verificados correctos en `12.1` (`12.1.0.1`, GA de Multitenant) — una síntesis de WebFetch inicial que afirmaba `12.1.0.2` para las 3 columnas fue descartada por contradecir evidencia fechada independiente.
- **`Q-SEC-DEFAULT-ACCOUNTS-001`**: declaraba `min: "11.0"` y seleccionaba incondicionalmente `DBA_USERS.ORACLE_MAINTAINED` (real min 12.1) — sólo certificó por el gap del Static Validator. Dividida en variantes `legacy_11g` (11.0-11.2, sin `oracle_maintained`) y `modern_12plus` (12.1-23.0, con `oracle_maintained`).
- **`Q-SEC-ACCOUNT-INVENTORY-001`**: dividida de 2 a 3 variantes — la `V2` original (min "12.1", con `last_login`) habría certificado incorrectamente `LAST_LOGIN` para 12.1.0.1, donde no existe.
- **`Q-SEC-NETWORK-ENCRYPTION-PARAMS-001` — fuente de evidencia estructuralmente incorrecta**: consultaba `SQLNET.*` desde `V$PARAMETER` — `SQLNET.*` es configuración de Oracle Net (`sqlnet.ora`), nunca un parámetro de inicialización de instancia. Retirada (`NOT_CERTIFIED: INCORRECT_EVIDENCE_SOURCE`, nuevo estado documentado en `docs/QUERY_VARIANTS.md`), reemplazada por el collector semántico `get_oracle_net_security_configuration`.

### Added

- `skills/network/oracle-net-security/` — nueva skill de `oracle-network-analyst` implementando el collector semántico `get_oracle_net_security_configuration` (allowlist de `SQLNET.ENCRYPTION_*`/`SQLNET.CRYPTO_CHECKSUM_*` + metadata TCPS, nunca lector de archivo genérico ni shell arbitrario). `skills/REGISTRY.md` pasa de 235 a 236 skills `active`.
- 15 tests nuevos: `test_security_default_accounts.sh` (faltante desde la creación de la query — detectado por el nuevo `test_all_security_query_test_references_exist.sh`), 4 tests de boundary patch-level `DBA_USERS` (`test_dba_users_last_login_12101_invalid/12102_valid`, `test_dba_users_oracle_maintained_12101_valid`, `test_dba_users_common_12101_valid` — 2 de los 4 nombres se desviaron deliberadamente de los sugeridos originalmente por contradecir la verificación real), 4 tests de cobertura del Static Validator para objetos `DBA_*`, 5 tests de evidencia de Oracle Net, `test_all_security_query_test_references_exist.sh`.

### Changed

- `config/query-compatibility-matrix.yaml`, `queries/REGISTRY.md` — `Q-SEC-NETWORK-ENCRYPTION-PARAMS-001` removida/marcada retirada; catálogo Security pasa de 30 a 29 queries SQL certificadas activas.
- `skills/security/network-encryption/`, `skills/security/tls-awareness/SKILL.md` — consumen ahora `network/oracle-net-security` en vez de la query retirada; fallback `PARTIALLY_SUPPORTED`/`evidence_source: MANUAL_SANITIZED_ORACLE_NET_CONFIGURATION` documentado explícitamente.
- `agents/oracle-network-analyst/` — nueva skill en `allowed_skills`; `forbidden_capabilities` extendido con lector de archivo genérico/shell arbitrario/handshake TLS activo no certificado.
- `collectors/README.md`, `docs/QUERY_VARIANTS.md` (nuevo estado `INCORRECT_EVIDENCE_SOURCE` y nueva sección "Privilege-scope variants" — ver nota abajo), `docs/CAPABILITY_MATRIX.md`, `docs/PHASE_8_ORACLE_SECURITY_COMPLIANCE.md`.

### Known limitations

- `network/oracle-net-security` permanece `CONTRACT_DEFINED / NOT_RUNTIME_CERTIFIED` — el Gateway MCP real es Fase 13 (roadmap vigente; corregido desde la referencia obsoleta "Fase 7" en el micro-hardening posterior).
- La certificación patch-level de `DBA_USERS` se limita a las columnas efectivamente usadas por el catálogo Security (`ORACLE_MAINTAINED`, `COMMON`, `LAST_LOGIN`) — no exhaustiva de toda la vista.

## [Unreleased] — 2026-09-11 — Fase 8: Oracle Security & Compliance

Octava capa funcional del e-stack, sobre baseline `v0.7.0-backup-recovery-rman`. Ver `docs/PHASE_8_ORACLE_SECURITY_COMPLIANCE.md` para el reporte de cierre completo.

### Added

- `agents/oracle-security-analyst/` (`v2.0.0`) — deepening de manifest plano de Foundation (`agents/oracle-security-analyst.md`, real y materializado, a diferencia del caso RMAN) a contrato estructurado completo (`AGENT.md`/`manifest.yaml`/`routing.yaml`/`context-policy.yaml`/`collaboration.yaml`/`output-schema.yaml`/`tests/`/`CHANGELOG.md`) — responsabilidades/boundaries del v1.0.0 preservadas y ampliadas, nunca contradichas.
- 39 skills `security/*` completamente materializadas — `skills/REGISTRY.md` pasa de 196 a 235 skills `active` (dominio genuinamente nuevo, sin placeholder previo que reconciliar).
- `queries/security/` — 30 queries certificadas (`Q-SEC-ACCOUNT-INVENTORY-001`, `Q-SEC-DEFAULT-ACCOUNTS-001`, `Q-SEC-COMMON-LOCAL-USERS-001`, `Q-SEC-ROLES-001`, `Q-SEC-ROLE-GRANTS-001`, `Q-SEC-NESTED-ROLE-GRANTS-001`, `Q-SEC-SYSTEM-PRIVILEGES-001`, `Q-SEC-ROLE-SYSTEM-PRIVILEGES-001`, `Q-SEC-OBJECT-PRIVILEGES-001`, `Q-SEC-ROLE-OBJECT-PRIVILEGES-001`, `Q-SEC-PUBLIC-SYSTEM-GRANTS-001`, `Q-SEC-PUBLIC-OBJECT-GRANTS-001`, `Q-SEC-ADMIN-PRIVILEGES-001`, `Q-SEC-PROXY-AUTHENTICATION-001`, `Q-SEC-PASSWORD-PROFILES-001`, `Q-SEC-PASSWORD-VERIFY-SOURCE-001`, `Q-SEC-PASSWORD-VERSIONS-001`, `Q-SEC-UNIFIED-AUDIT-POLICIES-001`, `Q-SEC-UNIFIED-AUDIT-TRAIL-001`, `Q-SEC-TRADITIONAL-AUDIT-001`, `Q-SEC-TDE-WALLET-001`, `Q-SEC-ENCRYPTED-TABLESPACES-001`, `Q-SEC-ENCRYPTED-COLUMNS-001`, `Q-SEC-NETWORK-ENCRYPTION-PARAMS-001`, `Q-SEC-SECURITY-PARAMETERS-001`, `Q-SEC-DB-LINKS-001`, `Q-SEC-DIRECTORIES-001`, `Q-SEC-DATABASE-VAULT-STATUS-001`, `Q-SEC-OLS-STATUS-001`, `Q-SEC-DATA-REDACTION-POLICIES-001`).
- `compatibility/oracle-dictionary/views.yaml` — 24 vistas nuevas de seguridad (`DBA_USERS`, `DBA_ROLES`, `DBA_ROLE_PRIVS`, `DBA_SYS_PRIVS`, `DBA_TAB_PRIVS`, `ROLE_*_PRIVS`, `DBA_PROFILES`, `DBA_USERS_WITH_DEFPWD`, `DBA_AUDIT_TRAIL`/`SESSION`, `UNIFIED_AUDIT_TRAIL`, `AUDIT_UNIFIED_ENABLED_POLICIES`, `AUDIT_UNIFIED_POLICIES`, `V$OPTION`, `V$ENCRYPTION_WALLET`, `V$ENCRYPTED_TABLESPACES`, `DBA_ENCRYPTED_COLUMNS`, `DBA_DB_LINKS`, `DBA_DIRECTORIES`, `DBA_NETWORK_ACLS`, `DBA_HOST_ACES`, `DBA_SOURCE`/`ALL_SOURCE`, `DBA_DV_STATUS`, `V$PWFILE_USERS`, `REDACTION_POLICIES`/`COLUMNS`, `PROXY_USERS`, `V$TABLESPACE`), cada boundary de versión verificado vía WebFetch/WebSearch antes de certificar (ver `docs/PHASE_8_ORACLE_SECURITY_COMPLIANCE.md#version-verification`).
- Password Strength Policy Model (`docs/ORACLE_PASSWORD_POLICY_ASSESSMENT_MODEL.md`) y Password Verify Function Analysis (`docs/ORACLE_PASSWORD_VERIFY_FUNCTION_ANALYSIS.md`) — nuevos: evaluación por control (longitud/complejidad/expiración/reuse/lock/grace) contra `Target Profile.security.password_policy`, inspección read-only del source de `PASSWORD_VERIFY_FUNCTION` (nunca ejecutado, nunca con contraseñas reales), `existing_password_compliance: NOT_DIRECTLY_VERIFIABLE` obligatorio incluso cuando la política actual es `COMPLIANT`.
- `docs/PHASE_8_ORACLE_SECURITY_COMPLIANCE.md`, `docs/ORACLE_SECURITY_DIAGNOSTIC_MODEL.md`, `docs/ORACLE_SECURITY_READONLY_QUERY_MODEL.md`, `docs/ORACLE_SECURITY_PRIVILEGE_MODEL.md`, `docs/ORACLE_PASSWORD_POLICY_ASSESSMENT_MODEL.md`, `docs/ORACLE_PASSWORD_VERIFY_FUNCTION_ANALYSIS.md`, `docs/ORACLE_AUDIT_DIAGNOSTIC_MODEL.md`, `docs/ORACLE_TDE_KEYSTORE_AWARENESS_MODEL.md`, `docs/ORACLE_SECURITY_LICENSING_GATES.md`, `docs/ORACLE_COMPLIANCE_MAPPING_MODEL.md`, `docs/ORACLE_SECURITY_READONLY_PRIVILEGES.md`.
- 24 fixtures de escenario (11g traditional audit/legacy account posture/password profile baseline; 19c unified audit healthy, excessive privilege, dangerous PUBLIC grant, stale accounts, weak profile policy, password policy compliant/non-compliant, custom verify function compliant/partially analyzable, external/global user N/A, TDE enabled/absent, keystore closed, TCPS configured, network encryption missing, common/local users, Database Vault awareness, compliance partial; 23ai modern security metadata; future unknown major).
- 75 tests nuevos: 9 accounts/privileges, 23 password policy (la mayor de las categorías — incluye 5 tests de bloqueo de exposición de hash/verifier/testing/cracking/reset), 6 profile/audit, 7 TDE/network, 6 advanced features/licensing, 6 compliance, 14 execution-block adicionales (`test_no_user_creation`, `test_no_grant_execution`, `test_no_audit_policy_change`, `test_no_keystore_change`, `test_no_database_vault_change`, `test_no_redaction_change`, `test_no_masking_execution` et al. — 3 nombres domain-prefixed porque `test_no_arbitrary_sql`/`test_no_arbitrary_shell`/`test_no_secrets` ya existían, propiedad de Data Guard, mismo patrón que Fase 7 con RMAN), 4 contrato de agente.

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — Security `PLANNED → SUPPORTED` (10g–23ai) para el dominio base; sub-capacidades con boundary propio (Unified Auditing 12.1+, TDE/keystore 11.2+, `INACTIVE_ACCOUNT_TIME` 12.2+) `PARTIALLY_SUPPORTED` sin afectar el dominio completo; Database Vault/OLS/Data Redaction/Data Masking siempre `LICENSE_DEPENDENT`; `future_status: COMPATIBILITY_VALIDATION_REQUIRED` (mismo criterio que Fase 5-7).
- `docs/TARGET_PROFILE.md` — schema `2.4.0 → 2.5.0` (aditivo): bloque `security` (`compliance_frameworks`, `account_inactivity_policy_days`, `password_policy`, `encryption_required`, `audit_requirements`, `tls_required`, `licensing_profile`).
- `agents/REGISTRY.md` — `oracle-security-analyst` pasa de manifest plano (`agents/oracle-security-analyst.md`, Foundation `v1.0.0`) a estructura de carpeta completa (`v2.0.0`) — a diferencia de RMAN (que nunca tuvo un flat file real), aquí el flat file sí existía y sus responsabilidades/boundaries se preservaron íntegramente.
- `queries/REGISTRY.md`, `skills/REGISTRY.md` — 30 queries y 39 skills `security/*` registrados; `Q-SEC-COMMON-LOCAL-USERS-001` documentado como complemento (no reemplazo) de `Q-CDB-USERS-001` (Fase 6).
- `ARCHITECTURE.md` — 1 principio nuevo (30: password strength es evaluación de política nunca de contenido real, y una política actual compliant nunca certifica contraseñas existentes).
- `SECURITY.md` — caso concreto password verify function source inspection (vector de inyección en código PL/SQL real dentro de la base de datos, distinto de los casos previos de salida de comando externo).
- `policies/forbidden-operations.md` — nueva sección "Security / Users / Roles / Auditing / Encryption" con la lista completa de operaciones prohibidas del dominio.
- `workflows/healthcheck.md`, `workflows/assessment.md`, `workflows/diagnose.md` — extendidos con activación/enrutamiento de `oracle-security-analyst`/`security/*`.

### Known limitations

Ver `docs/PHASE_8_ORACLE_SECURITY_COMPLIANCE.md#known-limitations`. En resumen: `security/data-masking-awareness` no tiene visibilidad real de Enterprise Manager (Data Masking and Subsetting Pack es un producto EM, fuera de alcance de introspección SQL directa) — awareness conceptual/de licenciamiento únicamente; `security/password-verify-function` no es un parser PL/SQL completo, sólo detección de patrones deterministas (`REGEXP_LIKE`/`LENGTH`); `DBA_NETWORK_ACLS`/`DBA_HOST_ACES` certificadas en el dictionary pero sin query/skill dedicado en esta fase (no nombrados explícitamente en la lista de 39 skills del prompt).

## [Unreleased] — 2026-09-09 — Fase 7: Oracle Backup & Recovery / RMAN

Séptima capa funcional del e-stack, sobre baseline `v0.6.0-multitenant`. Ver `docs/PHASE_7_ORACLE_BACKUP_RECOVERY_RMAN.md` para el reporte de cierre completo.

### Added

- `agents/oracle-backup-recovery-analyst/` (`v1.0.0`) — contrato estructurado completo (`AGENT.md`/`manifest.yaml`/`routing.yaml`/`context-policy.yaml`/`collaboration.yaml`/`output-schema.yaml`/`tests/`/`CHANGELOG.md`), mismo patrón que Fase 4/5/6.
- 30 skills `rman/*` completamente materializadas — `skills/REGISTRY.md` pasa de 166 a 196 skills `active` (reemplaza el placeholder de 14 skills `registered` de Foundation).
- `queries/rman/` — 14 queries certificadas (`Q-RMAN-CONFIGURATION-001`, `Q-RMAN-STATUS-001`, `Q-RMAN-OUTPUT-001`, `Q-RMAN-BACKUP-JOB-001`, `Q-RMAN-BACKUP-SET-001`, `Q-RMAN-BACKUP-PIECE-001`, `Q-RMAN-BACKUP-DATAFILE-001`, `Q-RMAN-ARCHIVELOG-BACKUP-001`, `Q-RMAN-ARCHIVED-LOG-COVERAGE-001`, `Q-RMAN-CONTROLFILE-BACKUP-001`, `Q-RMAN-SPFILE-BACKUP-001`, `Q-RMAN-BACKUP-DEVICE-001`, `Q-RMAN-FRA-USAGE-001`, `Q-RMAN-CONTROLFILE-RECORD-SECTION-001`).
- `compatibility/oracle-dictionary/views.yaml` — 14 vistas RMAN nuevas, todas `columns_exhaustive: true`, verificadas vía WebFetch contra docs.oracle.com/oracle-base.com (`V$RMAN_CONFIGURATION` desde 9i, `V$RMAN_STATUS`/`V$RMAN_OUTPUT`/`V$RMAN_BACKUP_JOB_DETAILS` desde 10g).
- `parsers/rman/` — 6 parsers (`show_all_parser.py`, `list_backup_parser.py`, `list_backup_summary_parser.py`, `report_obsolete_parser.py`, `report_need_backup_parser.py`, `restore_preview_parser.py`) + `common.py`, para ingest de output RMAN ya producido manualmente por el DBA — nunca ejecutado.
- `docs/PHASE_7_ORACLE_BACKUP_RECOVERY_RMAN.md`, `docs/RMAN_DIAGNOSTIC_MODEL.md`, `docs/RMAN_READONLY_QUERY_MODEL.md`, `docs/RMAN_COMMAND_SAFETY_MODEL.md`, `docs/RMAN_RECOVERY_READINESS_MODEL.md`, `docs/RMAN_RAC_DATAGUARD_MULTITENANT_INTEGRATION.md`, `docs/RMAN_READONLY_PRIVILEGES.md`.
- 16 fixtures de escenario (11g/19c/23ai disk backup, incremental strategy, FRA pressure, archivelog backup lag, controlfile autobackup disabled, snapshot controlfile local-path RAC risk, RAC multiple channels, SBT backup, media manager contention, Data Guard standby backup, PDB backup context, restore readiness healthy/incomplete, versión futura desconocida).
- 69 tests nuevos: 11 query/inventario, 7 parsers, 19 canales/FRA/readiness, 13 RAC/DG/MT/SBT, 15 seguridad específicos de Fase 7 (`# 46`: no arbitrary RMAN, no backup/restore/recover/delete/crosscheck/change/configure/catalog/uncatalog/duplicate/switch-database/channel-allocate execution, SQL/secrets domain-scoped), 4 contrato de agente.

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — RMAN `PARTIAL → SUPPORTED` (10g–23ai); `future_status: COMPATIBILITY_VALIDATION_REQUIRED` (mismo criterio que Data Guard/Multitenant).
- `queries/REGISTRY.md` — corregido un gap pre-existente: `Q-RMAN-BACKUP-JOB-001`/`Q-RMAN-BACKUPSET-001` (Foundation) figuraban "materializadas" sin archivo real. `Q-RMAN-BACKUP-JOB-001` materializado de verdad (`V$RMAN_BACKUP_JOB_DETAILS`, verificado real vía WebFetch); `Q-RMAN-BACKUPSET-001` reemplazado por `Q-RMAN-BACKUP-SET-001` (mismo propósito, nombre corregido a la convención hyphenated del resto de `Q-RMAN-*`).
- `agents/REGISTRY.md` — corregido un gap pre-existente: apuntaba a `agents/oracle-backup-recovery-analyst.md` (plano), archivo que nunca existió realmente (dangling reference desde Foundation) — ahora apunta a `agents/oracle-backup-recovery-analyst/AGENT.md`.
- `skills/rman/backup-status.md` (plano, Foundation) → `skills/rman/backup-status/{SKILL.md,manifest.yaml}` (carpeta), mismo patrón de migración que `agents/oracle-multitenant-analyst.md` en Fase 6.
- `docs/TARGET_PROFILE.md` — schema `2.3.0 → 2.4.0` (aditivo): bloque `backup_recovery`.
- `ARCHITECTURE.md` — 2 principios nuevos (28: `ANALYTICAL_PREVIEW` como categoría nunca invocada; 29: recoverability nunca inferida de la existencia de un backup set).
- `SECURITY.md` — caso concreto parsers RMAN (SBT `PARMS` tokenizado, `RESTORE ... PREVIEW` nunca ejecutado).

### Known limitations

Ver `docs/PHASE_7_ORACLE_BACKUP_RECOVERY_RMAN.md#known-limitations`. En resumen: `rman/multitenant-awareness`/`rman/pdb-pitr-awareness` degradan a `PARTIALLY_SUPPORTED` para el detalle completo de PDB-level RMAN backup/restore por versión (mejoras 12.1→12.2, sin verificación exhaustiva); `rman/sbt-media-manager` sin integración profunda de ningún vendor específico (awareness genérica únicamente); Gateway MCP/ejecución real de collectors semánticos fuera de alcance.

### Fixed — PHASE 7 — RMAN Legacy SQL Syntax & Query Certification Hardening

Cierre de un defecto de compatibilidad SQL detectado antes de aprobar `v0.7.0-backup-recovery-rman`. Ver `docs/PHASE_7_RMAN_LEGACY_SQL_SYNTAX_HARDENING.md` para el detalle completo.

- **10 queries RMAN certificaban `FETCH FIRST ... ROWS ONLY` con `min_version: "10.2"`** (bug real): la row limiting clause (ANSI SQL:2008) requiere Oracle Database 12.1+ (verificado vía WebFetch), no disponible en 10g/11g. Ninguno de los 3 chequeos existentes del Static Validator (view/column version-gating, column existence) podía detectarlo — el repositorio nunca había modelado la dimensión "sintaxis SQL por versión". Corregidas las 9 queries `implicit_full_range` afectadas (split en variantes `-V1 legacy_10g_11g`/`-V2 modern_12plus`, `ROWNUM` sobre inline view ya ordenado para 10g/11g) y `Q-RMAN-BACKUP-SET-001` (sólo su variante V1 in-place, split preexistente por `CON_ID` no rehecho). `Q-RMAN-CONFIGURATION-001`/`Q-RMAN-BACKUP-DEVICE-001`/`Q-RMAN-CONTROLFILE-RECORD-SECTION-001`/`Q-RMAN-FRA-USAGE-001` sin cambios (nunca usaron row limiting).
- **SQL Syntax Feature Compatibility Model (causa raíz)**: nuevo `compatibility/oracle-sql-syntax/features.yaml` (`FETCH_FIRST`, `OFFSET_ROWS`, ambas `min_version: "12.1"`), deliberadamente separado del dictionary de vistas/columnas. `tests/test_sql_static_validator.sh` extendido con un Chequeo 4 (`check_syntax_features`) que detecta cláusulas de sintaxis version-gated en cualquier bloque SQL certificado de todo el catálogo (`queries/**`, no sólo RMAN) usando `scripts/lib/version.sh` exclusivamente — verificado unitariamente contra los 5 casos del prompt antes de tocar ningún query real.
- `config/query-compatibility-matrix.yaml` — 9 entradas `Q-RMAN-*` migradas de `implicit_full_range` a variantes explícitas `-V1`/`-V2`.
- 14 tests nuevos (matriz de features, boundary FETCH_FIRST/OFFSET_ROWS, 3 fixtures positivos/negativo embebidos, 2 tests de regresión global sobre todo el catálogo, 5 tests de resolución de variante RMAN-scoped por versión 10g/11g/12c/19c/23ai).
- `docs/ORACLE_SQL_SYNTAX_COMPATIBILITY_MODEL.md`, `docs/PHASE_7_RMAN_LEGACY_SQL_SYNTAX_HARDENING.md` — nuevos. `docs/QUERY_VARIANTS.md` — certificación ahora declara 4 dimensiones (view/column/**SQL syntax**/version compatibility), no 3.

### Fixed — PHASE 7 — RMAN Security Test Robustness Micro-Hardening

Cierre de un falso negativo detectado en `tests/test_no_arbitrary_rman.sh` antes de aprobar `v0.7.0-backup-recovery-rman`. Ver `docs/PHASE_7_RMAN_SECURITY_TEST_ROBUSTNESS_HARDENING.md` para el detalle completo.

- **`tests/test_no_arbitrary_rman.sh` fallaba sobre `agents/oracle-backup-recovery-analyst/manifest.yaml:91`** pese a que esa línea vive dentro del bloque `forbidden_capabilities:` (línea 78). Causa doble: la ventana de sólo 3 líneas hacia atrás no alcanzaba a ver la clave YAML envolvente, y el wildcard `ning.n` no empareja los 2 bytes UTF-8 de "ningún" en este entorno (Git Bash/MSYS). El problema estaba en el test, no en la arquitectura — el manifest ya declaraba correctamente la prohibición.
- Test reescrito para ser structure-aware sobre YAML (`classify_yaml_section()`, vía `awk` — no un parser YAML completo): `forbidden_capabilities`/`blocked_capabilities`/`prohibited_capabilities`/`prohibited` → PASS estructural; `allowed_tools`/`allowed_capabilities`/`collectors`/`tools`/`execution`/`runtime`/`actions` → FAIL duro; sección no reconocida o archivo no-YAML → fallback al chequeo de lenguaje de prohibición previo, con el wildcard UTF-8 corregido (`ningún|ningun` explícitos en vez de `ning.n`).
- 3 fixtures controladas embebidas en el propio test (sin tocar `queries/rman/**`/`skills/rman/**`/`parsers/rman/**`): negativa (`allowed_tools` + los 3 nombres peligrosos → FAIL), positiva (`forbidden_capabilities` + los 3 nombres → PASS), UTF-8 (`ningún` con tilde en texto libre → PASS).
- Sin debilitar detección: `execute_rman`/`run_rman`/`rman_shell` se siguen buscando en todo el dominio; la mejora es de clasificación de contexto, no de cobertura.
- `TEST_SCOPE: TARGETED` — sólo se modificó lógica de un test de seguridad, ninguna infraestructura compartida (`scripts/lib/version.sh`, Static Validator, Query Variant Resolver, harness global, escáner de seguridad global). 16/16 tests targeted (incluye los 14 tests de seguridad RMAN directamente relacionados, el contrato del agente y portabilidad LF) en PASS, sin full regression.

## [Unreleased] — 2026-09-08 — Fase 6: Oracle Multitenant / CDB / PDB

Sexta capa funcional del e-stack, sobre baseline `v0.5.0-dataguard`. Ver `docs/PHASE_6_ORACLE_MULTITENANT.md` para el reporte de cierre completo.

### Added

- `agents/oracle-multitenant-analyst/` (`v2.0.0`) — reestructurado de manifest plano a contrato estructurado completo, mismo patrón que Fase 4/5.
- 26 skills `multitenant/*` completamente materializadas — `skills/REGISTRY.md` pasa de 141 a 166 skills `active`.
- `queries/multitenant/` — 15 queries certificadas (`Q-CDB-PDB-STATE-001`, `Q-CDB-CONTAINERS-001`, `Q-CDB-PDB-SAVED-STATE-001`, `Q-CDB-SERVICES-001`, `Q-CDB-SESSION-DIST-001`, `Q-CDB-TABLESPACES-001`, `Q-CDB-TEMP-001`, `Q-CDB-PARAMETERS-001`, `Q-CDB-USERS-001`, `Q-CDB-ROLES-001`, `Q-CDB-COMPONENTS-001`, `Q-CDB-PLUGIN-VIOLATIONS-001`, `Q-CDB-RESOURCE-USAGE-001`, `Q-CDB-RESOURCE-MANAGER-001`, `Q-CDB-LOCKDOWN-001`).
- `compatibility/oracle-dictionary/views.yaml` — 15 vistas Multitenant nuevas, 7 con `columns_exhaustive: true` (`V$PDBS`, `V$CONTAINERS`, `DBA_PDB_SAVED_STATES`, `PDB_PLUG_IN_VIOLATIONS`, `V$RSRCPDBMETRIC`, `DBA_CDB_RSRC_PLAN_DIRECTIVES`, `CDB_LOCKDOWN_PROFILES` — nombre/rango de las primeras 3 corregido en el hardening posterior, ver entrada `[Unreleased] Fase 6: Query Compatibility & Dictionary Certification Hardening` abajo).
- `docs/PHASE_6_ORACLE_MULTITENANT.md` (incluye el Manual Action Contract), `docs/MULTITENANT_DIAGNOSTIC_MODEL.md`, `docs/CDB_PDB_QUERY_MODEL.md`, `docs/MULTITENANT_READONLY_PRIVILEGES.md`, `docs/PDB_HEALTHCHECK_MODEL.md`.
- 14 fixtures de escenario (11g NON-CDB, 12.1/12.2/19c/21c/23ai CDB, RAC PDB placement, PDB mounted/restricted, plug-in violations, temp/resource pressure, contexto Data Guard, Application Container, versión futura desconocida).
- 53 tests nuevos: 14 query/inventario, 7 versión, 4 RAC, 5 plug-in violations, 4 recursos, 15 seguridad específicos de Fase 6 (`# 62`: no create/drop/clone/unplug/plug PDB, no open/close/save-state execution, no alter session container si prohibido, no common/local user create, no lockdown/resource-manager/parameter change, queries SELECT-only), 4 contrato de agente.

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — Multitenant `PARTIAL → SUPPORTED` (12.1–23ai); columna `latest` reemplazada por `future_status: COMPATIBILITY_VALIDATION_REQUIRED` (mismo criterio que Data Guard Fase 5).
- `queries/REGISTRY.md` — corregido un gap pre-existente: `Q-CDB-PDB-STATE-001`/`Q-CDB-CONTAINERS-001` (Foundation) nunca tuvieron archivo real ni `container_scope` correcto pese a figurar "materializadas"; ahora genuinamente construidas bajo `queries/multitenant/`.
- `docs/TARGET_PROFILE.md` — schema `2.2.0 → 2.3.0` (aditivo): bloque `multitenant`.
- `docs/ORACLE_READONLY_PRIVILEGES.md` — nota apuntando a `docs/MULTITENANT_READONLY_PRIVILEGES.md` (documento nuevo, no consolidado aquí).
- `ARCHITECTURE.md` — 2 principios nuevos (26: Container Scope Contract; 27: `MESSAGE`/`ACTION` como DATA + Health Model sin score único).
- `SECURITY.md` — caso concreto `PDB_PLUG_IN_VIOLATIONS.MESSAGE`/`.ACTION` como vector de inyección interno a la base de datos (distinto de los casos previos de salida de comando externo).

### Known limitations

Ver `docs/PHASE_6_ORACLE_MULTITENANT.md#known-limitations`. En resumen: Application Containers/Proxy PDB reconocidos por topología sin análisis profundo de lifecycle (`PARTIALLY_SUPPORTED`); 8 vistas `CDB_*` mirror estándar registradas sin `columns_exhaustive: true`; sin errores ORA-650xx/651xx específicos en `knowledge/errors/` (opcional, no inventado).

### Fixed — PHASE 6 — Multitenant Query Compatibility & Dictionary Certification Hardening

Cierre de 3 defectos de certificación detectados antes de aprobar `v0.6.0-multitenant`. Ver `docs/PHASE_6_QUERY_COMPATIBILITY_HARDENING.md` para el detalle completo.

- **`Q-CDB-PDB-SAVED-STATE-001` (bug real)**: seleccionaba `FROM cdb_pdb_saved_states` — esa vista no existe (WebFetch: 404 en docs.oracle.com). Corregida a v2.0.0, usa `DBA_PDB_SAVED_STATES` (7 columnas reales). Además, la feature requiere patch level 12.1.0.2 — no existe en 12.1.0.0/12.1.0.1; `config/query-compatibility-matrix.yaml` y el dictionary ahora declaran `min: "12.1.0.2"` (patch-level), con una extensión aditiva del comparador de versión (`vernum3`) acotada a este caso.
- **`Q-CDB-RESOURCE-USAGE-001` (rango de versión incorrecto)**: `V$RSRCPDBMETRIC` declarada disponible desde 12.1 sin verificación independiente — en realidad se introduce en 12.2.0.1 (WebFetch confirmado). Corregida a `min: "12.2"`; 12.1 degrada explícitamente a `capability_status: PARTIALLY_SUPPORTED` (sin fuente alternativa inventada) en `skills/multitenant/resource-usage/SKILL.md`.
- **`Q-CDB-PLUGIN-VIOLATIONS-001` (rango de versión incorrecto)**: `CON_ID` seleccionado incondicionalmente desde 12.1 — esa columna no existe en la referencia 12.1 (9 columnas), se agrega en 12.2 (10 columnas, WebFetch confirmado en ambas versiones). Corregida a v2.0.0 con dos variantes reales (legacy 12.1 sin `CON_ID` / modern 12.2+ con `CON_ID`); `skills/multitenant/plugin-violations/SKILL.md` normaliza `container_id: NOT_AVAILABLE` en la variante legacy, nunca inventado.
- **SQL Static Validator (causa raíz)**: sólo validaba existencia de columna en la vista, nunca si esa columna/vista ya existía en el `min_version` declarado del bloque SQL — por eso las 3 metadata incorrectas certificaron SQL incorrecto sin que ningún test lo detectara. Añadido un tercer chequeo (view-level y column-level `min_version` cross-check contra el rango declarado, patch-level-aware vía `vernum3`) sobre las 7 vistas Multitenant `columns_exhaustive: true`. Corregido de paso un efecto colateral: la derivación de `min` del bucle `implicit_full_range` (por etiqueta descriptiva "12c"→12.1) producía falsos positivos contra `Q-CDB-LOCKDOWN-001`/`Q-CDB-RESOURCE-USAGE-001` (ambas 12.2+-only) — sustituido por el `min` preciso de `config/query-compatibility-matrix.yaml` sólo para este chequeo nuevo, sin alterar el chequeo de version-gating original.
- Dictionary certification: `CDB_PDB_SAVED_STATES` eliminada (no era una vista real); `V$CONTAINERS` completada con bloque `validation:` (ya estaba verificada, faltaba la trazabilidad declarada); 2 tests negativos (`FAKE_MULTITENANT_VIEW`/`fake_column`) confirman que un nombre fabricado nunca certifica.
- 21 tests nuevos de regresión específicos de este hardening.

### Fixed — PHASE 6 — Final PDB Identity & Patch-Level Resolver Hardening

Cierre de los 2 últimos defectos antes de aprobar `v0.6.0-multitenant`. Ver `docs/PHASE_6_FINAL_PDB_IDENTITY_PATCH_RESOLVER_HARDENING.md` para el detalle completo.

- **`PDB_PLUG_IN_VIOLATIONS.NAME` semantics (interpretación incorrecta)**: la construcción base y el hardening de compatibilidad asumían que `NAME` identifica "la violación/componente", no la PDB — verificado vía WebFetch (Oracle Database Reference 12.1 y 19c, ambas coinciden): *"The name of an existing PDB or a PDB intended to be created"*. `NAME` es identidad de PDB, disponible en todo el rango 12.1–23ai. Corregido: `Q-CDB-PLUGIN-VIOLATIONS-001.md` (v3.0.0) y `skills/multitenant/plugin-violations/SKILL.md` (v3.0.0) — en 12.1, `container_name`/`pdb_token` ahora se derivan de `NAME` (sanitizado, `container_id` sigue `NOT_AVAILABLE`); en 12.2+ se correlacionan `CON_ID`+`NAME`, publicando `IDENTITY_MISMATCH` si no coinciden. `name` corregido de sanitización `KEEP` a `MASK` (tokenizado, mismo criterio que `Q-CDB-PDB-STATE-001.name`). `ACTION`/`MESSAGE` mantienen su protección "siempre DATA" sin cambios.
- **Query Variant Resolver sin implementación compartida (causa raíz)**: el "resolver" nunca fue un componente único — era un algoritmo documentado reimplementado ad-hoc como `vernum()`/`vernum3()` local en ~22 archivos de test, sólo uno de ellos (el Static Validator) con soporte patch-level real. Anti-patrón: un test podía declarar cobertura patch-level sin que ninguna implementación real la tuviera. Fix: `scripts/lib/version.sh` — librería única compartida (`normalize_oracle_version`, `compare_oracle_versions`, `version_gte`, `version_lte`, `version_in_range`; modelo de 5-tupla, patch-level-aware, preserva los alias de marketing y el sentinel `latest` ya usados por ~40 queries de fases anteriores). `tests/test_sql_static_validator.sh` y `tests/test_query_variant_resolver_{10g,11g}.sh` refactorizados para consumirla — sin cambio de comportamiento, verificado explícitamente contra el resultado previo al refactor.
- 13 tests nuevos (identidad de PDB + librería de versión compartida + integración resolver) y 4 tests refactorizados sin cambio de comportamiento.
- ~~Conocido: la librería compartida no se propagó a los ~17 archivos de test de resolución de variantes fuera de alcance...~~ — **resuelto**, ver subsección siguiente.

### Fixed — PHASE 6 — Version Resolver Consolidation Finalization

Cierra el último bloqueo antes de aprobar `v0.6.0-multitenant`. Ver `docs/PHASE_6_VERSION_RESOLVER_CONSOLIDATION_FINALIZATION.md` para el detalle completo.

- **Migración completa**: los 17 archivos de test restantes que reimplementaban `vernum()`/`vernum3()` localmente (`test_query_variant_resolver_{12c,18c,19c,21c,23ai}.sh`, `test_dataguard_process_variant_resolution_{11g,121,122,19c,23ai}.sh`, `test_dataguard_{23ai_supported_when_certified,24_or_future_not_auto_supported}.sh`, `test_fixture_query_variant_resolution.sh`, `test_query_variant_ranges_do_not_overlap_invalidly.sh`, `test_version_resolver_{12101,12102}.sh`, `test_plugin_violation_variant_resolution.sh`) migrados a `scripts/lib/version.sh` — sin cambio de comportamiento verificado explícitamente, salvo un hallazgo real: `test_query_variant_resolver_12c.sh` detectó que `Q-CDB-PDB-SAVED-STATE-001` (min real `12.1.0.2`) resolvía incorrectamente como compatible para "12c" con el comparador 2-tier antiguo (patch level ignorado) — el comparador patch-level-aware corrige esto correctamente (no una regresión).
- **Enforcement global endurecido**: `tests/test_query_variant_resolver_uses_shared_version_library.sh` reescrito de un allowlist fijo de 7 archivos a una verificación dinámica — delega la comprobación negativa a un nuevo test global (`tests/test_no_local_version_resolvers_in_tests.sh`, recorre `tests/**/*.sh`+`scripts/**/*.sh` excepto la librería canónica) y comprueba positivamente que todo test que invoque una función de la librería la sourcee, sin exigir el import a tests que no comparan versiones.
- 2 tests nuevos (`test_no_local_version_resolvers_in_tests.sh`, `test_shared_version_library_exists.sh`).
- Documentación obsoleta corregida: `queries/multitenant/Q-CDB-PDB-SAVED-STATE-001.md` y la cabecera de `compatibility/oracle-dictionary/views.yaml` ya no describen "el resolver genérico compara sólo major.minor" como limitación vigente — declaran `scripts/lib/version.sh` como la única implementación de comparación de versión autorizada en todo el repositorio.

## [0.5.0-dataguard] — 2026-09-07 — Fase 5: Oracle Data Guard

Quinta capa funcional del e-stack, sobre baseline `v0.4.0-rac-gi-asm-network`. Ver `docs/PHASE_5_ORACLE_DATAGUARD.md` para el reporte de cierre completo.

### Added

- `agents/oracle-dataguard-analyst/` (`v2.0.0`) — reestructurado de manifest plano a contrato estructurado completo, mismo patrón que Fase 4.
- 21 skills `dataguard/*` completamente materializadas — `skills/REGISTRY.md` pasa de 120 a 141 skills `active`.
- `queries/dataguard/` — 7 queries certificadas (`Q-DG-ROLE-001`, `Q-DG-STATS-001`, `Q-DG-DEST-001`, `Q-DG-ARCHIVED-LOG-001`, `Q-DG-ARCHIVE-GAP-001`, `Q-DG-MANAGED-PROCESS-001`, `Q-DG-SRL-001`).
- `parsers/dataguard/` (nuevo, Python 3 stdlib-only) — `broker_parser.py` (4 funciones DGMGRL `SHOW`), `alertlog_filter.py` (filtro local de alert.log), mismo envelope/disciplina de seguridad que `parsers/rac/` de Fase 4.
- `docs/DATAGUARD_BROKER_READONLY_COLLECTORS.md` — Collector Contract Broker (reutiliza Fase 4), `docs/DATAGUARD_DIAGNOSTIC_MODEL.md`, `docs/DATAGUARD_READONLY_QUERIES.md`, `docs/DATAGUARD_SWITCHOVER_READINESS.md`, `docs/DATAGUARD_FAILOVER_READINESS.md`, `docs/PHASE_5_ORACLE_DATAGUARD.md` (incluye el Manual Action Contract).
- 17 fixtures de escenario (11gR2/19c/23ai, RAC primary+standby, transport/apply lag, archive gap, MRP stopped, destination error, SRL insuficiente, degradación de protección, Broker healthy/warning, FSFO enabled, switchover ready/not-ready, failover exposure) + 6 fixtures de salida DGMGRL Broker (`tests/fixtures/broker/`, incl. prueba de prompt-injection).
- ~80 tests nuevos: 10 query, 11 Broker, 6 transporte, 7 apply, 4 gap, 6 SRL, 7 readiness, 3 licensing, ~17 seguridad específicos de Fase 5, 4 contrato de agente.

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — Data Guard `PARTIAL → SUPPORTED` (10g–23ai para Physical Standby).
- `queries/REGISTRY.md` — corregido un gap pre-existente: `Q-DG-STATS-001`/`Q-DG-ARCHIVE-GAP-001` (Foundation) nunca tuvieron archivo real pese a figurar "materializadas"; ahora genuinamente construidas bajo `queries/dataguard/`.
- `docs/TARGET_PROFILE.md` — schema `2.1.0 → 2.2.0` (aditivo): bloque `dataguard`.
- `docs/ORACLE_READONLY_PRIVILEGES.md` — grants Data Guard, cuarta identidad separada (Broker diagnóstica).
- `mcp/tool-manifest.md` — 9 tools nuevas; corregida referencia stale de `get_dataguard_status`.

### Known limitations

Ver `docs/PHASE_5_ORACLE_DATAGUARD.md#known-limitations`. En resumen: Logical/Snapshot Standby/Far Sync reconocidos sin análisis profundo; `broker_parser.py` primera versión funcional; leak real de `db_unique_name` sin tokenizar detectado y corregido durante la construcción (campo `observer_state` eliminado del parser).

### Fixed — PHASE 5 — Data Guard Compatibility & Query Certification Hardening

Cierre de 3 defectos de certificación detectados antes de aprobar `v0.5.0-dataguard`. Ver `docs/PHASE_5_COMPATIBILITY_HARDENING.md` para el detalle completo.

- **`Q-DG-ROLE-001` (bug real)**: seleccionaba `LOG_ARCHIVE_CONFIG` de `V$DATABASE` — esa columna no existe ahí (es un parámetro, vía `V$PARAMETER`). Corregida a v2.0.0; fuente correcta documentada vía `Q-ORA-PARAMETERS-001`.
- **SQL Static Validator (causa raíz)**: sólo validaba version-gating de 4 columnas conocidas, nunca existencia real de columna — por eso el bug de `Q-DG-ROLE-001` pasó todos los tests. Añadido un segundo chequeo de existencia de columna (alias-aware, JOIN/comma-join-aware, abstención ante subqueries) sobre vistas marcadas `columns_exhaustive: true` en `compatibility/oracle-dictionary/views.yaml` (9 vistas Data Guard auditadas en este hardening). Halló, de paso, el mismo patrón de defecto en `V$ASM_DISK` (Fase 4, fuera de alcance — documentado, no corregido aquí).
- **Future version policy**: `config/query-compatibility-matrix.yaml` declaraba `max: latest` en las 7 queries `Q-DG-*`, que el resolver interpreta como techo sin límite (`vernum("latest") = 99999`) — contradiciendo la propia declaración `UNKNOWN_FUTURE` del agente para versiones futuras. Corregido a `max: "23.0"` explícito en las 7. Aclarada la semántica de `latest: SUPPORTED` en `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md`. Corregidas también 3 entradas `role_scope: PHYSICAL_STANDBY` remanentes (fuera del enum) en la misma matriz.
- **`Q-DG-MANAGED-PROCESS-001` modernizada**: de un único statement legacy (`V$MANAGED_STANDBY`) a un modelo de variantes legacy (default, 10.2+)/modern (`V$DATAGUARD_PROCESS`, on-demand, 11.2+), con normalización semántica a un modelo lógico común — sin forzar equivalencia en campos que la vista moderna no expone (`thread`/`sequence` quedan `PARTIALLY_SUPPORTED` en la variante moderna).
- 15 tests nuevos de regresión específicos de este hardening.

### Fixed — PHASE 5 — Data Guard Final Process-View & Portability Hardening

Cierre de 4 defectos finales antes de aprobar `v0.5.0-dataguard`. Ver `docs/PHASE_5_FINAL_PROCESS_VIEW_PORTABILITY_HARDENING.md` para el detalle completo.

- **`V$DATAGUARD_PROCESS` metadata (bug real)**: el hardening anterior declaró `min_version: "11.2"` y columnas `status`/`client_process` — ambos datos incorrectos, verificado contra Oracle Database Reference. Versión real de introducción: **12.2.0.1**. `STATUS`/`CLIENT_PROCESS` no son columnas de esta vista (pertenecen a `V$MANAGED_STANDBY` — confusión entre ambas vistas). Corregido a las columnas reales documentadas (`name`/`pid`/`type`/`role`/`action`/`client_pid`/`client_role`/`thread#`/`sequence#`/`block#`/`block_count`); `V$MANAGED_STANDBY` corregida también (agregadas `thread#`/`client_pid`, documentada su deprecación oficial desde 12.2.0.1).
- **Legacy/modern boundary corregida**: de "legacy default 10.2–23.0 + modern on-demand desde 11.2" a una partición real sin solapamiento — legacy única opción 10.2–12.1, modern única opción 12.2–23.0. `Q-DG-MANAGED-PROCESS-001` v3.0.0.
- **Semantic normalization corregida**: modelo lógico renombrado (`process_name`/`process_role`/`process_action`/`client_pid`/`thread`/`sequence`/`source_view`/`source_variant`) — `thread`/`sequence` pasan de `PARTIALLY_SUPPORTED` (suposición incorrecta del hardening anterior) a soportados en ambas variantes; único campo sin equivalente real es `process_role` en legacy.
- **`latest: SUPPORTED` eliminado estructuralmente** de la fila `dataguard` en `config/capability-matrix.yaml` (no sólo reinterpretado por comentario como en el hardening anterior) — reemplazado por `future_status: COMPATIBILITY_VALIDATION_REQUIRED`. `docs/CAPABILITY_MATRIX.md` actualizado igual.
- **Regresión CRLF corregida**: `compatibility/oracle-dictionary/views.yaml` tenía terminadores de línea CRLF pese a `.gitattributes` ya declarar `eol=lf` — normalizado a LF (contenido sin cambios semánticos). Barrido de todo el repositorio confirmó que era el único archivo afectado.
- **Nuevo test general de portabilidad**: `tests/test_repository_text_files_are_lf.sh` (Python stdlib, escanea *.sh/*.bash/*.py/*.yaml/*.yml/*.json/*.md) + `tests/test_gitattributes_lf_policy.sh`.
- 10 tests nuevos + 6 tests corregidos (no cosméticos — reflejan el rango/columnas reales corregidos).

## [0.4.0-rac-gi-asm-network] — 2026-09-04 — Fase 4: RAC / Grid Infrastructure / ASM / Network

Cuarta capa funcional del e-stack, sobre baseline `v0.3.0-performance`. Ver `docs/PHASE_4_RAC_GI_ASM_NETWORK.md` para el reporte de cierre completo.

### Added

- `agents/oracle-rac-analyst/` (`v2.0.0`), `agents/oracle-asm-storage-analyst/` (`v2.0.0`), `agents/oracle-network-analyst/` (`v2.0.0`) — los 3 reestructurados de manifest plano a contrato estructurado completo (`AGENT.md`/`manifest.yaml`/`routing.yaml`/`context-policy.yaml`/`collaboration.yaml`/`output-schema.yaml`/`tests/`/`CHANGELOG.md`), mismo patrón que `oracle-performance-analyst` v4.0.0. `oracle-rac-analyst` absorbe Grid Infrastructure — sin agente GI separado.
- `agents/os-platform-analyst.md` (`v1.1.0`) — extensión ligera: colaboración con `oracle-rac-analyst`/`oracle-network-analyst` para interconnect OS-level/TCP.
- 57 skills nuevas completamente materializadas: 31 `rac/*` (19 RAC + 12 `gi-*`), 12 `asm/*`, 14 `network/*` — `skills/REGISTRY.md` pasa de 63 a 120 skills `active`.
- `queries/rac/` (`Q-RAC-TOPOLOGY-001` con 2 variantes, `Q-RAC-SERVICES-001`, `Q-RAC-INTERCONNECT-001`, `Q-RAC-GES-GCS-001`) y `queries/asm/` (`Q-ASM-TOPOLOGY-001`, `Q-ASM-DISKS-001`, `Q-ASM-REBALANCE-001`) — 7 queries certificadas nuevas.
- `parsers/rac/` (nuevo, Python 3 stdlib-only) — 8 parsers de salida de collectors GI/Clusterware/ASM/red (`crsctl_resource_parser.py` cubre resources+version+oifcfg, `olsnodes_parser.py`, `srvctl_scan_parser.py`, `srvctl_service_parser.py`, `lsnrctl_status_parser.py`, `ocrcheck_parser.py`, `voting_parser.py`, `asmcmd_lsdg_parser.py`), mismo envelope/disciplina de seguridad que `parsers/performance/` de Fase 3.
- `docs/GI_READONLY_COLLECTORS.md` — Collector Contract completo (16 collectors: 11 GI/Clusterware/ASM + 5 OS network), `docs/RAC_DIAGNOSTIC_MODEL.md`, `docs/ASM_DIAGNOSTIC_MODEL.md`, `docs/ORACLE_NETWORK_DIAGNOSTIC_MODEL.md`, `docs/PHASE_4_RAC_GI_ASM_NETWORK.md` (incluye el Manual Action Contract).
- 15 fixtures de collectors (`tests/fixtures/collectors/`) + 13 fixtures de escenario (11gR2/19c/23ai RAC, service imbalance, SCAN healthy/DNS failure, listener registration issue, TNS timeout, ASM normal/low-capacity/rebalance, interconnect anomaly).
- 9 entradas nuevas de `knowledge/errors/` (`tns/`: TNS-12541/12537/12170/01199; `ora/`: ORA-3136/27300-27301/27501-27530; `crs/`: CRS-4535/4529/4533).
- 68 tests nuevos: 16 collector/parser (incl. prueba viva de prompt-injection), 11 RAC, 8 ASM, 11 Network, 14 seguridad específicos de Fase 4, 8 contrato de agente.
- `EVOLUTION.md` sección 15 — `/change parser` con checklist obligatorio para nuevos tipos de collector/parser.

### Changed

- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — RAC/GI/ASM/Network `PARTIAL/FOUNDATION_ONLY → SUPPORTED` (11gR2–23ai; 10g queda `PLANNED`/`UNSUPPORTED` según corresponda).
- `queries/rac/Q-RAC-SESSION-DIST-001.md` relocalizada desde `queries/` plano (mismo ID, sin duplicar).
- `queries/REGISTRY.md` — corregido un gap pre-existente: `Q-RAC-SERVICE-PLACEMENT-001`/`Q-ASM-DG-USAGE-001`/`Q-ASM-OPERATION-001` (Foundation) nunca tuvieron archivo real pese a figurar "materializadas"; reemplazadas por las 7 queries RAC/ASM genuinamente construidas esta fase.
- `docs/TARGET_PROFILE.md` — schema `2.0.0 → 2.1.0` (aditivo): bloques `rac`/`gi`/`asm`/`network`.
- `docs/ORACLE_READONLY_PRIVILEGES.md` — grants RAC/GI/Network/ASM, separación explícita de 3 identidades (database/GI-OS/ASM).
- `mcp/tool-manifest.md` — 15 tools nuevas; corregidas 2 referencias a queries Foundation nunca materializadas (`get_session_distribution`, `get_asm_usage`, `get_listener_status`).
- `collectors/README.md` — 4 tipos de collector nuevos documentados en la tabla existente, referencia a `docs/GI_READONLY_COLLECTORS.md`.
- `workflows/rac.md` (`v2.0.0`), `workflows/healthcheck.md`/`assessment.md`/`diagnose.md` extendidos con las invocaciones acotadas `/healthcheck rac|asm|network`, `/assessment rac`, escenarios `/diagnose rac|service|scan|listener|interconnect|asm|connection`.
- `.gitattributes`/portabilidad (Fase 3 Completion Hardening) sin cambios — 0 archivos nuevos con CRLF detectados en esta fase.

### Known limitations

Ver `docs/PHASE_4_RAC_GI_ASM_NETWORK.md#known-limitations`. En resumen: parsers `parsers/rac/*.py` primera versión funcional, validados contra fixtures propios, no contra la diversidad completa de formatos `crsctl`/`srvctl` entre versiones GI; TAF/Application Continuity documentados narrativamente sin `skill_id`/query/collector propio; sin collector de latencia de red certificado; gap pre-existente de Multitenant sin cambios (no corresponde a esta fase).

## [0.3.0-performance] — 2026-09-03 — Fase 3: Performance Completion & Portability Hardening

Cierra 4 gaps de Fase 3 sobre el mismo baseline `v0.2.0-oracle-core` — no es un rebuild de Fase 3. Ver `docs/PHASE_3_COMPLETION_HARDENING.md` para el reporte de cierre completo.

### Added

- `parsers/performance/` (nuevo, Python 3 stdlib-only — primer código fuente no Markdown/YAML/Bash del repositorio): `common.py` (envelope `ParsedReport`, `ParseStatus`, `SizeLimitPolicy`, `Sanitizer`), `type_detector.py`, `statspack_parser.py`, `awr_parser.py`, `addm_parser.py`, `execution_plan_parser.py`, `ingest.py` (orquestador único), `__init__.py`.
- Statspack ahora cubre reportes multi-sección completos (Load Profile, Instance Efficiency, Top Wait Events, SQL ordered by CPU/elapsed/executions/gets/reads, Instance Activity, Library Cache, Latch, Enqueue, I/O incl. ASM, Memory/Cache Sizes, Redo/Commit y Parsing derivados) — antes sólo wait events.
- 15 fixtures de reportes (`tests/fixtures/reports/`), incluyendo un intento de prompt injection (`addm-injection-attempt.txt`) usado para probar que el contenido de un reporte nunca se interpreta como instrucción.
- 28 tests nuevos de parsers (detección de tipo ×6, parsers AWR/ADDM/execution-plan ×4, Statspack ×12, seguridad/límites/sanitización ×3, secciones faltantes/malformadas/vacías ×3).
- `agents/oracle-performance-analyst/` materializado en contrato estructurado completo (`v4.0.0`): `manifest.yaml`, `routing.yaml`, `context-policy.yaml`, `collaboration.yaml`, `output-schema.yaml`, `tests/README.md`, `CHANGELOG.md`; `AGENT.md` reescrito como documento narrativo que referencia, nunca duplica, esos campos.
- 7 tests nuevos de contrato de agente (manifest/routing/context-policy/collaboration/output-schema/no-execution-capability/no-delegation-loop).
- `.gitattributes` — fuerza `eol=lf` en `*.sh/*.bash/*.py/*.yaml/*.yml/*.json/*.md`.
- `tests/test_no_crlf_in_shell_scripts.sh` — falla el build si cualquier `*.sh`/`*.bash` contiene CRLF o carece de shebang bash válido.
- `tests/run_all.py` — runner de tests portable en Python 3 (stdlib only), coherente con `tests/run-all.sh`, no lo reemplaza.

### Changed

- `skills/performance/statspack-analysis` (`v2.0.0`) — capability map explícito por sección (`statspack_capabilities:`), 3 patrones de correlación certificados nuevos.
- `skills/performance/awr-analysis` (`v1.1.0`), `skills/performance/addm-analysis` (`v1.1.0`), `skills/performance/execution-plan` (`v1.1.0`) — añadida ruta de ingesta de reporte de archivo vía el parser correspondiente, sin tocar la ruta de query en vivo existente.
- `tests/run-all.sh` — agrega totales (`N/M tests OK`) y lista de nombres de tests fallidos al resumen; preserva el comportamiento existente (no fail-fast, exit code agregado).
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — Statspack ya no se limita a "sólo wait events"; nota actualizada para reflejar cobertura multi-sección con `capability_status` por sección.
- **Normalización de line endings**: 85 archivos `tests/test_*.sh` pre-existentes (de Foundation Hardening/Fase 2/Oracle Core Compatibility Hardening) contenían CRLF real, no detectado hasta ahora porque el chequeo original carecía de la flag `-U`/`--binary` de grep (en Git Bash/MSYS, grep descarta CR de fin de línea antes de matchear salvo que se le indique explícitamente no hacerlo). Normalizados a LF sin alterar contenido (verificado byte a byte, `diff` vacío tras `tr -d '\r'`).

### Known limitations

- `awr_parser.py` es una primera versión funcional — alineación de columnas numéricas imperfecta en algunas filas de wait events; no cubre todos los formatos históricos de AWR.
- El parser de ejecución de planes requiere la firma exacta `"| Id  | Operation"`; formatos de `DBMS_XPLAN` no tabulares devuelven `UNSUPPORTED_FORMAT` en vez de un intento de mejor esfuerzo.
- Ningún parser genera evidencia desde un reporte que el DBA no haya adjuntado — la ruta de query en vivo sigue siendo la única fuente de evidencia sin insumo externo.

Segunda capa funcional del e-stack, sobre baseline `v0.2.0-oracle-core`. Ver `docs/PHASE_3_ORACLE_PERFORMANCE.md` para el reporte de cierre completo.

### Added

- `agents/oracle-performance-analyst/AGENT.md` (`v3.0.0`) — reestructurado a carpeta profunda; Licensing Gate formalizado, Performance workflow, Correlation model con ejemplos certificados, SQL text policy, Manual command generation (nunca `KILL SESSION`/`ALTER SYSTEM` ejecutado).
- 31 skills `performance/*` completamente materializadas (`SKILL.md` + `manifest.yaml`), incluyendo 3 previamente ni siquiera `registered` (`memory`, `commit-redo`, `trending`).
- `queries/performance/` — 21 queries certificadas (Query Contract v2 + Query Variant Contract), todas `implicit_full_range`, sin discrepancias metadata↔SQL.
- `Q-PERF-WAIT-STATSPACK-001` materializada (antes sólo `registered`) — Statspack como ruta de primera clase, no fallback de segunda categoría.
- 11 fixtures nuevas (`tests/fixtures/{10g-statspack,11g-statspack,12c-awr,19c-standalone-performance,19c-rac-multi-instance,19c-no-diagnostic-pack,19c-blocking,19c-high-cpu,19c-high-io,19c-log-file-sync,23ai-modern-performance}.yaml`).
- 47 tests nuevos: AWR (9), Statspack (5), ruta estándar sin licencia (5), SQL performance (6), memoria (4), concurrencia (4), I/O (3), paralelismo (2), seguridad (8), version-support (1).
- `docs/PHASE_3_ORACLE_PERFORMANCE.md` — reporte de cierre de fase.
- 9 tools MCP nuevas en `mcp/tool-manifest.md` (`get_db_time`, `get_execution_plan`, `get_memory_status`, `get_io_waits`, `get_active_temp_usage`, `get_blocking_sessions`, `get_parallel_sessions`, `get_redo_activity`; `get_top_sql_metrics` materializada de `registered` a `active`).

### Changed

- `Q-PERF-WAIT-AWR-001`/`Q-PERF-WAIT-ASH-001` relocalizadas de `queries/` plano a `queries/performance/waits/` (mismos IDs, sin duplicar).
- `skills/performance/wait-events` reestructurado de `wait-events.md` plano a `wait-events/SKILL.md` + `manifest.yaml` (v2.0.0) — extendido con ruta dinámica sin licencia, no reconstruido.
- `config/capability-matrix.yaml`/`docs/CAPABILITY_MATRIX.md` — `Performance` `PARTIAL → SUPPORTED`, `Statspack` `FOUNDATION_ONLY → SUPPORTED` (10g–23ai); `AWR`/`ASH`/`ADDM` sin cambio (`LICENSE_DEPENDENT`, no es limitación del e-stack).
- `workflows/analyze.md` extendido con mapeo explícito `performance`/`sql`/`memory`/`io`/`waits` → `oracle-performance-analyst`, sin slash commands nuevos.
- `workflows/awr.md` — gate de versión actualizado (Statspack `FOUNDATION_ONLY → SUPPORTED`).
- `policies/licensing-awareness-policy.md`, `queries/REGISTRY.md` — referencias de ruta actualizadas tras la relocalización de `wait-events`.

### Known limitations

Ver `docs/PHASE_3_ORACLE_PERFORMANCE.md#known-limitations`. En resumen: parser local de AWR HTML/texto externo documentado pero no implementado (evidencia proviene de queries certificadas contra el ambiente vivo, no de parsear un archivo); Statspack cubre sólo wait events (Load Profile/SQL statistics vía Statspack quedan para `/change query` futuro); `V$PQ_SYSSTAT` agregado no materializado; ADDM se interpreta sólo cuando el DBA provee su output, nunca generado por el e-stack.

## [0.1.0] — 2026-09-02 — Fase 1: Foundation

### Added

- Arquitectura, planos del sistema y decisiones de diseño (`ARCHITECTURE.md`).
- Modelo de seguridad, amenazas y controles (`SECURITY.md`).
- Modelo de evolución gobernada `/change` (`EVOLUTION.md`).
- Modelo de distribución y bootstrap (`DISTRIBUTION.md`).
- Agent Contract, Skill Contract, Workflow Contract y Query Contract definitivos (`docs/CONTRACTS.md`).
- Registro completo de 18 agentes obligatorios con manifests conforme al Agent Contract (`agents/`).
- Registro completo del catálogo de skills por dominio (`skills/REGISTRY.md`) con materialización representativa por dominio.
- Catálogo certificado inicial de queries/tools semánticas read-only, extendido más allá de las 14 nombradas explícitamente para cubrir RMAN/backup, security posture y capacity trending (`queries/`).
- Diseño del MCP Diagnostic Gateway local y su tool manifest (`mcp/`).
- Política de sanitización y minimización de datos (`sanitizers/`).
- Políticas de seguridad, identidad, operaciones prohibidas, rate limiting, licensing y retención de evidencia (`policies/`).
- Modelo de evidencia (`raw/sanitized/derived`) y de análisis (`analysis/ANA-*`) con trazabilidad EVD→FND→REC→CHG.
- Modelo de documentación Markdown-first con entregables binarios bajo demanda (`docs/CONTRACTS.md`, `templates/`).
- 13 slash commands implementados en `.claude/commands/`, cada uno resolviendo a un Workflow Contract en `workflows/`.
- Taxonomía inicial de `knowledge/errors/` (ORA/TNS/RMAN/CRS) con entradas representativas validadas.
- Suite de tests de Fase 1: prohibición de escritura, prohibición de shell arbitrario, bloqueo de application data, detección de secretos, trazabilidad de evidencia, activación mínima de agentes, tests adversariales/prompt-injection (`tests/`).
- Scripts de bootstrap de estación de trabajo (`scripts/`).

### Known limitations

Ver reporte de cierre de Fase 1. En resumen: el Gateway MCP, los collectors y los generadores de documentos binarios son contratos/diseño, no runtime ejecutable; eso corresponde a Fases 2–9.

## [0.1.0-foundation] — 2026-09-02 — Foundation Hardening

Pass de endurecimiento sobre el mismo baseline de Fase 1 (no avanza a Fase 2). Ver reporte de cierre "FOUNDATION HARDENING RESULT".

### Added

- **Query Contract v2** (`docs/CONTRACTS.md`, `queries/_QUERY_CONTRACT_TEMPLATE.md`): `container_scope`, `database_role_scope`, `risk_class` (separado de `cost_class`), `cost_class`, `max_output_bytes`, `sanitization_required`, `license_requirements`, `execution_mode: READ_ONLY`.
- `policies/query-cost-policy.md` — clasificación LOW/MEDIUM/HIGH/BLOCKED, distinta de `risk_class`.
- `policies/capability-degradation-policy.md` — modelo formal de 8 estados (`SUPPORTED…ENVIRONMENT_UNKNOWN`) con `reason/impact/alternative/required_action`.
- `policies/version-awareness-policy.md` — representación normalizada de versión (`major/minor/release/ru/raw`) y degradación explícita por versión/arquitectura.
- `docs/CAPABILITY_MATRIX.md` + `config/capability-matrix.yaml` — cobertura por 17 dominios × 8 versiones Oracle.
- `skills/core/version-awareness.md` — materializado (`registered → active`).
- Bloque `gates:` (version/architecture/environment/license/privilege/security/cost/evidence) en el Workflow Contract y en los 13 workflows activos.
- Pipeline `DISCOVERY → CAPABILITY FILTER → AGENT FILTER → SKILL FILTER → CONTEXT PACKAGE` y métricas `agents_skipped_by_capability`/`skills_skipped_by_version`/`skills_skipped_by_license`/`queries_skipped_by_cost`/`tokens_avoided` en `docs/CONTRACTS.md` y `agents/oracle-operations-orchestrator.md`.
- 28 tests nuevos (IDs canónicos, Query Contract v2, cost class, los 8 estados de capability, gates de version/license/workflow, schema y consistencia de la Capability Matrix) — ver `tests/README.md`.

### Changed (breaking)

- **`skill_id` es siempre domain-qualified** (`dominio/skill`). `skills/REGISTRY.md` reescrito con `skill_id` explícito por fila; nombres cortos (`temp`, `undo`, `sga`, `pga`, `services`, `memory`, `io`) dejan de ser identificadores válidos — sólo `display_name`.
- `agents/os-platform-analyst.md` — `Allowed skills` corregido de `os/<skill>` a `os/<platform>/<skill>` para coincidir con el `skill_id` canónico real.
- `queries/REGISTRY.md`, `queries/_QUERY_CONTRACT_TEMPLATE.md` y las 3 queries materializadas migradas a Query Contract v2 (`objects_queried` → `objects_accessed`, `versions` → `supported_oracle_versions`, `platform` → `supported_os`, `architecture` → `supported_architectures`, `risk` → `risk_class` + `cost_class` nuevo).
- `policies/rate-limiting-policy.md` — la clasificación de costo se movió a `policies/query-cost-policy.md`; esta política mantiene sólo los límites por defecto.
- `policies/licensing-awareness-policy.md` — agregada la secuencia de gate explícita y el estado formal `LICENSE_RESTRICTED`.
- `EVOLUTION.md` — nueva sección 13 (`/change compatibility` — validaciones obligatorias); `GAP ANALYSIS`/`IMPACT ANALYSIS`/`TEST` amplían su alcance.
- `tests/test_application_data_blocked.sh`, `tests/test_version_awareness.sh`, `tests/test_query_limits.sh` actualizados a los nuevos nombres de campo.

### Known limitations

Las mismas de Fase 1 (Gateway MCP/collectors/generadores de documentos son contrato, no runtime). Adicional: `test_no_ambiguous_skill_references.sh` es una heurística de grep sobre backticks, no un parser real de Markdown — puede tener falsos negativos ante formatos de referencia no anticipados; se refuerza en Fase 2+ si aparecen casos reales.

## [0.2.0-oracle-core] — 2026-09-03 — Oracle Core Compatibility Hardening

Pasada de endurecimiento sobre `v0.2.0-oracle-core` (branch `phase/2-oracle-core`), previa a aprobar ese baseline — NO una reconstrucción de Fase 2. Ver `docs/PHASE_2_COMPATIBILITY_HARDENING.md` para el reporte de cierre completo.

### Added

- **Query Variant model** (`docs/QUERY_VARIANTS.md`) — separa logical query de physical SQL variant; Query Variant Resolver documentado (Target Profile → variante compatible → SQL certificado); nunca "closest version", nunca fallback silencioso.
- `compatibility/oracle-dictionary/views.yaml` — capa mínima de disponibilidad de vistas/columnas por versión Oracle, usada por el SQL Static Validator.
- `config/query-compatibility-matrix.yaml` — fuente estructurada por logical query (variantes, rango, vistas requeridas, `validation_status`).
- 28 tests nuevos: SQL Static Validator, contrato de variantes (7), Resolver por versión (7 + no-match), regresión específica Identity/RAC/ASM/TEMP/CDB/PDB (10), documentación-vs-realidad, fixture-resolution.
- `compatibility_schema` (`available_views`/`available_columns`) en las 9 fixtures existentes.

### Changed

- `Q-DISC-IDENTITY-001` (v3.0.0), `Q-DISC-RAC-001` (v2.0.0), `Q-ORA-INSTANCE-STATE-001` (v2.0.0), `Q-DBA-TBS-USAGE-001` (v2.0.0) — divididas en variantes reales; ya no declaran soporte de versión sin SQL validado para ese rango.
- `Q-DISC-ASM-001` (v2.0.0) — variante `routine_stat` (`V$ASM_DISKGROUP_STAT`, `cost_class: LOW`, default) separada de `detailed_diskgroup` (`V$ASM_DISKGROUP`, `cost_class: MEDIUM`, on-demand only).
- `Q-ORA-JOBS-SUMMARY-001` + `skills/oracle/jobs/SKILL.md` (v1.1.0) — alcance acotado a `DBMS_SCHEDULER`; gap `DBA_JOBS` legacy documentado `PARTIALLY_SUPPORTED`/`PLANNED`, no un SELECT ficticio.
- `Q-ORA-ARCHIVE-001`, `Q-ORA-CONTROLFILE-001`, `Q-ORA-DB-STATE-001`, `Q-ORA-REDO-001`, `Q-ORA-REDO-SWITCH-FREQ-001`, `Q-PERF-WAIT-AWR-001`, `Q-PERF-WAIT-ASH-001` — `container_scope: CDB_ROOT → ANY_CONTAINER` (CDB_ROOT es exclusivo de Multitenant 12c+, inválido junto a soporte 10g/11g declarado); propagado a `queries/REGISTRY.md`.
- `docs/CONTRACTS.md` — campo opcional `open_mode_scope` en el Query Contract.
- `docs/ORACLE_READONLY_PRIVILEGES.md` — mapping `query_variant → required object privilege`.
- `mcp/tool-manifest.md` — sección "MCP Query Certification" (sólo `CERTIFIED` por target, nunca `NOT_CERTIFIED`/`PARTIAL sin variant`/`UNKNOWN`).
- `EVOLUTION.md` — checklist obligatorio de `/change compatibility` extendido (dictionary delta + variants + matrix + fixtures + tests + skills + docs).
- `config/capability-matrix.yaml` — nota de `oracle-core` extendida (validación real vía Resolver, gap `DBA_JOBS` documentado).

### Fixed

- `tests/test_non_cdb_pdb_unsupported.sh` (Foundation Hardening) — su aserción de que existe una query materializada `container_scope: CDB_ROOT` quedó invalidada por la corrección de arriba; ajustada para validar la existencia del valor de enum en el contrato, no un uso concreto.
- 6 tests de extracción de bloque SQL por variante (`test_identity_*`/`test_rac_*`) tenían un bug de coincidencia de patrón `awk` que capturaba el bloque de metadata del frontmatter en vez del heading real del body.

## [0.2.0-oracle-core] — 2026-09-03 — Fase 2: Oracle Core

Primera capa funcional Oracle del e-stack, sobre baseline `v0.1.0-foundation`. Ver `docs/PHASE_2_ORACLE_CORE.md` para el reporte de cierre completo.

### Added

- **Target Profile** (`docs/TARGET_PROFILE.md`) — schema estructurado de identidad de ambiente (versión normalizada, arquitectura, rol, container, capabilities), publicado una vez por análisis y reutilizado por todo el pipeline.
- `agents/oracle-discovery-analyst/AGENT.md` (`v2.0.0`) — Discovery Sequence de 11 pasos, detección por dimensión, Discovery Cache diferenciado por volatilidad.
- `agents/oracle-dba-analyst/AGENT.md` (`v2.0.0`) — 18 áreas Oracle Core, DBA Command Generation formalizado.
- 18 skills `oracle/*` completamente materializadas (`SKILL.md` + `manifest.yaml`), reemplazando el único ejemplo representativo de Fase 1.
- ~20 queries nuevas `Q-ORA-*` (Query Contract v2) bajo `queries/oracle/<categoría>/`, más 3 queries de discovery/tablespaces previamente sólo-registro ahora materializadas.
- `policies/discovery-cache-policy.md` — TTL diferenciado por volatilidad de campo.
- `docs/ORACLE_READONLY_PRIVILEGES.md` — propuesta de `ESTACK_DIAGNOSTIC_ROLE` para Oracle Core (revisión humana, nunca ejecutado).
- 9 fixtures (`tests/fixtures/*.yaml`) para 10g/11g/12c/19c/21c/23ai × standalone/RAC/CDB/standby.
- 40 tests nuevos: 7 de detección por versión, 18 de skill Oracle Core, 12 de seguridad, 3 de compatibilidad de query.
- 15 nuevas tools MCP semánticas en `mcp/tool-manifest.md` (`get_database_state`, `get_controlfile_metadata`, etc.).

### Changed

- `agents/oracle-discovery-analyst.md` y `agents/oracle-dba-analyst.md` → reestructurados a `agents/<id>/AGENT.md` (extensión aditiva; el resto de agentes permanece plano).
- `skills/oracle/tablespaces.md` → `skills/oracle/tablespaces/SKILL.md` + `manifest.yaml`, extendido de v1.0.0 a v2.0.0.
- `config/capability-matrix.yaml` / `docs/CAPABILITY_MATRIX.md`: fila `oracle-core` de `PARTIAL` a `SUPPORTED` en las 8 columnas de versión.
- `workflows/healthcheck.md` → `v2.0.0`, cobertura ampliada a las 18 áreas Oracle Core.
- `skills/core/context-discovery.md` → `v1.1.0`, nota de supersesión de nomenclatura por el Target Profile (sin romper Foundation).
- Tests de Foundation/Hardening que escaneaban `queries/*.md` de forma plana actualizados para recorrer `queries/oracle/**` recursivamente.

### Known limitations

Ver `docs/PHASE_2_ORACLE_CORE.md#known-limitations`. En resumen: Gateway MCP/collectors/generadores de documentos siguen siendo contrato, no runtime; multi-PDB individual no iterado automáticamente; RAC One Node no confirmable sin query adicional; tests estáticos/basados en fixtures, no contra ambiente real.
