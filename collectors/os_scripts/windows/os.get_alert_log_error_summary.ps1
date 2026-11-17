# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_alert_log_error_summary (Windows).
# Fallback when the alert log cannot be read through SQL (11g, 12.1, or no access to V$DIAG_ALERT_EXT).
# Run it as a user that can read the alert log. It takes the SID of the first OracleService<SID> service and
# ORACLE_BASE from the environment or the Oracle registry keys, reads the last 50000 lines of the alert log and prints,
# as CSV on stdout, how many times each ORA- code appears plus an ALL row. Only codes and counts leave the host.
# Changes nothing.
$ErrorActionPreference = 'SilentlyContinue'
Write-Output 'error_code,occurrences,lines_scanned'
$sid = (@(Get-Service -Name 'OracleService*') | Select-Object -First 1).Name -replace '^OracleService', ''
$base = $env:ORACLE_BASE
if (-not $base) {
    $base = (@(Get-ItemProperty -Path 'HKLM:\SOFTWARE\ORACLE\KEY_*' -Name ORACLE_BASE) | Select-Object -First 1).ORACLE_BASE
}
$log = $null
if ($sid -and $base) {
    $log = @(Get-ChildItem -Path (Join-Path $base 'diag\rdbms\*\*\trace') -Filter ('alert_' + $sid + '.log') -File) | Select-Object -First 1
}
if ($log) {
    $lines = @(Get-Content -LiteralPath $log.FullName -Tail 50000)
    $hits = @($lines | Select-String -Pattern 'ORA-\d{5}' -AllMatches)
    Write-Output ('ALL,' + $hits.Count + ',' + $lines.Count)
    $hits | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value } | Group-Object | Sort-Object -Property Count -Descending |
        Select-Object -First 199 | ForEach-Object { Write-Output ($_.Name + ',' + $_.Count + ',' + $lines.Count) }
} else {
    Write-Output 'ALL,0,0'
}
