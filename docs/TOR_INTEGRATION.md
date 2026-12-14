# Tor integration — staged Windows runtime

## Goal

Integrate the official Tor Expert Bundle as a separately verified runtime component for the Windows x64 HUGO BROWSER prototype. This stage verifies Tor provenance, starts the Tor daemon, and proves an HTTPS request can traverse its SOCKS5h proxy. The wrapper can launch Firefox with a dedicated Tor proxy profile, but it does **not** yet provide Tor Browser-equivalent anonymity or an OS-level kill switch.

## Source and pin

- Official Tor Project download page: https://download.torproject.org/tor/
- Pinned stable Expert Bundle: 16.0.4 (Tor 0.4.9.18)
- Windows x64 archive: https://dist.torproject.org/torbrowser/16.0.4/tor-expert-bundle-windows-x86_64-16.0.4.tar.gz
- Detached OpenPGP signature: same URL with `.asc`
- Signing key: Tor Browser Developers
- Required primary fingerprint: `EF6E286DDA85EA2A4BA7DE684E2C6E8793298290`

The CI job imports the public key from Tor Project's OpenPGP key service, checks the full fingerprint, verifies the detached signature, extracts the archive, and runs `tor.exe --version`. A failed verification must stop the job before the runtime is published as an artifact.

## Runtime boundary

- Tor is a child process owned by a future native network controller, not by page JavaScript.
- The Windows prototype now manages Tor as a child process, binds SOCKS and ControlPort to loopback only, uses a dedicated per-user Tor data directory, and enables cookie authentication on ControlPort.
- `Launch-HugoTorFirefox.ps1` creates a disposable Firefox profile with SOCKS5 remote DNS, disables WebRTC and speculative DNS/preconnect, and launches the supplied Firefox executable with that profile.
- Before Firefox starts, `Test-HugoTor.ps1` checks a real HTTPS request through SOCKS5h and requires `check.torproject.org` to report `IsTor=true`.
- Never expose SOCKS or ControlPort on LAN/public interfaces.
- Never silently fall back from Tor to direct networking. If Tor is selected and unavailable, fail closed and show a clear connection error.
- DNS resolution for Tor-routed requests must occur through Tor; do not resolve target hostnames locally.
- Tor mode must use a dedicated browser profile and separate cookie/cache/storage state.
- Do not claim anonymity from SOCKS routing alone. Gecko hardening, fingerprinting defenses, WebRTC policy, proxy bypass prevention, and leak tests are separate required work.
- Do not add VPN+Tor automatically. That mode requires a separately reviewed routing design.

## Next integration steps

1. Integrate the packaged runtime and launcher into the actual HUGO BROWSER application UI.
2. Enforce the proxy for every Gecko request class and add an OS-level network kill switch so no direct fallback is possible.
3. Review Tor Browser hardening patches and fingerprinting behavior; the current Firefox preference profile is only a prototype.
4. Test browser-internal traffic, WebRTC, IPv4/IPv6, DNS, crash recovery, process termination, and direct-connection blocking.
5. Only after these tests pass, expose a user-facing Tor-protected state.

## Scope and licensing

The Expert Bundle is a third-party component. Keep its upstream notices and license files in the packaged runtime. Pin and review updates deliberately; do not auto-track an unreviewed latest binary.
