[CmdletBinding()]
param([int]$SocksPort=9150,[int]$ControlPort=9151,[int]$RouteTimeoutSeconds=240)
$ErrorActionPreference="Stop"
Set-StrictMode -Version Latest
foreach($port in @($SocksPort,$ControlPort)){$client=[Net.Sockets.TcpClient]::new();try{$client.Connect([Net.IPAddress]::Loopback,$port);if(-not $client.Connected){throw "Loopback port $port unavailable."}}finally{$client.Dispose()}}
$client=[Net.Sockets.TcpClient]::new()
try{$client.Connect([Net.IPAddress]::Loopback,$SocksPort);$stream=$client.GetStream();$hello=[byte[]](0x05,0x01,0x00);$stream.Write($hello,0,$hello.Length);$reply=New-Object byte[] 2;$count=$stream.Read($reply,0,2);if($count-ne 2-or $reply[0]-ne 0x05-or $reply[1]-ne 0x00){throw "SOCKS5 negotiation failed."}}finally{$client.Dispose()}
Write-Output "PASS: SOCKS5 listener accepts a SOCKS5 greeting on loopback."
$curl=Get-Command curl.exe -ErrorAction Stop;$deadline=(Get-Date).AddSeconds($RouteTimeoutSeconds);$verified=$false;$lastError=""
while((Get-Date)-lt $deadline-and-not $verified){$raw=& $curl.Source --fail --silent --show-error --max-time 45 --socks5-hostname "127.0.0.1:$SocksPort" "https://check.torproject.org/api/ip" 2>&1;$code=$LASTEXITCODE;if($code-eq 0){try{$result=($raw-join [Environment]::NewLine)|ConvertFrom-Json;if($result.IsTor-eq $true){$verified=$true;Write-Output "PASS: HTTPS request with remote DNS traversed Tor; IsTor=true."}else{$lastError="Tor endpoint did not report IsTor=true: $raw"}}catch{$lastError="Could not parse Tor check response: $raw"}}else{$lastError="curl exit code "+$code+": "+$raw};if(-not $verified){Write-Warning $lastError;Start-Sleep -Seconds 5}}
if(-not $verified){throw "End-to-end SOCKS5h Tor route check failed within $RouteTimeoutSeconds seconds. $lastError"}
