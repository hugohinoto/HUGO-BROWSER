[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$FirefoxExe,
 [string]$TorRoot=(Join-Path $PSScriptRoot "runtime"),
 [int]$SocksPort=9150,
 [int]$ControlPort=9151
)
$ErrorActionPreference="Stop"
Set-StrictMode -Version Latest
if(-not(Test-Path -LiteralPath $FirefoxExe -PathType Leaf)){throw "Firefox executable not found: $FirefoxExe"}
$firefox=(Resolve-Path -LiteralPath $FirefoxExe).Path
$state=Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\Tor"
$profile=Join-Path $env:TEMP ("HugoTorProfile-"+[Guid]::NewGuid().ToString("N"))
$started=$false
try{
 & (Join-Path $PSScriptRoot "Start-HugoTor.ps1") -TorRoot $TorRoot -StateRoot $state -SocksPort $SocksPort -ControlPort $ControlPort
 $started=$true
 & (Join-Path $PSScriptRoot "Test-HugoTor.ps1") -SocksPort $SocksPort -ControlPort $ControlPort
 New-Item -ItemType Directory -Force -Path $profile|Out-Null
 $prefs=@(
  'user_pref("network.proxy.type", 1);',
  'user_pref("network.proxy.socks", "127.0.0.1");',
  ('user_pref("network.proxy.socks_port", '+$SocksPort+');'),
  'user_pref("network.proxy.socks_version", 5);',
  'user_pref("network.proxy.socks_remote_dns", true);',
  'user_pref("network.proxy.no_proxies_on", "");',
  'user_pref("network.proxy.failover_direct", false);',
  'user_pref("network.dns.disablePrefetch", true);',
  'user_pref("network.prefetch-next", false);',
  'user_pref("network.predictor.enabled", false);',
  'user_pref("browser.urlbar.speculativeConnect.enabled", false);',
  'user_pref("network.http.speculative-parallel-limit", 0);',
  'user_pref("media.peerconnection.enabled", false);',
  'user_pref("privacy.trackingprotection.enabled", true);',
  'user_pref("privacy.firstparty.isolate", true);',
  'user_pref("privacy.resistFingerprinting", true);',
  'user_pref("privacy.resistFingerprinting.letterboxing", true);',
  'user_pref("browser.privatebrowsing.autostart", true);',
  'user_pref("dom.security.https_only_mode", true);'
 )
 $prefs|Set-Content -LiteralPath (Join-Path $profile "user.js") -Encoding utf8
 Write-Warning "Experimental Tor-routed Firefox profile. This does not provide Tor Browser-equivalent fingerprinting protection or an OS-level network kill switch."
 $browser=Start-Process -FilePath $firefox -ArgumentList @("-no-remote","-profile",$profile) -PassThru
 $browser.WaitForExit()
}finally{
 if($started){& (Join-Path $PSScriptRoot "Stop-HugoTor.ps1") -StateRoot $state}
 if(Test-Path -LiteralPath $profile){Remove-Item -LiteralPath $profile -Recurse -Force -ErrorAction SilentlyContinue}
}
