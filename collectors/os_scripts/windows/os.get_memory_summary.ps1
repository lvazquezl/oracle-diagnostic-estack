# CHG-ESTACK-E-OS-ALERT-LISTENER-001 — certified READ-ONLY OS script: os.get_memory_summary (Windows).
# Any user may run it. It reads Win32_OperatingSystem and Win32_PageFileUsage through CIM and prints one CSV row to
# stdout: memory and page file in MB and percent. HugePages and THP do not exist on Windows (empty / not_applicable).
# Changes nothing.
$ErrorActionPreference = 'SilentlyContinue'
$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
$os = Get-CimInstance -ClassName Win32_OperatingSystem
$pf = @(Get-CimInstance -ClassName Win32_PageFileUsage)
$memTotal = ''; $memAvail = ''; $swapTotal = ''; $swapUsed = ''
if ($os -and $os.TotalVisibleMemorySize -gt 0) {
    $memTotal = [string][math]::Floor($os.TotalVisibleMemorySize / 1024)
    $memAvail = ($os.FreePhysicalMemory * 100.0 / $os.TotalVisibleMemorySize).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture)
}
if ($pf.Count -gt 0) {
    $alloc = ($pf | Measure-Object -Property AllocatedBaseSize -Sum).Sum
    $usage = ($pf | Measure-Object -Property CurrentUsage -Sum).Sum
    $swapTotal = [string][int64]$alloc
    if ($alloc -gt 0) { $swapUsed = ($usage * 100.0 / $alloc).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) }
}
Write-Output 'observed_at_utc,mem_total_mb,mem_available_percent,swap_total_mb,swap_used_percent,hugepages_total,hugepages_free,hugepage_size_kb,thp_enabled'
Write-Output ($now + ',' + $memTotal + ',' + $memAvail + ',' + $swapTotal + ',' + $swapUsed + ',,,,not_applicable')
