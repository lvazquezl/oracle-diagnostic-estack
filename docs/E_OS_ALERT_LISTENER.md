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
| `Q-ORA-ALERTLOG-SUMMARY-001` | `V$DIAG_ALERT_EXT` (`rdbms`) | 12.2+ | por código `ORA-`: ocurrencias en 24 h y 7 días, horas desde la última; fila `ALL` con el volumen; `adr_homes` |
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
| LAB | Pendiente: consultas SQL por el gateway y scripts de Linux corridos por el DBA en el host del lab |
| REGRESSION | Pendiente |
| HUMAN REVIEW | Pendiente |
