# Phase 0 audit — Gecko privacy baseline

Audit date: 2026-12-15
Branch: feature/gecko-shields-privacy
Audited commit before this report: 59056ae3f907b9a7b8eaa9d845638540ce601b05

Status: repository/source audit only. No browser runtime behavior was changed by this audit.

## Executive summary

HUGO BROWSER currently has a Gecko/Firefox build and Tor-launch prototype, but it does not yet have a normal-mode HUGO privacy layer or a dedicated Shields-style UI.

The safest first implementation is to expose and verify Gecko's native privacy controls rather than immediately add a custom request-filtering engine. Mozilla's current desktop Firefox documentation describes Enhanced Tracking Protection (ETP), Total Cookie Protection, tracker/fingerprinter blocking, and HTTPS-Only Mode as existing browser capabilities.

Do not infer that these protections are active in every HUGO mode merely because a preference appears in the Tor launcher. The current launcher creates a temporary profile specifically for its experimental Tor-routed Firefox session.

## Repository findings

### Finding 1 — no pinned Gecko source revision

The initial workflow used the moving `mozilla-firefox/firefox` `main` branch. This has now been corrected on this branch: the source lock records Firefox ESR 140.17.0, tag `FIREFOX_140_17_0esr_RELEASE`, and immutable commit `6fed6a98fa2b24fe2dcb9bd3e7f13569ce24aeea`. The workflow downloads the bootstrap script from that same commit, checks out the exact commit, and fails if `git rev-parse HEAD` differs.

Remaining provenance work:
- Record the complete build configuration, toolchain versions, and resulting artifact hash for each successful build.
- Review and deliberately update the source pin when Mozilla publishes the next supported ESR security release.
- Keep the release tag as human-readable context; the commit SHA is the actual source identity.

The source pin has been recorded, but a successful reproducible build has not yet been demonstrated.

### Finding 2 — no normal-mode privacy configuration or UI

The repository does not currently contain a native HUGO desktop shell or a standard browsing profile manager. The privacy preferences found in `browser/windows/tor/Launch-HugoTorFirefox.ps1` are written to a disposable Tor-session profile.

The Tor profile currently sets, among other values:
- `privacy.trackingprotection.enabled`
- `privacy.firstparty.isolate`
- `privacy.resistFingerprinting`
- `privacy.resistFingerprinting.letterboxing`
- `media.peerconnection.enabled`
- speculative DNS/preconnect controls
- HTTPS-Only Mode

These values are not yet a reviewed, supported standard-mode policy. In particular, do not assume undocumented, legacy, or version-sensitive preferences remain valid in the selected Gecko build. Validate each preference against the exact pinned Gecko revision before using it.

### Finding 3 — existing Tor mode is not Tor Browser

The current launcher points stock Firefox at a local Tor SOCKS listener. The repository itself correctly labels this experimental and documents missing firewall kill-switch and comprehensive leak validation.

Tor Project strongly recommends against using Tor through browsers other than Tor Browser because of possible DNS/WebRTC leaks, fingerprinting, and persistent state. Keep the stock-Firefox-over-SOCKS prototype out of any anonymity or production-safety claims. Tor mode should be a separate official Tor Browser runtime/profile or a separately reviewed Tor Browser-derived distribution; do not silently fall back to ordinary Firefox.

### Finding 4 — current Tor process control needs a separate security review

The Tor launcher writes `CookieAuthentication 1` and opens a loopback ControlPort. The current code checks that the ports are reachable and validates one HTTPS request through SOCKS5h. This is not a complete ControlPort authentication handshake or a complete browser traffic leak test.

Before relying on ControlPort for privileged commands, compare the implementation with the current Tor control protocol and review SAFECOOKIE support, per-launch credentials, process identity, and shutdown behavior. Do not expose either listener beyond loopback.

### Finding 5 — current CI is not a privacy regression suite

Existing workflows verify the Tor bundle signature, Tor startup, SOCKS5h connectivity, PowerShell parsing, and Gecko packaging. They do not currently prove:
- all Gecko network request classes are proxied;
- DNS, IPv4/IPv6, or WebRTC cannot escape;
- tracking protection and storage partitioning behave as intended;
- the privacy preferences are supported by the exact Gecko revision;
- the browser profile is isolated across standard/private/Tor modes.

## Mozilla-native baseline to implement first

The first normal-mode milestone should use Gecko's native controls and preserve the engine's own security boundaries.

1. Enhanced Tracking Protection: implement a visible HUGO setting backed by Gecko's supported ETP configuration. The target product default is Strict, but test compatibility and provide an explicit, per-site exception flow rather than silently weakening the global policy.
2. Total Cookie Protection / storage partitioning: verify the behavior provided by the selected Gecko release; do not add a second custom cookie system on top.
3. HTTPS-Only Mode: use the supported Gecko setting and preserve TLS certificate validation. A site exception must be explicit and visible.
4. Fingerprinting and cryptominer protection: rely on Gecko's supported ETP protections for standard mode. Do not invent random user-agent, canvas, font, or screen spoofing.
5. Tracking content: verify the actual tracker categories blocked by the selected ETP mode and test false positives.
6. User controls: show protection state and site-specific exceptions clearly. No automatic allowlisting and no hidden weakening.
7. Telemetry: off by default. Do not send browsing history, page contents, or destination lists to HUGO AI unless the user explicitly requests a relevant action.

## Baseline verification matrix

| Area | Baseline test | Release evidence required |
|---|---|---|
| ETP | Standard and Strict modes against known tracker test pages | Gecko version, test URLs, expected/actual block results |
| Cookie partitioning | Same third-party embedded origin across two top-level sites | Storage/cookie isolation result |
| HTTPS-Only | HTTPS-capable site and HTTP-only test endpoint | Upgrade behavior and explicit exception behavior |
| Fingerprinting | Mozilla-supported test pages and repeat sessions | Confirm supported protections; no claim of Tor-level uniformity |
| Tracker content | Known tracker resources and compatibility fixtures | False-positive and false-negative report |
| DNS | Controlled DNS test endpoint in normal and Tor modes | Resolver path and packet/log evidence |
| IPv4/IPv6 | Dual-stack test endpoints | Observed egress addresses for each mode |
| WebRTC | Controlled STUN/WebRTC leak test | Candidate addresses and expected mode behavior |
| Background traffic | Startup, idle, update check, crash/restart | Complete destination/request inventory |
| Profile separation | Standard/private/Tor sessions | No shared cookies, cache, permissions, history, or service-worker state |
| Failure behavior | Tor unavailable, proxy failure, process crash | Tor mode blocks; no direct-network fallback |
| OS security | Defender/AMSI/SmartScreen/Firewall enabled | No exclusions, bypasses, or suppressed detections |

Tests must use controlled endpoints and must not collect real users' browsing histories.

## Phase 0 exit criteria

- [x] Select and pin the exact Gecko source revision (Firefox ESR 140.17.0; commit `6fed6a98fa2b24fe2dcb9bd3e7f13569ce24aeea`).
- [ ] Record the Gecko build configuration and provenance.
- [ ] Validate each proposed preference against that revision's source/docs.
- [ ] Establish a clean standard profile, private profile, and separate Tor Browser profile boundary.
- [ ] Run and archive the baseline tests above.
- [ ] Complete a licensing review for Mozilla code and any future filter-list sources.
- [ ] Confirm Defender, AMSI, SmartScreen, and Windows Firewall remain enabled.

## References

- Mozilla — Enhanced Tracking Protection: https://support.mozilla.org/en-US/kb/enhanced-tracking-protection-firefox-desktop
- Mozilla — Third-party cookies and tracking protection: https://support.mozilla.org/en-US/kb/third-party-cookies-firefox-tracking-protection
- Mozilla — HTTPS-Only Mode: https://support.mozilla.org/en-US/kb/https-only-prefs
- Tor Project — using Tor with other browsers: https://support.torproject.org/tor-browser/security/using-tor-with-other-browsers/
- Tor Project — about Tor Browser: https://support.torproject.org/tor-browser/getting-started/about-tor-browser/

A passing CI build or one successful Tor route check is not a security certification.
