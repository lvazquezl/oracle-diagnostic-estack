# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_oracle_process_summary (Windows).
# On Windows each instance is one oracle.exe process with one thread per Oracle process: oracle_process_count is the
# total number of threads of oracle.exe. Process-creation failures (ORA-27300/27301/27302) are looked up in the last
# 20000 lines of the alert log (same location rules as os.get_alert_log_error_summary). Prints one CSV row; changes
# nothing.
$ErrorActionPreference = 'SilentlyContinue'
$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
$count = ''
$p = @(Get-Process -Name oracle)
if ($p.Count -gt 0) { $count = [string](($p | ForEach-Object { $_.Threads.Count } | Measure-Object -Sum).Sum) }
$fork = ''
$sid = (@(Get-Service -Name 'OracleService*') | Select-Object -First 1).Name -replace '^OracleService', ''
$base = $env:ORACLE_BASE
if (-not $base) {
    $base = (@(Get-ItemProperty -Path 'HKLM:\SOFTWARE\ORACLE\KEY_*' -Name ORACLE_BASE) | Select-Object -First 1).ORACLE_BASE
}
if ($sid -and $base) {
    $log = @(Get-ChildItem -Path (Join-Path $base 'diag\rdbms\*\*\trace') -Filter ('alert_' + $sid + '.log') -File) | Select-Object -First 1
    if ($log) {
        if (@(Get-Content -LiteralPath $log.FullName -Tail 20000 | Select-String -Pattern 'ORA-2730[012]').Count -gt 0) { $fork = 'true' } else { $fork = 'false' }
    }
}
Write-Output 'observed_at_utc,fork_failures_observed,oracle_process_count'
Write-Output ($now + ',' + $fork + ',' + $count)
