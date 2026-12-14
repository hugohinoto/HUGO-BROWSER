# HUGO BROWSER — managed Tor runtime prototype

Place the extracted, signature-verified Tor Expert Bundle under this folder as the subfolder runtime/. It must contain tor.exe and all upstream companion files and notices.

Run from PowerShell:
- .\Start-HugoTor.ps1
- .\Test-HugoTor.ps1
- .\Stop-HugoTor.ps1

The launcher creates a per-user state directory under %LOCALAPPDATA%\HUGO-BROWSER\Tor, binds SOCKS and ControlPort to IPv4 loopback only, enables cookie authentication, and waits for Tor bootstrap progress to reach 100%. If bootstrap fails, it terminates the managed process and reports failure.

SOCKS endpoint: 127.0.0.1:9150. A future browser integration must use SOCKS5 remote DNS semantics (socks5h) and must prevent all direct network fallback.

SECURITY LIMITATION: this prototype manages the Tor daemon only. It does not yet configure Gecko, isolate browser profiles, block every direct connection, enforce an OS firewall kill switch, or implement Tor Browser fingerprinting defenses. Do not show a Tor-protected browser state until end-to-end proxy enforcement and leak tests pass. Never expose SOCKS or ControlPort beyond loopback.
