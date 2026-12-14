[CmdletBinding()]
param([int]$SocksPort=9150,[int]$ControlPort=9151)
$ErrorActionPreference="Stop"
Set-StrictMode -Version Latest
foreach($port in @($SocksPort,$ControlPort)){
 $client=[Net.Sockets.TcpClient]::new()
 try{$client.Connect([Net.IPAddress]::Loopback,$port);if(-not $client.Connected){throw "Loopback port $port unavailable."}}finally{$client.Dispose()}
}
$client=[Net.Sockets.TcpClient]::new()
try{
 $client.Connect([Net.IPAddress]::Loopback,$SocksPort)
 $stream=$client.GetStream()
 $hello=[byte[]](0x05,0x01,0x00)
 $stream.Write($hello,0,$hello.Length)
 $reply=New-Object byte[] 2
 $count=$stream.Read($reply,0,2)
 if($count -ne 2 -or $reply[0] -ne 0x05 -or $reply[1] -ne 0x00){throw "SOCKS5 negotiation failed."}
}finally{$client.Dispose()}
Write-Output "PASS: SOCKS5 loopback listener accepts a SOCKS5 greeting."
Write-Output "PASS: ControlPort is reachable on loopback."
Write-Warning "This smoke test does not prove Gecko proxy enforcement or anonymity."
