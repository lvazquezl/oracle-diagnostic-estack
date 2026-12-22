# Lote E: alert log, listener y SO — primero SQL, después el script de SO

`/change query|security|compatibility|skill|workflow|documentation` — `CHG-ESTACK-E-OS-ALERT-LISTENER-001`. Rama `change/e-os-alert-listener` sobre `main` (`1cdbfb7`).

Origen: el plan de lotes acordado con el DBA (E: adaptadores para alert log, listener y SO). En la cobertura del lote D, en el lab, quedaban así:
- `OS` estaba `NOT_ASSESSED`;
- D4 (CPU del host), H3 (alert log) y NET3 (listener) dependían de adaptadores `CONTRACT_ONLY` que nunca corren.

Decisión del DBA (2026-11-17): **primero SQL; si el ambiente no tiene lo necesario, pedir la ejecución manual de scripts de SO.** El stack no abre ningún acceso nuevo al host: no hay SSH, WinRM ni agente.

## Qué cambia

**Por SQL, con el usuario de diagnóstico de siempre** (4 queries certificadas y collectors generados por la fábrica, lote E):

| Collector | Vista | Versiones | Qué sale de la base |
|---|---|---|---|
| `Q-ORA-ALERTLOG-SUMMARY-001` | `V$DIAG_ALERT_EXT` (`rdbms`) | 12.2+ | por código `ORA-`: ocurrencias en 24 h y 7 días, horas desde la última; fila `ALL` con el volumen |
| `Q-NET-LISTENER-LOG-SUMMARY-001` | `V$DIAG_ALERT_EXT` (`tnslsnr`) | 12.2+ | lo mismo con códigos `TNS-` |
| `Q-NET-LISTENER-NETWORK-001` | `V$LISTENER_NETWORK` | 11.2+ | entradas por tipo (local, remoto, servicio) y protocolo (`TCP`, `TCPS`, `IPC`) |
| `Q-OS-OSSTAT-001` | `V$OSSTAT` | 10g+ | lista cerrada: CPUs, memoria física y libre, swap libre, carga, tiempos de CPU y paginación acumulados |

Nunca salen de la base el texto del mensaje, las direcciones, los puertos, los hosts ni los nombres de servicio. La base extrae el código con `REGEXP_SUBSTR` y lo clasifica con `CASE`. `error_code` se agrega a `ORACLE_TERM_FIELDS`.

**La fila `ALL` evita el error de leer cero filas** (lección del lote D). Si vale 0, el log no se ve por SQL, y nunca significa "sin errores". El caso típico es el listener de Grid Infrastructure, cuyo ADR está fuera del `diagnostic_dest` de la instancia. El evaluador recibe ese caso como `NOT_VISIBLE`.

### Scripts de SO

Cuando SQL no alcanza, el orquestador pide al DBA un script certificado (ruta humana, igual que [HUMAN_EVIDENCE.md](HUMAN_EVIDENCE.md)). SQL no alcanza en estos casos:
- versión anterior a 12.2;
- falta el privilegio;
- la fila `ALL` vale 0;
- el dato solo existe en el SO.

| Collector | Linux | Windows | Corre como |
|---|---|---|---|
| `os.get_process_limits` | `Max processes` efectivo del `ora_pmon_` más antiguo y su uso; si es ilimitado, `pids.max` del cgroup | no aplica (hilos de `oracle.exe`) | dueño del software Oracle |
| `os.get_oracle_process_summary` | procesos del dueño de `pmon`; `ORA-27300/27301/27302` en las últimas 20000 líneas del alert log | hilos de `oracle.exe`; los mismos códigos | dueño del software Oracle / lector del alert log |
| `os.get_alert_log_error_summary` | conteo por código `ORA-` en las últimas 50000 líneas y fila `ALL` (respaldo de 11g y 12.1) | ídem | ídem |
| `os.get_memory_summary` | `/proc/meminfo` y THP | CIM: memoria y archivo de paginación | cualquier usuario |
| `os.get_time_sync_status` | demonio (`pgrep`), `timedatectl show`, offset de `chronyc -n tracking` | servicio W32Time y leap indicator de `w32tm /query /status` | cualquier usuario |
| `os.get_listener_status` | `lsnrctl status`: responde, servicios, endpoints, endpoints `TCPS` | ídem | dueño del listener (Grid si corre desde Grid) |

Reglas:
- **Solo scripts del repositorio.** Viven en `collectors/os_scripts/<plataforma>/` y su SHA-256 está en `config/os-scripts.json`, con CRLF normalizado a LF. `python -m human_evidence.os_scripts --check` detecta deriva. El agente nunca escribe shell.
- **Guard estático de solo lectura** (`human_evidence/os_scripts.py`):
  - allowlist de comandos y cmdlets;
  - `lsnrctl`, `timedatectl`, `chronyc` y `w32tm` solo con sus argumentos certificados;
  - sin redirección a archivos (solo `2>&1` y `/dev/null`), sin `sed -i`, sin `system()` en awk, sin backticks, sin `&` ni `Invoke-Expression`, sin .NET de E/S o red;
  - tamaño máximo de 8000 bytes.
- **El paquete no ejecuta nada.** No abre procesos ni red: quien corre el script es el DBA.
- **`request --os-collector`** copia el script tal cual, con su hash, y dice con qué usuario correrlo (nunca root) y el comando.
- **`ingest` sanea en local contra el spec `semantic_os` del catálogo:**
  - descarta columnas fuera del spec;
  - descarta todo valor fuera de forma o rango (`VALUES_DROPPED`);
  - declara los campos que no llegaron (`FIELDS_NOT_REPORTED`);
  - acepta el UTF-16 que escribe `>` en Windows PowerShell 5.1.

  El resultado es `HUMAN_REPORTED` con techo `PROBABLE_CAUSE`.
- **Los collectors `os.*` siguen `os_readonly: CONTRACT_ONLY`:** el gateway nunca los ejecuta en un target real.

### Cobertura (modelo de D)

- **Estados nuevos de collector:**
  - `HUMAN_REPORTED`: cuenta como obtenido; el ítem lo marca en `human_reported`.
  - `NOT_VISIBLE`: no cuenta como obtenido.
- **`manual_fallback` en los ítems:** cuando un ítem queda `MISSING`, el resultado incluye `manual_request` con el collector y las plataformas.
- **Ítems:**
  - D4 ← `Q-OS-OSSTAT-001`.
  - H3 ← alert log por SQL, con respaldo de script.
  - W6 (nuevo): errores ORA- recientes.
  - NET3: registro en los listeners.
  - NET5 (nuevo): estado del listener, solo por script.
  - NET6 (nuevo): errores TNS; es un `gap` si el ADR no es visible.
  - OS1–OS4 con script.
  - OS3: memoria y swap.
  - OS5 (nuevo): HugePages y THP, solo por script.
- **Totales:** 131 ítems.

### Skills, workflow y orquestador

- `oracle/diagnostics` 1.1.0, `network/listeners` 1.1.0, `os/memory` 2.1.0, `os/time-sync` 1.0.1, `os/hugepages` y `os/process-limits` (parche): la evidencia nueva y la ruta humana.
- `workflows/assessment.md` 1.3.0: "primero SQL, después el script de SO".
- Orquestador: cómo pedir el script.

## Decisiones de diseño

- **Sin canal nuevo al host.** SSH desde el gateway le daría al stack ejecución remota, aun con un comando forzado. Además obliga a custodiar llaves y no es portable a Windows. El script manual cumple "HUMAN EXECUTION ONLY" al pie de la letra.
- **Solo códigos y conteos.** El texto del alert log y del log del listener puede llevar SQL, objetos, rutas, IPs y usuarios. El código `ORA-`/`TNS-` es vocabulario de Oracle.
- **El script calcula en el host.** Entrega porcentajes y conteos, nunca la salida cruda de `ps`, `lsnrctl` o `/proc`.
- **Windows sin validar en lab.** Los 5 scripts de Windows están `STATIC_VALIDATED`: guard y revisión, sin ejecución en esta Mac, que no tiene PowerShell, ni en un host Windows. Su evidencia lo declara en `validation_status`.
- **Las sondas del diccionario cambian.** `V$DIAG_ALERT_EXT`, `V$LISTENER_NETWORK` y `V$OSSTAT` entran a `views.yaml`, se regeneran `Q-DICT-VERIFY-001..006` y se retiran sus validaciones en campo hasta revalidarlas en el lab.

## Pruebas

| Fase | Resultado |
|---|---|
| TEST | P21 (`tests/test_os_human_scripts.sh`) 11/11:<br>• el SQL nunca selecciona texto ni direcciones;<br>• `UNSUPPORTED` fuera de rango;<br>• registro y guard;<br>• encabezados iguales al spec;<br>• solicitud;<br>• ingesta con forma, rango y UTF-16;<br>• rutas cruzadas rechazadas;<br>• los scripts de Linux con `/proc`, `ORACLE_BASE`, `pgrep`, `ps` y `lsnrctl` sintéticos, incluido "no visible".<br>P20 14/14 (`HUMAN_REPORTED`, `NOT_VISIBLE`, `manual_request`, cargador). P17 y P18 en verde |
| SECURITY | El guard rechaza 39 mutaciones en las pruebas: 20 de shell, 18 de PowerShell y un script demasiado grande |
| LAB | `lab-ol8-19c` (ver abajo): 113 collectors por SQL, 112 `OK` y 1 `DEGRADED` conocido; 10 validaciones en campo nuevas. Los 6 scripts de Linux, corridos por el DBA e ingeridos sin valores descartados, quedan `LAB_VALIDATED` |
| REGRESSION | 977/977 en macOS con bash 5.3 sobre `cb92652`, después de las correcciones del lab. La primera corrida (974/977) detectó que el registro de readiness compara `privileges_required` literalmente; se corrigió en `cb92652` |
| HUMAN REVIEW | Aprobado: `AUTH-E-OS-ALERT-LISTENER-001`, revisor `REV-DBAMANAGER`, `2026-12-22T20:11:22Z`, contra el digest `504ee1a4…ce473b21ab3` (`STRUCTURAL_ONLY_IDENTITY_NOT_VERIFIED`), incluido el grant explícito sobre `V_$DIAG_ALERT_EXT`. PROMOTE: pendiente (push, PR y merge, acciones humanas) |

## Validación en el lab

`lab-ol8-19c`, contexto `LAB-OL8-19C-CDBROOT-ASM` (19.32, `CDB$ROOT`, ASM), 2026-11-17 y 2026-12-22, con la cuenta de diagnóstico `C##ESTACK_DIAG`. Todas las respuestas son `REAL` y `SANITIZED`, sin valores descartados.

**Tres defectos encontrados en el lab y corregidos:**
1. **ORA-00904 `"A"."ADR_HOME"`.** En 19.32 `V$DIAG_ALERT_EXT` no expone `ADR_HOME`. Se retiró el campo `adr_homes` (`fa142f8`). Limitación declarada: si la `diagnostic_dest` aloja otras bases, sus mensajes `rdbms` podrían sumarse.
2. **ORA-00942 en las dos consultas de log.** `SELECT_CATALOG_ROLE` no cubre `V_$DIAG_ALERT_EXT` en 19.32. El DBA otorgó, como SYSDBA y por decisión propia, `GRANT SELECT ON SYS.V_$DIAG_ALERT_EXT TO C##ESTACK_DIAG CONTAINER=ALL` (2026-12-22). Las notas de las dos queries lo dicen; `privileges_required` sigue siendo `SELECT on V$DIAG_ALERT_EXT`, porque el registro de readiness lo compara literalmente. Sin ese grant, el alert log sigue por el script `os.get_alert_log_error_summary`.
3. **Cero filas en el log del listener.** Oracle no genera el total de `ROLLUP` cuando no hay filas de entrada, así que un log vacío o no visible devolvía 0 filas: justo el error que la fila `ALL` debía evitar. Ahora `ALL` sale de un agregado sin `GROUP BY` unido con `UNION ALL` a los conteos por código (`e617595`). Con log vacío, `ALL` vale 0 y `hours_since_last` queda nulo.

La autorización del lab venció el 2026-12-20 y el DBA la renovó el 2026-12-22 antes de la segunda corrida.

| Collector | Filas | Lo que confirma | Evidencia |
|---|---|---|---|
| `Q-ORA-ALERTLOG-SUMMARY-001` | 1 | `ALL`: 9 mensajes en 24 h y en 7 días, el último hace 0.1 h; ningún código `ORA-` en la ventana | `EVR-45982fe57937f86f564b54fd` / `REQ-0b1414100144` |
| `Q-NET-LISTENER-LOG-SUMMARY-001` | 1 | `ALL` en 0: el log del listener no es visible por SQL (el listener corre desde el home de Grid, con otro ADR). Es `NOT_VISIBLE`, nunca "sin errores"; NET6 queda como gap | `EVR-8263aacace43e56d4cdb4399` / `REQ-8863cb035bbc` |
| `Q-NET-LISTENER-NETWORK-001` | 2 | `LOCAL_LISTENER` por `TCP` (1) y 3 entradas `SERVICE_NAME`; sin `TCPS` ni `REMOTE_LISTENER` | `EVR-3872f1a1789c2772f12c4ce7` / `REQ-9f573d64def4` |
| `Q-OS-OSSTAT-001` | 16 | 6 CPUs y núcleos, 1 socket, ~8.6 GB de RAM, swap libre, carga 0.46, paginación acumulada. `NUM_LCPUS` y `NUM_VCPUS` no existen en este host | `EVR-ec65e78603714d89a0a13373` / `REQ-ce85db0fd2b0` |
| `Q-DICT-VERIFY-001` | 1 | `CHECKED`: todas las vistas y columnas del grupo | `EVR-c512d179bdd54686d46b72ae` / `REQ-074087911f4f` |
| `Q-DICT-VERIFY-002` | 1 | `CHECKED` | `EVR-1f2f4651d44f6b01ae0940b9` / `REQ-0e1255cf501c` |
| `Q-DICT-VERIFY-003` | 1 | `CHECKED` | `EVR-cc2d46886c6f069fb3f14809` / `REQ-8e4bd26d285e` |
| `Q-DICT-VERIFY-004` | 3 | `CHECKED`; `STATS$SYSTEM_EVENT` y `STATS$SNAPSHOT` no existen porque Statspack no está instalado (igual que antes del lote) | `EVR-a6ee3dc484e0c46bc1c7ca84` / `REQ-41edffcc769c` |
| `Q-DICT-VERIFY-005` | 1 | `CHECKED`, incluida `V$DIAG_ALERT_EXT` | `EVR-aa8099cd98d63e063a66911b` / `REQ-cb974c10982d` |
| `Q-DICT-VERIFY-006` | 1 | `CHECKED`, incluidas `V$LISTENER_NETWORK` y `V$OSSTAT` | `EVR-1ce60d87a61dd8e4661f3339` / `REQ-1020b191779f` |

**Barrido completo** (2026-12-22, `e617595`): los 113 collectors permitidos al target. 112 `OK`; `Q-ORA-OBJECTS-INVENTORY-001` sale `DEGRADED` por `ROWS_TRUNCATED_TO_LIMIT`, igual que en el lote D. Ninguno queda sin validación en campo.

### Scripts de SO en el host del lab

El DBA corrió los 6 scripts de Linux de las solicitudes del scope `SES-lab-e-001`: cinco como `oracle` y el del listener como `grid`, ninguno como root. Los hashes de las 6 solicitudes coinciden con `config/os-scripts.json`. La ingesta (`REV-DBA01`, 2026-12-22) no descartó columnas ni valores. Los 6 scripts de Linux pasan a `LAB_VALIDATED`; los de Windows siguen `STATIC_VALIDATED`.

| Collector | Evidencia | Observado (UTC) | Resultado |
|---|---|---|---|
| `os.get_alert_log_error_summary` | `EVD-HR-20261117-195238-45b28d` | — | 6726 líneas leídas, todo el alert log; 24 líneas con código: `ORA-00313` 12, `ORA-00132` 6, `ORA-15064` 3, `ORA-03113` 2, `ORA-65209` 1 |
| `os.get_memory_summary` | `EVD-HR-20261117-195238-744cbe` | 2026-12-14T19:13:32Z | 8760 MB de RAM, 23.8 % disponible; 10239 MB de swap, 16.7 % usado; HugePages 0 (páginas de 2048 KB); THP `never` |
| `os.get_time_sync_status` | `EVD-HR-20261117-195238-a5340e` | 2026-12-14T19:13:32Z | `chronyd`, sincronizado, offset 0.047 ms |
| `os.get_process_limits` | `EVD-HR-20261117-195238-d12c0b` | 2026-12-14T19:13:32Z | 0.5 % del `nproc` efectivo (`rlimit_nproc`) |
| `os.get_oracle_process_summary` | `EVD-HR-20261117-195238-fd7c36` | 2026-12-14T19:13:32Z | 78 procesos del dueño de Oracle; sin fallas de fork en el alert log |
| `os.get_listener_status` | `EVD-HR-20261117-195238-758a09` | 2026-12-22T18:27:14Z | Responde; 2 servicios, 2 endpoints, ninguno `TCPS` |

Hubo un defecto en las instrucciones, no en los scripts. El `for` entregado al DBA usaba patrones sin `.sh` (`ER-*-45b28d`), que bash deja literales, y los CSV quedaron con nombres como `ER-*-45b28d.csv`. El DBA los renombró antes de copiarlos. Las instrucciones de las próximas solicitudes nombran cada archivo completo.

### Cobertura con la evidencia del lote E

Observaciones: los 113 estados del barrido, `NOT_VISIBLE` para `Q-NET-LISTENER-LOG-SUMMARY-001` (fila `ALL` en 0), `HUMAN_REPORTED` para los 6 `os.*` y `UNSUPPORTED` para los 3 collectors que el target no permite (`Q-DG-STATS-001`, `Q-ORA-PROCESSES-SUMMARY-001`, `Q-ORA-DIAGNOSTICS-ALERTLOG-001`). Topología: CDB, ASM, sin RAC ni Data Guard, primario; Diagnostics y Tuning Pack `CONFIRMED`. Modelo `cc7a24c0e5da…`.

Resultado: 13 `COMPLETE`, 4 `COMPLETE_WITHIN_POLICY`, 9 `PARTIAL`, 2 `NOT_APPLICABLE`, ninguno `NOT_ASSESSED`. En los dominios del lote:
- **OS: de `NOT_ASSESSED` a `COMPLETE`.** OS1–OS5 se obtienen por los scripts; OS2 y OS3 también por SQL (`Q-ORA-ALERTLOG-SUMMARY-001` y `Q-OS-OSSTAT-001`).
- **D, H y W: `COMPLETE`.** D4 sale de `Q-OS-OSSTAT-001`; H3 y W6, del alert log por SQL, con el script como respaldo y corroboración.
- **NET: `PARTIAL`.** NET3 y NET5 se obtienen. Faltan NET4 (sin collector para `DBA_HOST_ACES`, fuera del alcance de E) y NET6: el log del listener de Grid no es visible por SQL y no hay script certificado para su log.

Los otros `PARTIAL` (C6, E7, F3, I4, K3, O11, P3, T3) son los mismos que dejó el lote D, fuera del alcance de E.

### Revisión de especialistas

Roles del e-stack actuados en línea, sobre evidencia saneada:
- **`oracle-dba-analyst` (alert log).**
  - SQL y script no se contradicen. El SQL ve 7 días: 9 mensajes, ninguno con código. El script no tiene ventana: lee el log completo y encuentra 24 líneas con código de otros días.
  - Sin fecha no se puede ubicar cada código. Por eso no se reportan como problema actual: `ORA-00313` (no se pudo abrir un miembro de redo), `ORA-15064` (comunicación con ASM) y `ORA-03113` pueden venir de arranques o paradas del lab. Queda como pregunta para el DBA, con confianza `POSSIBLE_CAUSE`.
  - La fila `ALL` no significa lo mismo en los dos caminos. En el SQL cuenta todos los mensajes; en el script, las líneas con código. La visibilidad del script la indica `lines_scanned` (0 = log no encontrado). La skill `oracle/diagnostics` ahora lo dice en sus reglas.
- **`os-platform-analyst` (memoria y procesos).**
  - Con 23.8 % de memoria disponible y 16.7 % de swap usado (unos 1.7 GB), el host del lab sí tiene presión de memoria. `V$OSSTAT` del 2026-12-22 muestra swap libre parecido.
  - HugePages no está configurado (0) y THP está deshabilitado (`never`, correcto para Oracle). Con un SGA chico en un lab de 8.6 GB es un hallazgo menor. En producción, la skill `os/hugepages` lo marca para revisar contra el tamaño del SGA.
  - Límites de procesos holgados (0.5 %), 78 procesos y sin fallas de fork.
- **`oracle-network-analyst` (listener).**
  - El listener por defecto responde, con 2 endpoints y ninguno `TCPS`. Coincide con `V$LISTENER_NETWORK` (registro por `TCP`, sin `TCPS`).
  - Los conteos de servicios no se comparan entre sí: `lsnrctl` cuenta servicios registrados en el listener y la vista, entradas `SERVICE_NAME` de la instancia.
- **Frescura.** Cinco scripts se observaron el 2026-12-14 y el del listener el 2026-12-22, con el reloj sincronizado. La evidencia de SO es de hace 8 días respecto del SQL: suficiente para validar el camino, no para describir el estado de hoy.
- **Confianza.** Toda la evidencia `HUMAN_REPORTED` tiene techo `PROBABLE_CAUSE`. Ningún hallazgo de este lote la supera.

