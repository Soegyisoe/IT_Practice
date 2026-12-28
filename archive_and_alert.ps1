$root = $PSScriptRoot
$summaryFile = "$root\daily_summary_report.txt"
$archiveDir  = "$root\archive"

# 1. Summary ဖိုင် ရှိမရှိ စစ်ပါ
if (-not (Test-Path $summaryFile)) {
    Write-Host "[WARN] daily_summary_report.txt not found. Run summary_check.ps1 first." -ForegroundColor Yellow
    exit 1
}

# 2. Alert Check (Error သို့မဟုတ် Network Check Required စစ်ခြင်း)
$content = Get-Content $summaryFile -Raw
$hasError = $content -match '([1-9]\d*) Error\(s\)'
$hasNetIssue = $content -match 'Check Required'

if ($hasError -or $hasNetIssue) {
    Write-Host "[ALERT] Action required! Check daily_summary_report.txt:" -ForegroundColor Red
    if ($hasError)    { Write-Host " - Event Log Errors detected in the last 24 hours." -ForegroundColor Red }
    if ($hasNetIssue) { Write-Host " - Network / GitHub TCP 443 check failed." -ForegroundColor Red }
} else {
    Write-Host "[OK] No critical alerts found in daily summary." -ForegroundColor Green
}

# 3. Archive ဖိုဒါ ဖန်တီးပြီး နေ့စွဲနဲ့ သိမ်းခြင်း
if (-not (Test-Path $archiveDir)) {
    New-Item -ItemType Directory -Path $archiveDir | Out-Null
}
$dateStamp = Get-Date -Format "yyyy-MM-dd"
$destPath = "$archiveDir\summary_$dateStamp.txt"
Copy-Item -Path $summaryFile -Destination $destPath -Force
Write-Host "Archived summary to $destPath" -ForegroundColor Cyan

# 4. 7 ရက်ထက်ကျော်တဲ့ archive ဖိုင်ဟောင်းများကို ရှင်းထုတ်ခြင်း
$cutoff = (Get-Date).AddDays(-7)
$oldFiles = Get-ChildItem -Path $archiveDir -Filter "summary_*.txt" | Where-Object { $_.LastWriteTime -lt $cutoff }
if ($oldFiles) {
    $oldFiles | Remove-Item -Force
    Write-Host "Cleaned up $($oldFiles.Count) old archive file(s)." -ForegroundColor DarkGray
} else {
    Write-Host "No archive files older than 7 days." -ForegroundColor DarkGray
}
