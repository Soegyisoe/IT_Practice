$root = $PSScriptRoot

# လိုအပ်ရင် report ဖိုင်မရှိသေးတဲ့အခါ script သုံးခုကို အရင် run မယ်
if (-not (Test-Path "$root\health_report.txt")) { & "$root\health_check.ps1" | Out-Null }
if (-not (Test-Path "$root\net_report.txt"))    { & "$root\net_check.ps1" | Out-Null }
if (-not (Test-Path "$root\event_report.txt"))  { & "$root\event_check.ps1" | Out-Null }

$health = if (Test-Path "$root\health_report.txt") { Get-Content "$root\health_report.txt" -Raw } else { "health_report.txt not found." }
$net    = if (Test-Path "$root\net_report.txt")    { Get-Content "$root\net_report.txt" -Raw }    else { "net_report.txt not found." }
$event  = if (Test-Path "$root\event_report.txt")  { Get-Content "$root\event_report.txt" -Raw }  else { "event_report.txt not found." }

# Event Log ထဲက Error / Warning အရေအတွက် အမြန်ရေတွက်ခြင်း
$errCount  = ([regex]::Matches($event, '\bError\b')).Count
$warnCount = ([regex]::Matches($event, '\bWarning\b')).Count

# Network Port 443 အခြေအနေ စစ်ခြင်း
$netStatus = if ($net -match 'True') { 'OK (TCP 443 Reachable)' } else { 'Check Required' }

$summary = @"
============================================================
DAILY IT DIAGNOSTIC SUMMARY
Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Host:      $env:COMPUTERNAME
============================================================

[QUICK STATUS]
- Network / GitHub TLS : $netStatus
- Event Logs (24h)     : $errCount Error(s), $warnCount Warning(s)

------------------------------------------------------------
1. SYSTEM HEALTH
------------------------------------------------------------
$($health.Trim())

------------------------------------------------------------
2. NETWORK & FIREWALL
------------------------------------------------------------
$($net.Trim())

------------------------------------------------------------
3. EVENT LOG TRIAGE (LAST 24H)
------------------------------------------------------------
$($event.Trim())
"@

$summaryPath = "$root\daily_summary_report.txt"
$summary | Out-File -FilePath $summaryPath -Encoding utf8
Write-Host "Summary saved to $summaryPath" -ForegroundColor Green
