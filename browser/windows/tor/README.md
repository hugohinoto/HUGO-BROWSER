# HUGO BROWSER — managed Tor runtime

The Tor runtime scripts are called by the repository-level HUGO BROWSER launcher.

## Unified launch

Expected layout:

```text
HUGO-BROWSER/
  Start-HUGO-BROWSER.cmd
  Start-HugoBrowser.ps1
  Browser/                 # Extracted Gecko/Firefox package
  Tor/                     # Extracted HUGO-BROWSER-Tor-Windows-x64 artifact
  browser/windows/tor/     # This directory
```

Double-click `Start-HUGO-BROWSER.cmd`. The launcher finds `firefox.exe`, starts Tor, runs the end-to-end route test, and only then launches Firefox with a disposable Tor profile. Tor is stopped when Firefox exits.

For direct use:

```powershell
.\Launch-HugoTorFirefox.ps1 -FirefoxExe "C:\path\to\firefox.exe" -TorRoot "C:\path\to\Tor"
```

## Runtime behavior

- SOCKS5: `127.0.0.1:9150`
- ControlPort: `127.0.0.1:9151`, cookie authentication enabled
- SOCKS remote DNS is enabled in the Firefox profile.
- Dedicated Tor state: `%LOCALAPPDATA%\HUGO-BROWSER\Tor`
- Route validation requires `IsTor=true` from a real HTTPS request through SOCKS5h.

## Security limitation

This remains an experimental Tor-routed Firefox session, not Tor Browser. It does not yet guarantee that every Gecko internal/background request is proxied, does not enforce an OS firewall kill switch, and does not implement all Tor Browser fingerprinting defenses. Do not claim anonymity or strict privacy until the remaining leak tests and protections pass. Never expose SOCKS or ControlPort beyond loopback.
