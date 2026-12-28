$out = @()
$out += "=== Network Diagnostic: $(Get-Date) ==="

$out += "`n--- Active Adapters ---"
$out += (Get-NetAdapter | Where-Object Status -eq 'Up' | Format-Table Name, LinkSpeed, MacAddress -AutoSize | Out-String)

$out += "--- DNS & Port 443 (github.com) ---"
$dns = Resolve-DnsName github.com -Type A -ErrorAction SilentlyContinue | Select-Object -First 3 Name, IPAddress
$tcp = Test-NetConnection github.com -Port 443 -WarningAction SilentlyContinue | Select-Object ComputerName, RemoteAddress, TcpTestSucceeded
$out += ($dns | Format-Table -AutoSize | Out-String)
$out += ($tcp | Format-Table -AutoSize | Out-String)

$out += "--- Firewall Profiles ---"
$out += (Get-NetFirewallProfile | Format-Table Name, Enabled -AutoSize | Out-String)

$reportPath = "$PSScriptRoot\net_report.txt"
$out | Out-File -FilePath $reportPath -Encoding utf8
Write-Host "Saved to $reportPath" -ForegroundColor Green
