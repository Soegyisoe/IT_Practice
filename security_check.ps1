$repoRoot = if ($PSScriptRoot) { $PSScriptRoot } else { "C:\Users\SoeWunna\IT_Practice" }
$mp = Get-MpComputerStatus
$fw = (Get-NetFirewallProfile | ForEach-Object { "$($_.Name)=$($_.Enabled)" }) -join ', '
$admins = Get-LocalGroupMember -Group "Administrators" | Select-Object -ExpandProperty Name

@(
    "Security Check: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    "AntivirusEnabled: $($mp.AntivirusEnabled)"
    "RealTimeProtection: $($mp.RealTimeProtectionEnabled)"
    "SignatureUpdated: $($mp.AntivirusSignatureLastUpdated)"
    "FirewallProfiles: $fw"
    "AdminCount: $($admins.Count)"
    $admins
) | Out-File -FilePath (Join-Path $repoRoot "security_report.txt") -Encoding UTF8
