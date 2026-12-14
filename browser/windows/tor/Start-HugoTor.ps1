[CmdletBinding()]
param(
 [string]$TorRoot = (Join-Path $PSScriptRoot "runtime"),
 [string]$StateRoot = (Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\Tor"),
 [int]$SocksPort = 9150,
 [int]$ControlPort = 9151,
 [int]$BootstrapTimeoutSeconds = 180
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
function Test-FreePort([int]$Port) {
 $l = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback,$Port)
 try { $l.Start(); return $true } catch { return $false } finally { $l.Stop() }
}
if ($SocksPort -lt 1024 -or $ControlPort -lt 1024 -or $SocksPort -eq $ControlPort) { throw "Invalid local ports." }
if (-not (Test-Path -LiteralPath $TorRoot)) { throw "Verified Tor runtime folder missing: $TorRoot" }
$tor = Get-ChildItem -LiteralPath $TorRoot -Filter tor.exe -File -Recurse | Select-Object -First 1
if (-not $tor) { throw "tor.exe missing from runtime folder." }
if (-not (Test-FreePort $SocksPort) -or -not (Test-FreePort $ControlPort)) { throw "Tor ports are occupied; refusing to attach to an unknown process." }
New-Item -ItemType Directory -Force -Path $StateRoot | Out-Null
$data = Join-Path $StateRoot data
New-Item -ItemType Directory -Force -Path $data | Out-Null
$torrc = Join-Path $StateRoot torrc
$pidFile = Join-Path $StateRoot tor.pid
$log = Join-Path $StateRoot tor.log
$stdout = Join-Path $StateRoot tor.stdout.log
$stderr = Join-Path $StateRoot tor.stderr.log
@"
ClientOnly 1
SocksPort 127.0.0.1:$SocksPort IsolateSOCKSAuth
ControlPort 127.0.0.1:$ControlPort
CookieAuthentication 1
DataDirectory "$($data.Replace('\','/'))"
PidFile "$($pidFile.Replace('\','/'))"
SafeLogging 1
Log notice stdout
"@ | Set-Content -LiteralPath $torrc -Encoding ascii
$argsLine = '-f "' + $torrc + '"'
$verify = Start-Process -FilePath $tor.FullName -ArgumentList ($argsLine + " --verify-config") -WorkingDirectory $tor.DirectoryName -Wait -PassThru -NoNewWindow -RedirectStandardOutput $stdout -RedirectStandardError $stderr
if ($verify.ExitCode -ne 0) { throw "Tor configuration validation failed. " + ((Get-Content $stderr -ErrorAction SilentlyContinue) -join [Environment]::NewLine) }
$p = Start-Process -FilePath $tor.FullName -ArgumentList $argsLine -WorkingDirectory $tor.DirectoryName -PassThru -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
Set-Content -LiteralPath $pidFile -Value $p.Id -Encoding ascii
$cookieFile = Join-Path $data control_auth_cookie
$deadline = (Get-Date).AddSeconds($BootstrapTimeoutSeconds)
$ready = $false
while ((Get-Date) -lt $deadline -and -not $p.HasExited) {
 if ((Test-Path -LiteralPath $cookieFile) -and (Test-NetConnection 127.0.0.1 -Port $ControlPort -InformationLevel Quiet -WarningAction SilentlyContinue)) {
  try {
   $cookie = [Convert]::ToHexString([IO.File]::ReadAllBytes($cookieFile))
   $c = [Net.Sockets.TcpClient]::new()
   $c.Connect([Net.IPAddress]::Loopback,$ControlPort)
   $s = $c.GetStream()
   $s.ReadTimeout = 5000
   $s.WriteTimeout = 5000
   $r = [IO.StreamReader]::new($s)
   $w = [IO.StreamWriter]::new($s)
   $w.NewLine = ([char]13).ToString() + ([char]10).ToString(); $w.AutoFlush = $true
   [void]$r.ReadLine()
   $w.WriteLine("AUTHENTICATE $cookie")
   $auth = $r.ReadLine()
   if ($auth -notmatch "^250") { throw "Control authentication failed." }
   $w.WriteLine("GETINFO status/bootstrap-phase")
   $line1 = $r.ReadLine()
   $line2 = $r.ReadLine()
   $c.Dispose()
   if (($line1 + $line2) -match "PROGRESS=100") { $ready = $true; break }
  } catch { Start-Sleep -Seconds 2 }
 }
 Start-Sleep -Seconds 2
 $p.Refresh()
}
if (-not $ready) {
 $diagnostic = "Tor process exited: $($p.HasExited); exit code: $($p.ExitCode)"
 foreach ($diagnosticFile in @($log,$stdout,$stderr)) {
  if (Test-Path -LiteralPath $diagnosticFile) { $diagnostic += [Environment]::NewLine + "Log " + $diagnosticFile + ":" + [Environment]::NewLine + ((Get-Content -LiteralPath $diagnosticFile -Tail 40) -join [Environment]::NewLine) }
 }
 if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
 Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
 throw ("Tor bootstrap did not reach 100 percent. Browser proxy must remain disabled." + [Environment]::NewLine + $diagnostic)
}
[pscustomobject]@{ Status="Tor bootstrapped"; ProcessId=$p.Id; SocksProxy="socks5://127.0.0.1:$SocksPort"; RemoteDnsRequired=$true; ControlPort="127.0.0.1:$ControlPort (cookie-authenticated)" } | Format-List
