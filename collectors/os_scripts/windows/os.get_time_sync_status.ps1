# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_time_sync_status (Windows).
# Any user may run it. It checks whether the Windows Time service is running and reads the leap indicator from
# "w32tm /query /status" (a read-only query; 3 means not synchronized, in any display language). The offset is not
# read (empty). Prints one CSV row to stdout; changes nothing.
$ErrorActionPreference = 'SilentlyContinue'
$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
$svc = 'unknown'
$sync = 'UNKNOWN'
$w = Get-Service -Name W32Time
if ($w) {
    if ($w.Status -eq 'Running') {
        $svc = 'w32time'
        $first = @(w32tm /query /status) | Select-Object -First 1
        if ($first -match ':\s*(\d)\s*\(') {
            if ($Matches[1] -eq '3') { $sync = 'NO' } else { $sync = 'YES' }
        }
    } else {
        $svc = 'none'
    }
}
Write-Output 'observed_at_utc,time_sync_service,synchronized,offset_ms'
Write-Output ($now + ',' + $svc + ',' + $sync + ',')
