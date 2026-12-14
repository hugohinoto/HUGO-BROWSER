# Tor integration — Windows prototype

## Current implementation

The Windows x64 prototype now includes a unified launcher:

- `Start-HUGO-BROWSER.cmd` is the double-click entry point.
- `Start-HugoBrowser.ps1` discovers the extracted Firefox executable and Tor runtime.
- `Launch-HugoTorFirefox.ps1` starts Tor, validates the route, creates a disposable Firefox profile, and launches the browser.
- The profile uses SOCKS5 remote DNS on `127.0.0.1:9150`, disables WebRTC and speculative DNS/preconnect, enables tracking protection and selected privacy preferences, and has no configured proxy bypass list.
- Tor's SOCKS and cookie-authenticated ControlPort listeners bind to IPv4 loopback only. Per-user state is stored under `%LOCALAPPDATA%\HUGO-BROWSER\Tor`.
- The route test sends a real HTTPS request through SOCKS5h and requires `check.torproject.org` to return `IsTor=true`.
- Tor is stopped when the Firefox process exits.

## Expected package layout

```text
HUGO-BROWSER/
  Start-HUGO-BROWSER.cmd
  Start-HugoBrowser.ps1
  Browser/                 # Extracted Gecko/Firefox Windows x64 ZIP
  Tor/                     # Extracted signature-verified Tor runtime artifact
  browser/windows/tor/     # Tor launcher and management scripts
```

Double-click `Start-HUGO-BROWSER.cmd`, or run:

```powershell
.\Start-HugoBrowser.ps1 -BrowserRoot ".\Browser" -TorRoot ".\Tor"
```

## Source and pin

- Official Tor Project download page: https://download.torproject.org/tor/
- Pinned Expert Bundle: 16.0.4 (Tor 0.4.9.18)
- Windows x64 archive: https://dist.torproject.org/torbrowser/16.0.4/tor-expert-bundle-windows-x86_64-16.0.4.tar.gz
- Detached OpenPGP signature: same URL with `.asc`
- Signing key: Tor Browser Developers
- Required primary fingerprint: `EF6E286DDA85EA2A4BA7DE684E2C6E8793298290`

CI verifies the detached signature and full signing-key fingerprint before extracting and testing the runtime.

## Security limitations — do not overstate protection

This is an experimental Tor-routed Firefox wrapper, **not** Tor Browser and not yet a complete strict-privacy implementation.

- The successful route test validates the test request, not every Gecko network request.
- An OS firewall kill switch and comprehensive direct-connection blocking are not implemented.
- Browser-internal/background traffic, DNS, IPv6, WebRTC, proxy bypasses, crash recovery, and process termination need further leak testing.
- Firefox preferences alone do not reproduce Tor Browser's fingerprinting defenses.
- Do not expose SOCKS or ControlPort beyond loopback.
- Do not add VPN+Tor automatically; combined routing requires a separately reviewed design.
- If Tor startup or route validation fails, the launcher must not start Firefox.

## Next engineering stages

1. Add a native HUGO browser shell with visible Tor connection state and explicit connect/disconnect controls.
2. Integrate proxy enforcement in Gecko itself, covering every request class.
3. Implement and test a Windows firewall kill switch before claiming strict privacy.
4. Test DNS, IPv4/IPv6, WebRTC, browser-internal traffic, crash recovery, and direct-connection blocking.
5. Review Tor Browser hardening and fingerprinting behavior before making anonymity claims.

## Scope and licensing

The Expert Bundle is a third-party component. Preserve upstream notices and licenses. Keep the version pinned and review updates deliberately.
