# Tor mode security requirements

Tor mode is a distinct network and browser-profile boundary. These are release-blocking requirements, not optional preferences.

## Network routing

- Tor SOCKS and control listeners bind only to loopback.
- Every Gecko request class is covered: HTTP(S), DNS, WebSocket, service workers, speculative connections, downloads, extensions, update checks, and background requests.
- Proxy bypass is disabled or blocked by an OS-level network policy.
- Tor-selected requests never fall back to direct or VPN-only networking.
- Hostname resolution for remote destinations is performed through Tor.
- The application displays Tor as connected only after Tor bootstrap and a real proxy-path health check succeed.

## Process and profile isolation

- Tor runs as a separately managed child process with a dedicated data directory.
- Control credentials are generated per launch and never logged.
- Tor data and browser profile data are not shared with the direct profile.
- Tor shutdown cleans up child processes without deleting user data unexpectedly.
- Tor process crashes or bootstrap timeouts transition the browser to a blocked state.

## Browser privacy

- Use a dedicated Tor profile; do not reuse normal-profile cookies, cache, history, permissions, or service-worker state.
- Disable speculative DNS, preconnect, and other direct network hints in Tor mode.
- Apply reviewed fingerprinting protections and a restrictive WebRTC policy.
- Do not weaken TLS certificate validation.
- Do not describe this prototype as equivalent to Tor Browser until the relevant Tor Browser patches, preferences, and tests have been reviewed and integrated.

## Verification

The first CI stage verifies the official Tor Expert Bundle signature against the Tor Browser Developers key fingerprint and checks that the Windows x64 `tor.exe` starts and reports its version.

This does not verify end-to-end Gecko traffic routing. That requires separate integration tests for proxy enforcement, DNS, WebRTC, IPv4/IPv6, captive portals, process failure, and direct-connection blocking.
