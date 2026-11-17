# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_listener_status (Windows).
# Run it as a user allowed to query the listener, with lsnrctl of the listener's home in PATH. It runs only
# "lsnrctl status" for the default listener and prints one CSV row to stdout: whether it answers, how many services and
# endpoints it has and how many endpoints use TCPS. Addresses, ports, hosts and names are counted, never printed.
# Changes nothing.
$ErrorActionPreference = 'SilentlyContinue'
$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
$up = 'UNKNOWN'; $services = ''; $endpoints = ''; $tcps = ''
if (Get-Command -Name lsnrctl -CommandType Application) {
    $out = @(lsnrctl status 2>&1 | ForEach-Object { [string]$_ })
    if ($out | Where-Object { $_ -match '^STATUS of the LISTENER' }) {
        $up = 'YES'
        $services = [string]@($out | Where-Object { $_ -match '^Service "' }).Count
        $in = $false; $eps = @()
        foreach ($line in $out) {
            if ($line -match '^Listening Endpoints Summary') { $in = $true; continue }
            if ($line -match '^(Services Summary|The listener supports)') { $in = $false }
            if ($in) { $eps += $line }
        }
        $endpoints = [string]@($eps | Where-Object { $_ -match '\(PROTOCOL=' }).Count
        $tcps = [string]@($eps | Where-Object { $_ -match '\(PROTOCOL=tcps\)' }).Count
    } elseif ($out | Where-Object { $_ -match 'TNS-1254[1-2]|TNS-12560|TNS-00511' }) {
        $up = 'NO'
    }
}
Write-Output 'observed_at_utc,listener_up,services_registered,endpoints,tcps_endpoints'
Write-Output ($now + ',' + $up + ',' + $services + ',' + $endpoints + ',' + $tcps)
