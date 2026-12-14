# Tor integration architecture (Windows x64)

## Decision

HUGO BROWSER will use the Tor Browser source/build pipeline as its privacy baseline, then layer HUGO branding and AI search on top. We will not ship an unmodified Firefox build with only a SOCKS proxy setting and describe it as anonymous or Tor-Browser-equivalent.

The current Gecko smoke-test artifact remains preserved on `prototype/gecko-windows-build`. All Tor work happens on `feature/tor-browser-integration` until reviewed.

## Why this approach

The Tor Project explicitly warns that using Tor through another browser can expose the user's real IP through DNS/WebRTC, and can expose OS, font, plugin, cookie, and cache information. Tor Browser includes browser-level defenses that a SOCKS proxy alone does not provide.

Therefore:
- Do not add a "Tor connected = anonymous" toggle to the existing stock Firefox package.
- Do not point a normal Firefox profile at a locally running Tor SOCKS port and call that complete integration.
- Use Tor Browser's maintained Firefox ESR patches, browser preferences, Tor process integration, and packaging as the baseline.
- Keep HUGO UI/AI features behind separate, reviewed changes so they cannot silently weaken Tor protections.

## Target Windows architecture

```
HUGO BROWSER desktop shell
  ├─ Tor Browser-derived Gecko runtime and privacy patches
  ├─ Tor process supervisor
  │    ├─ Tor daemon (official Tor Expert Bundle / tor-browser-build output)
  │    ├─ SOCKS listener bound to loopback only
  │    ├─ authenticated control channel (cookie authentication; no public control port)
  │    └─ bootstrap / circuit / shutdown state
  ├─ Tor-only browser profile
  │    ├─ remote DNS through Tor
  │    ├─ no direct-connection fallback
  │    ├─ WebRTC and local-network leak mitigations
  │    ├─ fingerprinting resistance from Tor Browser patches
  │    └─ session data isolation and clear-on-exit policy
  └─ HUGO AI integration (disabled in Tor mode until route and data-flow tests pass)
```

The Tor process must listen on loopback only. The control port must never be exposed to the LAN or internet. The browser must fail closed if Tor is unavailable, bootstrap fails, or the proxy process exits. No direct-connection fallback is permitted in Tor mode.

## Source and build strategy

1. Preserve the successful stock Gecko smoke-test branch unchanged.
2. Audit the official Tor Browser source repository and the official `tor-browser-build` build system.
3. Pin an explicit Tor Browser stable source revision and record its Firefox ESR base, Tor version, pluggable transports, and signing-key fingerprint.
4. Build from the Tor Project's maintained build pipeline rather than manually copying a random `tor.exe` into the Firefox ZIP.
5. Verify upstream signatures and checksums before consuming release inputs. Never trust an unverified download or a checksum fetched from the same untrusted mirror.
6. Add HUGO branding and AI features as a minimal patch series on top of the Tor Browser baseline. Review each patch for changes to privacy-sensitive preferences and network behavior.
7. Produce Windows x64 packages and run the acceptance tests in `tests/TOR_ACCEPTANCE.md`.

The Tor Browser build system has platform-specific dependencies and may not fit the current Windows-hosted Firefox workflow. The Tor integration pipeline should use the Tor Project's supported build environment; do not assume the existing `windows-2025` Gecko workflow can build Tor Browser unchanged.

## Tor connection behavior

- Tor mode is an isolated profile and process group.
- Tor SOCKS is local-only and uses remote DNS resolution.
- The browser may navigate only after Tor bootstrap reports ready.
- A Tor process crash, SOCKS disconnect, or bootstrap timeout blocks navigation and shows a connection error.
- Restarting Tor does not silently reuse an unsafe direct network route.
- Onion services are resolved through Tor; they are not sent to public DNS.
- No third-party browser extensions are enabled in the Tor profile unless individually audited.

## AI behavior in Tor mode

AI search is disabled by default in Tor mode until it passes route validation. If enabled later:
- The request must use the Tor route, not a separate system HTTP client.
- Do not attach cookies, profile identifiers, account identifiers, or browser fingerprint data.
- Explain that the AI/search provider receives the query and may have its own retention policy.
- If the Tor route cannot be proven, block the request instead of falling back to the normal network.
- Never send page contents or conversation history unless the user explicitly asks.

## VPN interaction

VPN integration is a separate phase. Tor Project guidance warns against casually combining a separate VPN with Tor. VPN + Tor remains disabled/experimental until a threat model and route tests establish a defensible configuration.

## Release language

Until all acceptance tests pass, use wording such as "experimental Tor integration" and do not claim that HUGO BROWSER provides anonymity, prevents tracking in all cases, or is equivalent to Tor Browser.

## Upstream references

- Tor Project: Using Tor with other browsers — https://support.torproject.org/tor-browser/security/using-tor-with-other-browsers/
- Tor Project: Tor Browser source/build repositories — https://gitlab.torproject.org/tpo/applications
- Tor Project: Tor Expert Bundle — https://www.torproject.org/download/tor/
- Tor Project: Verify Tor Browser signatures — https://support.torproject.org/tor-browser/getting-started/verifying-tor-browser/
- Tor Project: Tor Browser safe-use guidance — https://support.torproject.org/tor-browser/security/using-tb-safely/
