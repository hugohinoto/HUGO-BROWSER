[CmdletBinding()]
param([string]$TorRoot=($PSScriptRoot),[string]$StateRoot=(Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\Tor"),[int]$SocksPort=9150,[int]$ControlPort=9151,[int]$ListenerTimeoutSeconds=30)
$ErrorActionPreference="Stop"
Set-StrictMode -Version Latest
function Test-FreePort([int]$Port){$l=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,$Port);try{$l.Start();return $true}catch{return $false}finally{$l.Stop()}}
function Test-Listening([int]$Port){$c=[Net.Sockets.TcpClient]::new();try{$c.Connect([Net.IPAddress]::Loopback,$Port);return $c.Connected}catch{return $false}finally{$c.Dispose()}}
if($SocksPort -lt 1024 -or $ControlPort -lt 1024 -or $SocksPort -eq $ControlPort){throw "Invalid local ports."}
if(-not(Test-Path -LiteralPath $TorRoot)){throw "Verified Tor runtime folder missing: $TorRoot"}
$tor=Get-ChildItem -LiteralPath $TorRoot -Filter tor.exe -File -Recurse|Select-Object -First 1
if(-not $tor){throw "tor.exe missing from runtime folder."}
if(-not(Test-FreePort $SocksPort) -or -not(Test-FreePort $ControlPort)){throw "Tor ports are occupied; refusing to attach to an unknown process."}
New-Item -ItemType Directory -Force -Path $StateRoot|Out-Null
$data=Join-Path $StateRoot data
New-Item -ItemType Directory -Force -Path $data|Out-Null
$torrc=Join-Path $StateRoot torrc
$pidFile=Join-Path $StateRoot tor.pid
$torPidFile=Join-Path $StateRoot tor-process.pid
$stdout=Join-Path $StateRoot tor.stdout.log
$stderr=Join-Path $StateRoot tor.stderr.log
@"
ClientOnly 1
SocksPort 127.0.0.1:$SocksPort IsolateSOCKSAuth
ControlPort 127.0.0.1:$ControlPort
CookieAuthentication 1
DataDirectory "$($data.Replace('\','/'))"
PidFile "$($torPidFile.Replace('\','/'))"
SafeLogging 1
Log notice stdout
"@|Set-Content -LiteralPath $torrc -Encoding ascii
$argsLine='-f "'+$torrc+'"'
$verify=Start-Process -FilePath $tor.FullName -ArgumentList ($argsLine+" --verify-config") -WorkingDirectory $tor.DirectoryName -Wait -PassThru -NoNewWindow -RedirectStandardOutput $stdout -RedirectStandardError $stderr
if($verify.ExitCode -ne 0){throw "Tor configuration validation failed. "+((Get-Content $stderr -ErrorAction SilentlyContinue)-join [Environment]::NewLine)}
$p=Start-Process -FilePath $tor.FullName -ArgumentList $argsLine -WorkingDirectory $tor.DirectoryName -PassThru -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
@{ ProcessId = $p.Id; ExecutablePath = $tor.FullName } | ConvertTo-Json | Set-Content -LiteralPath $pidFile -Encoding utf8
$deadline=(Get-Date).AddSeconds($ListenerTimeoutSeconds);$ready=$false
while((Get-Date)-lt $deadline){$p.Refresh();if($p.HasExited){break};if((Test-Listening $SocksPort)-and(Test-Listening $ControlPort)){$ready=$true;break};Start-Sleep -Milliseconds 500}
if(-not $ready){$p.Refresh();$diagnostic="Tor listener startup failed; process exited: $($p.HasExited); exit code: $($p.ExitCode)";foreach($file in @($stdout,$stderr)){if(Test-Path -LiteralPath $file){$diagnostic+=[Environment]::NewLine+((Get-Content -LiteralPath $file -Tail 30)-join [Environment]::NewLine)}};if(-not $p.HasExited){Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue};Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue;throw $diagnostic}
[pscustomobject]@{Status="Tor process running; route test required";ProcessId=$p.Id;SocksProxy="socks5h://127.0.0.1:$SocksPort";RemoteDnsRequired=$true;ControlPort="127.0.0.1:$ControlPort (cookie-authenticated)"}|Format-List
