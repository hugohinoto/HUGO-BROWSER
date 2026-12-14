# HUGO BROWSER — managed Tor runtime prototype

Extract the HUGO-BROWSER-Tor-Windows-x64 artifact into one folder. The PowerShell scripts and the Tor Expert Bundle files (including tor.exe and upstream notices) should sit together in that folder.

Run a Tor-routed Firefox session from PowerShell:
- .\Launch-HugoTorFirefox.ps1 -FirefoxExe 'C:\path\to\firefox.exe'

For manual daemon control, use .\Start-HugoTor.ps1, .\Test-HugoTor.ps1, and .\Stop-HugoTor.ps1.

The launcher creates a per-user state directory under %LOCALAPPDATA%\HUGO-BROWSER\Tor, binds SOCKS and ControlPort to IPv4 loopback only, enables cookie authentication, and waits for both loopback listeners to open. The separate route test then sends an HTTPS request using SOCKS5 remote-DNS mode to check.torproject.org and requires IsTor=true. If that test fails, stop the process and keep the browser proxy disabled.

SOCKS endpoint: 127.0.0.1:9150. A future browser integration must use SOCKS5 remote DNS semantics (socks5h) and must prevent all direct network fallback.

SECURITY LIMITATION: the wrapper configures a disposable Firefox profile to use Tor SOCKS5h and verifies the Tor exit path before launch. It does not guarantee that every Gecko internal/background request is proxied, does not enforce an OS firewall kill switch, and does not implement all Tor Browser fingerprinting defenses. Treat this as an experimental Tor-routed Firefox session, not a Tor Browser-equivalent anonymity product. Never expose SOCKS or ControlPort beyond loopback.
