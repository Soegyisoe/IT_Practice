$since = (Get-Date).AddHours(-24)
$out = @()
$out += "=== Event Log Triage (Last 24h): $(Get-Date) ==="

foreach ($log in @('System', 'Application')) {
    $out += "`n--- $log (Error/Warning) ---"
    $events = Get-WinEvent -FilterHashtable @{ LogName = $log; Level = 1,2,3; StartTime = $since } -ErrorAction SilentlyContinue |
        Select-Object -First 15 TimeCreated, Id, LevelDisplayName, ProviderName
    if ($events) {
        $out += ($events | Format-Table -AutoSize | Out-String)
    } else {
        $out += "No Error/Warning events in the last 24 hours."
    }
}

$reportPath = "$PSScriptRoot\event_report.txt"
$out | Out-File -FilePath $reportPath -Encoding utf8
Write-Host "Saved to $reportPath" -ForegroundColor Green
