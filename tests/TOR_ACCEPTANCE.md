# Tor integration acceptance tests (Windows x64)

These are release gates, not claims that the current Gecko smoke-test build passes them. Do not advertise Tor mode as privacy-protecting until the applicable tests are automated and pass on the packaged build.

## Build and supply chain

- [ ] Tor Browser source revision and Firefox ESR base are pinned.
- [ ] Tor Browser build dependencies and toolchain versions are recorded.
- [ ] Every upstream release artifact is signature-verified against the Tor Browser Developers signing key fingerprint published by Tor Project.
- [ ] The Tor binary, pluggable transports, and browser package are traceable to verified upstream inputs.
- [ ] HUGO patches are reviewable and do not silently override Tor privacy preferences.
- [ ] Release package contains required notices and licenses.

## Connection lifecycle

- [ ] Browser waits for Tor bootstrap completion before opening remote pages.
- [ ] Tor daemon binds only to loopback interfaces.
- [ ] Control port is not reachable from another LAN device.
- [ ] Control authentication is enabled; no unauthenticated control endpoint exists.
- [ ] If Tor is missing, stopped, or fails to bootstrap, browser navigation fails closed.
- [ ] If the SOCKS listener disappears during navigation, no direct connection is attempted.
- [ ] Browser shutdown terminates only the Tor process instance it started.
- [ ] Two browser instances cannot accidentally share an unsafe profile or control cookie.

## Network leak tests

- [ ] Public IP observed by a test origin is a Tor exit IP in Tor mode.
- [ ] DNS queries for test hostnames do not reach the user's configured resolver.
- [ ] IPv4 and IPv6 direct-connect paths are blocked in Tor mode.
- [ ] WebRTC does not expose a local or public non-Tor address.
- [ ] QUIC/HTTP3 and other non-proxied transports cannot bypass the Tor route.
- [ ] Proxy bypass lists do not permit remote destinations to connect directly.
- [ ] Localhost/private-network exceptions are limited and documented.
- [ ] Onion hostnames are resolved through Tor and never public DNS.

## Browser privacy

- [ ] Tor Browser fingerprinting protections remain enabled.
- [ ] Browser version, user agent, fonts, screen metrics, and other fingerprint-sensitive surfaces match the supported Tor Browser configuration.
- [ ] Cookies, cache, history, and site storage follow Tor profile isolation and clear-on-exit policy.
- [ ] No unreviewed extensions or plugins are installed in Tor mode.
- [ ] Downloads and external protocol handlers cannot silently launch network-capable applications outside the Tor route.

## HUGO features

- [ ] AI search is disabled in Tor mode until its transport path is verified.
- [ ] When enabled, AI requests demonstrably traverse Tor.
- [ ] AI requests do not include browser cookies, account IDs, or unnecessary identifiers.
- [ ] AI provider and retention disclosures are visible before first use.
- [ ] A failed Tor route blocks AI requests; there is no direct fallback.

## Regression

- [ ] Normal browsing mode remains separate from Tor mode.
- [ ] Tor mode cannot accidentally open a normal profile.
- [ ] No tests or UI label imply that VPN + Tor is automatically safer.
- [ ] Windows x64 package starts and shuts down cleanly on a fresh Windows 10/11 profile.
