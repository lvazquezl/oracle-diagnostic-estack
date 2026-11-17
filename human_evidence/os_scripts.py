"""CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS scripts for the human route.

When SQL cannot see what an assessment needs (HugePages, process limits, time sync, the listener process, the alert
log of an 11g/12.1 database), the agent asks the DBA to run a certified OS script on the database host. Same rules as
the SQL route (docs/HUMAN_EVIDENCE.md):

  * the script comes verbatim from collectors/os_scripts/<platform>/<collector>.<ext>, hash-bound in
    config/os-scripts.json; the agent never writes shell, and nothing here runs it (no process is spawned, no network);
  * every script passes a static read-only guard (command allowlist, no writes, no redirection to files);
  * the DBA's CSV is sanitized locally against the gateway's semantic_os collector spec: unknown columns are dropped,
    every value must have the shape and range of its field, and the evidence is HUMAN_REPORTED (ceiling
    PROBABLE_CAUSE, policies/field-validation-policy.md).

Usage: python -m human_evidence.os_scripts --check | --write   (drift guard / regenerate the hashes)
Stdlib only.
"""
import argparse
import csv
import hashlib
import io
import json
import os
import re
import secrets
import sys

from mcp_gateway import catalog

from . import cli
from .classify import value_is_sensitive

ROOT = catalog.REPO_ROOT
REGISTRY = os.path.join(ROOT, "config", "os-scripts.json")
SCRIPTS_DIR = os.path.join("collectors", "os_scripts")
PLATFORMS = {"linux": ".sh", "windows": ".ps1"}
MAX_SCRIPT_BYTES = 8000
_SCRIPT_NAME = re.compile(r"^os\.[a-z_]{3,60}$")

# --- static read-only guard ------------------------------------------------------------------------------------

_SH_ALLOWED = {"set", "export", "echo", "printf", "if", "then", "else", "elif", "fi", "for", "in", "do", "done", "case",
               "esac", "break", "exit", "command", "date", "pgrep", "awk", "ps", "sed", "cat", "tail", "grep", "wc",
               "sort", "uniq", "head", "timedatectl", "chronyc", "lsnrctl"}
_SH_FIXED_ARGS = {"lsnrctl": r"lsnrctl status\b", "timedatectl": r"timedatectl show\b", "chronyc": r"chronyc -n tracking\b"}
_SH_FORBIDDEN = re.compile(r"\b(sed\s+-i|sort\s+-o|awk\s+-i)\b|\bsystem\s*\(|\bgetline\b|`")
_PS_ALLOWED = {"get-date", "get-ciminstance", "get-service", "get-process", "get-itemproperty", "get-childitem",
               "get-content", "get-command", "select-string", "select-object", "where-object", "foreach-object",
               "measure-object", "group-object", "sort-object", "join-path", "write-output"}
_PS_KEYWORDS = {"if", "elseif", "else", "foreach", "in", "continue", "break"}
_PS_EXTERNAL = {"w32tm": r"w32tm /query /status\b", "lsnrctl": r"lsnrctl status\b"}
_PS_FORBIDDEN = re.compile(r"(?i)\b(iex|invoke-expression|start-process|computername|downloadstring|webclient|encodedcommand)\b|"
                           r"\[(system\.)?(io|net|diagnostics)\.|::|\.(delete|kill|stop|write\w*)\(|[^2]>|>>")


class ScriptGuardError(RuntimeError):
    pass


def _strip_sh(text):
    """Comments out, and single-quoted strings replaced by a placeholder (they are data: awk programs, patterns)."""
    out = []
    for line in text.split("\n"):
        if line.lstrip().startswith("#"):
            continue
        out.append(line)
    code = "\n".join(out)
    quoted = re.findall(r"'[^']*'", code)
    return re.sub(r"'[^']*'", "''", code), quoted


def assert_read_only_sh(text: str) -> None:
    code, quoted = _strip_sh(text)
    for q in quoted:                                   # awk/sed programs: no shell escapes, no output to files
        if re.search(r"\bsystem\s*\(|\bgetline\b|print[f]?[^;}]*>\s*\"|\|\s*\"", q):
            raise ScriptGuardError("a quoted program can run commands or write files")
    if _SH_FORBIDDEN.search(code):
        raise ScriptGuardError("in-place edit, command substitution with backticks or awk escape")
    for m in re.finditer(r"\d*>(&?)\s*([^\s);|]+)", code):  # only 2>&1, >/dev/null, 2>/dev/null
        if (m.group(1), m.group(2)) not in (("&", "1"), ("", "/dev/null")):
            raise ScriptGuardError("redirection to a file")
    code = re.sub(r"^(\s*)[\w|*'\"\[\]!.$-]+\)", r"\1", code, flags=re.M)   # case labels are patterns, not commands
    code = re.sub(r"\b(then|do|else|elif|if)\b", r"\1;", code)                 # a keyword never hides the next command
    for m in re.finditer(r"(?:^|[|;&]|\$\(|\b(?:then|do|else|elif)\b)\s*([A-Za-z_][A-Za-z0-9_.-]*)(=?)", code, re.M):
        word, assign = m.group(1), m.group(2)
        if assign:
            continue
        if word not in _SH_ALLOWED:
            raise ScriptGuardError(f"command not in the allowlist: {word}")
    for cmd, pattern in _SH_FIXED_ARGS.items():
        for m in re.finditer(r"\b" + cmd + r"\b[^\n|)]*", code):
            if m.group(0).startswith(cmd + " ") or m.group(0) == cmd:
                if not re.match(pattern, m.group(0)) and not m.group(0).startswith(cmd + " >"):
                    raise ScriptGuardError(f"{cmd} only with its certified read-only arguments")


def assert_read_only_ps(text: str) -> None:
    code = "\n".join(l for l in text.split("\n") if not l.lstrip().startswith("#"))
    safe = re.sub(r"2>&1|\[Globalization\.CultureInfo\]::InvariantCulture|\[math\]::Floor\(", "", code)   # the only static members used
    if _PS_FORBIDDEN.search(safe):
        raise ScriptGuardError("forbidden PowerShell construct (expression invocation, remote, process, file write)")
    unquoted = re.sub(r"'[^'\n]*'|\"[^\"\n]*\"", "''", code)
    for verb_noun in re.findall(r"\b([A-Za-z]+-[A-Z][A-Za-z]+)\b", unquoted):
        if verb_noun.lower() not in _PS_ALLOWED:
            raise ScriptGuardError(f"cmdlet not in the allowlist: {verb_noun}")
    if re.search(r"&|(^|\s)\.[\\/]", re.sub(r"2>&1", "", unquoted), re.M):
        raise ScriptGuardError("call operator or script invocation")
    for word in re.findall(r"(?:^|[|;{(=]|@\()\s*([A-Za-z][\w.-]*)", unquoted, re.M):   # whatever sits in command position
        if word.lower() not in _PS_ALLOWED | _PS_KEYWORDS | set(_PS_EXTERNAL):
            raise ScriptGuardError(f"command not in the allowlist: {word}")
    for cmd, pattern in _PS_EXTERNAL.items():
        for m in re.finditer(r"(?:^|[({|;]|@\()\s*(" + cmd + r"\b[^\n|)]*)", code, re.M):
            if not re.match(pattern, m.group(1)):
                raise ScriptGuardError(f"{cmd} only with its certified read-only arguments")


def assert_read_only(text: str, platform: str) -> None:
    if len(text.encode("utf-8")) > MAX_SCRIPT_BYTES:
        raise ScriptGuardError("script too large")
    (assert_read_only_sh if platform == "linux" else assert_read_only_ps)(text)


# --- registry ----------------------------------------------------------------------------------------------------

def _normalized(path):
    with open(path, "rb") as f:
        return f.read().replace(b"\r\n", b"\n")


def script_sha256(path) -> str:
    return hashlib.sha256(_normalized(path)).hexdigest()


def load_registry(path=REGISTRY) -> dict:
    with open(path, encoding="utf-8") as f:
        reg = json.load(f)
    if reg.get("schema_version") != "1.0.0":
        raise ScriptGuardError("unsupported os-scripts registry")
    return reg


def build_registry(reg: dict) -> dict:
    """Recompute every script hash and re-run the guard; collectors must be semantic_os collectors of the catalog."""
    collectors = catalog.load_collectors()
    out = json.loads(json.dumps(reg))
    for cid, plats in out["scripts"].items():
        c = collectors.get(cid)
        if not _SCRIPT_NAME.match(cid) or c is None or c.kind != "semantic_os":
            raise ScriptGuardError(f"{cid}: not a semantic_os collector of the gateway catalog")
        for plat, entry in plats.items():
            if plat not in PLATFORMS:
                raise ScriptGuardError(f"{cid}: unknown platform {plat}")
            rel = os.path.join(SCRIPTS_DIR, plat, cid + PLATFORMS[plat]).replace(os.sep, "/")
            if entry.get("file") != rel:
                raise ScriptGuardError(f"{cid}/{plat}: file must be {rel}")
            full = os.path.join(ROOT, rel)
            assert_read_only(_normalized(full).decode("utf-8"), plat)
            header = _normalized(full).decode("utf-8")
            if not set(c.output_fields) <= set(re.findall(r"[a-z_]+", header)):
                raise ScriptGuardError(f"{cid}/{plat}: the script does not print every field of the collector")
            entry["sha256"] = script_sha256(full)
    return out


def check() -> list:
    reg = load_registry()
    problems = []
    try:
        fresh = build_registry(reg)
    except ScriptGuardError as e:
        return [str(e)]
    if fresh != reg:
        problems.append("config/os-scripts.json: stale script hashes (python -m human_evidence.os_scripts --write)")
    on_disk = {os.path.join(SCRIPTS_DIR, p, f).replace(os.sep, "/")
               for p in PLATFORMS for f in os.listdir(os.path.join(ROOT, SCRIPTS_DIR, p))}
    listed = {e["file"] for plats in reg["scripts"].values() for e in plats.values()}
    if on_disk != listed:
        problems.append("collectors/os_scripts: files not in the registry or missing: " + ", ".join(sorted(on_disk ^ listed)))
    return problems


def write() -> None:
    reg = build_registry(load_registry())
    with open(REGISTRY, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(reg, indent=1, ensure_ascii=False) + "\n")


# --- request -------------------------------------------------------------------------------------------------------

def make_request(collector_id: str, platform: str, target_alias: str, scope: str) -> dict:
    if not cli._ALIAS_RE.match(target_alias or "") or not cli._SCOPE_RE.match(scope or ""):
        raise cli.HumanEvidenceError("invalid target alias or scope")
    reg = load_registry()
    entry = reg["scripts"].get(collector_id, {}).get(platform)
    if entry is None:
        na = reg.get("not_applicable", {}).get(collector_id, {}).get(platform)
        raise cli.HumanEvidenceError("no certified script for this collector and platform" + (f" ({na})" if na else ""))
    full = os.path.join(ROOT, entry["file"])
    if script_sha256(full) != entry["sha256"]:
        raise cli.HumanEvidenceError("the certified script changed since its registration")
    text = _normalized(full).decode("utf-8")
    try:
        assert_read_only(text, platform)
    except ScriptGuardError as e:
        raise cli.HumanEvidenceError(f"script refused by the read-only guard: {e}")
    now = cli._now()
    req_id = f"ER-{now:%Y%m%d-%H%M%S}-{secrets.token_hex(3)}"
    ext = PLATFORMS[platform]
    csv_file = os.path.join(cli.EVIDENCE, "inbox", req_id + ".csv")
    run = (f"bash {req_id}{ext} > {req_id}.csv" if platform == "linux"
           else f"powershell -NoProfile -ExecutionPolicy Bypass -File {req_id}{ext} > {req_id}.csv")
    doc = {"schema_version": "1.0.0", "request_id": req_id, "kind": "os_script",
           "created_at_utc": now.isoformat().replace("+00:00", "Z"), "scope": scope, "target_alias": target_alias,
           "collector_id": collector_id, "platform": platform, "script_sha256": entry["sha256"],
           "run_as": entry.get("run_as"), "run_command": run, "csv_file": csv_file}
    cli._write_private(os.path.join(cli.REQUESTS, req_id + ".json"), json.dumps(doc, indent=2) + "\n")
    cli._write_private(os.path.join(cli.REQUESTS, req_id + ext), text)
    return doc


# --- ingest --------------------------------------------------------------------------------------------------------

_TS = re.compile(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$")
_CODE = re.compile(r"^(ALL|ORA-\d{5}|TNS-\d{5})$")
_INT = re.compile(r"^[+-]?\d{1,15}$")
_NUM = re.compile(r"^[+-]?\d{1,15}(\.\d{1,6})?$")


def _value(f: dict, raw: str):
    """The typed value, or None when it does not have the exact shape and range of its field (then it is dropped)."""
    t = f["type"]
    if t == "timestamp_utc":
        return raw if _TS.match(raw) else None
    if t == "boolean":
        return {"true": True, "false": False}.get(raw)
    if t == "enum":
        return raw if raw in f.get("values", []) else None
    if t == "oracle_term":
        return raw if _CODE.match(raw) else None
    if t in ("integer", "number"):
        if not (_INT if t == "integer" else _NUM).match(raw):
            return None
        v = int(raw) if _INT.match(raw) else float(raw)
        return v if f.get("min", v) <= v <= f.get("max", v) else None
    return None                                         # identifiers and free text are never accepted from a script


def _read_csv(path: str) -> str:
    if not os.path.isfile(path) or os.path.getsize(path) > cli.MAX_FILE_BYTES:
        raise cli.HumanEvidenceError("CSV missing or too large")
    data = open(path, "rb").read()
    if data.startswith(b"\xff\xfe") or data.startswith(b"\xfe\xff"):    # Windows PowerShell 5.1 '>' writes UTF-16
        return data.decode("utf-16", errors="replace")
    return data.decode("utf-8-sig", errors="replace")


def ingest(request_id: str, csv_path: str, reporter: str) -> dict:
    if not cli._REQ_ID.match(request_id or "") or not cli._REPORTER_RE.match(reporter or ""):
        raise cli.HumanEvidenceError("invalid request id or reporter id")
    req_path = os.path.join(cli.REQUESTS, request_id + ".json")
    if not os.path.exists(req_path):
        raise cli.HumanEvidenceError("unknown request")
    req = json.load(open(req_path, encoding="utf-8"))
    if req.get("kind") != "os_script":
        raise cli.HumanEvidenceError("not an OS script request")
    entry = load_registry()["scripts"].get(req["collector_id"], {}).get(req["platform"])
    if entry is None or entry["sha256"] != req["script_sha256"] or script_sha256(os.path.join(ROOT, entry["file"])) != req["script_sha256"]:
        raise cli.HumanEvidenceError("certified script changed since the request: issue a new request")
    col = catalog.load_collectors().get(req["collector_id"])
    if col is None or col.kind != "semantic_os":
        raise cli.HumanEvidenceError("the collector is no longer in the gateway catalog")
    spec = col.output_fields
    rows = [r for r in csv.reader(io.StringIO(_read_csv(csv_path))) if any(c.strip() for c in r)]
    if not rows:
        raise cli.HumanEvidenceError("empty CSV (no header)")
    header = [h.strip().lower() for h in rows[0]]
    if len(set(header)) != len(header) or not all(re.match(r"^[a-z0-9_]{1,64}$", h) for h in header):
        raise cli.HumanEvidenceError("unexpected CSV header")
    body, limitations = rows[1:], []
    if any(len(r) != len(header) for r in body):
        raise cli.HumanEvidenceError("ragged CSV rows")
    if len(body) > col.row_limit:
        body = body[:col.row_limit]
        limitations.append("ROWS_TRUNCATED_TO_LIMIT")
    cols = [{"name": h, "policy": spec[h]["policy"], "reason": "collector_spec"} if h in spec
            else {"name": h, "policy": "DROP", "reason": "not_in_collector_spec"} for h in header]
    out_rows, dropped = [], 0
    for r in body:
        o = {}
        for h, raw in zip(header, r):
            raw = raw.strip()
            if h not in spec or raw == "":
                continue
            v = _value(spec[h], raw)
            if v is None or value_is_sensitive(raw):
                dropped += 1
                continue
            o[h] = v
        out_rows.append(o)
    missing = sorted(set(spec) - set(header))
    if missing:
        limitations.append("FIELDS_NOT_REPORTED:" + ",".join(missing))
    if dropped:
        limitations.append(f"VALUES_DROPPED:{dropped}")
    if any(c["policy"] == "DROP" for c in cols):
        limitations.append("COLUMNS_DROPPED:" + ",".join(c["name"] for c in cols if c["policy"] == "DROP"))
    evd = "EVD-HR-" + request_id[3:]
    doc = {"schema_version": "1.0.0", "evidence_id": evd,
           "provenance": {"kind": "HUMAN_REPORTED", "real_observation": True, "observed_by_estack": False,
                          "reporter_id": reporter, "reported_at_utc": cli._now().isoformat().replace("+00:00", "Z"),
                          "request_id": request_id, "scope": req["scope"], "target_alias": req["target_alias"],
                          "collector_id": req["collector_id"], "platform": req["platform"],
                          "script_sha256": req["script_sha256"]},
           "validation_level": "HUMAN_REPORTED", "confidence_ceiling": "PROBABLE_CAUSE",
           "columns": cols, "rows": out_rows, "row_count": len(out_rows), "limitations": limitations}
    if value_is_sensitive(json.dumps(out_rows, ensure_ascii=False, sort_keys=True)):
        raise cli.HumanEvidenceError("sanitized output still contains a secret-shaped value")
    cli._write_private(os.path.join(cli.SANITIZED, evd + ".json"), json.dumps(doc, indent=2, ensure_ascii=False) + "\n")
    return doc


def main(argv=None):
    ap = argparse.ArgumentParser(prog="python -m human_evidence.os_scripts")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--check", action="store_true")
    g.add_argument("--write", action="store_true")
    a = ap.parse_args(argv)
    if a.write:
        write()
        print("config/os-scripts.json written")
        return 0
    problems = check()
    for p in problems:
        print("[FAIL] " + p)
    if not problems:
        print("[PASS] os scripts registry matches the certified scripts")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
