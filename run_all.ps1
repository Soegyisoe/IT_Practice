Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = if ($PSScriptRoot) { $PSScriptRoot } else { "C:\Users\SoeWunna\IT_Practice" }
$archiveDir = Join-Path $repoRoot "archive"
if (-not (Test-Path $archiveDir)) {
    New-Item -ItemType Directory -Path $archiveDir -Force | Out-Null
}

$runLog = Join-Path $archiveDir "pipeline_run.log"
$runStamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $runLog -Value "=== RUN START: $runStamp ==="

$steps = @(
    "health_check.ps1",
    "net_check.ps1",
    "event_check.ps1",
    "startup_check.ps1",
    "security_check.ps1",
    "summary_check.ps1",
    "archive_and_alert.ps1"
)

$failures = 0

foreach ($step in $steps) {
    $scriptPath = Join-Path $repoRoot $step
    if (-not (Test-Path $scriptPath)) {
        Add-Content -Path $runLog -Value "[MISSING] $step"
        $failures++
        continue
    }

    try {
        & $scriptPath
        Add-Content -Path $runLog -Value "[OK]      $step"
    }
    catch {
        $failures++
        $msg = $_.Exception.Message -replace '\r?\n', ' '
        Add-Content -Path $runLog -Value "[FAIL]    $step -> $msg"
    }
}

Add-Content -Path $runLog -Value "=== RUN END: failures=$failures ==="
exit $(if ($failures -gt 0) { 1 } else { 0 })
