# Tor integration — staged Windows runtime

## Goal

Integrate the official Tor Expert Bundle as a separately verified runtime component for the Windows x64 HUGO BROWSER prototype. This stage validates provenance and runtime compatibility; it does **not** yet claim Tor Browser-equivalent anonymity or route Gecko traffic through Tor.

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
- The controller must bind Tor's SOCKS listener to loopback only (127.0.0.1), use a per-profile data directory, choose an available local port, and authenticate/control the process through a protected local control channel.
- Never expose SOCKS or ControlPort on LAN/public interfaces.
- Never silently fall back from Tor to direct networking. If Tor is selected and unavailable, fail closed and show a clear connection error.
- DNS resolution for Tor-routed requests must occur through Tor; do not resolve target hostnames locally.
- Tor mode must use a dedicated browser profile and separate cookie/cache/storage state.
- Do not claim anonymity from SOCKS routing alone. Gecko hardening, fingerprinting defenses, WebRTC policy, proxy bypass prevention, and leak tests are separate required work.
- Do not add VPN+Tor automatically. That mode requires a separately reviewed routing design.

## Next integration steps

1. Embed the verified runtime in the Windows application package.
2. Implement native process lifecycle, health checks, graceful shutdown, and crash cleanup.
3. Force every browser network request in Tor mode through the Tor proxy; prevent proxy bypass, DNS leaks, and direct fallback.
4. Build a Tor-specific profile using reviewed Tor Browser hardening work rather than copying settings blindly.
5. Test bootstrap, SOCKS reachability, DNS behavior, WebRTC behavior, process termination, and fail-closed behavior.
6. Only after those tests pass, expose a user-facing Tor-connected state.

## Scope and licensing

The Expert Bundle is a third-party component. Keep its upstream notices and license files in the packaged runtime. Pin and review updates deliberately; do not auto-track an unreviewed latest binary.
