$report = @()
$report += "=== System Health Report: $(Get-Date) ==="
$report += "`n--- Top 5 Processes (RAM) ---"
$report += (Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 Name, Id, @{Name="RAM_MB";Expression={[math]::Round($_.WorkingSet64/1MB,2)}} | Out-String)

$report += "--- Critical Services (Spooler, wuauserv) ---"
$report += (Get-Service -Name Spooler, wuauserv -ErrorAction SilentlyContinue | Format-Table Name, Status, StartType -AutoSize | Out-String)

$report += "--- Last 5 System Events ---"
$report += (Get-WinEvent -LogName System -MaxEvents 5 | Select-Object TimeCreated, Id, LevelDisplayName, Message | Out-String)

$reportPath = "$PSScriptRoot\health_report.txt"
$report | Out-File -FilePath $reportPath -Encoding utf8
Write-Host "Report saved to $reportPath" -ForegroundColor Green
