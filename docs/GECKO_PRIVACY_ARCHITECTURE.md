# Gecko privacy protection architecture

Status: design proposal; no runtime protection is enabled by this document alone.

## Goals

- Keep Mozilla Gecko as the browser engine.
- Recreate selected Brave Shields outcomes without copying Brave implementation code.
- Preserve normal web compatibility and never disable OS security controls.
- Keep ordinary browsing and Tor browsing in separate security domains.
- Make every protection observable, testable, and reversible only through an explicit, per-site user action where appropriate.

## Important distinction: engine and privacy layer

Brave is Chromium/Blink-based. Its browser engine cannot be transplanted into Gecko. HUGO BROWSER will keep Gecko and implement comparable product behavior using Mozilla-supported mechanisms and independently reviewed components.

Brave feature names are inspiration, not a promise of implementation parity. Do not copy Brave source code, branding, filter data, or assets until the applicable licenses and attribution obligations have been reviewed.

## Runtime modes

### 1. Standard Gecko mode

Use the pinned Mozilla Firefox/Gecko runtime.

Initial protections should use Gecko's existing Enhanced Tracking Protection and supported privacy preferences rather than a new privileged extension or unreviewed native hook.

Planned layers:

1. Tracking protection: Gecko's built-in tracking protection / URL classifier.
2. Cross-site storage: Gecko's built-in cookie and storage partitioning controls.
3. HTTPS: HTTPS-Only mode, without weakening certificate validation.
4. Referrer and tracking parameters: evaluate supported Gecko mechanisms; do not rewrite arbitrary URLs until compatibility and security tests exist.
5. Fingerprinting: prefer supported Gecko protections. Do not introduce per-request random spoofing or claim Tor-level anti-fingerprinting.
6. Per-site controls: any exception must be scoped to the current origin, visible, logged locally, and explicitly confirmed by the user.
7. Telemetry: off by default; no browsing history or page contents sent to HUGO AI unless the user explicitly requests it.

The first implementation milestone should use existing Gecko capabilities and a small, auditable configuration surface. A custom filter engine is a later milestone, not a first patch.

### 2. Tor mode

Tor mode must not be presented as a stock Firefox profile merely pointed at SOCKS.

Tor Project explicitly recommends against using Tor with browsers other than Tor Browser because of DNS/WebRTC leaks, fingerprinting, and persistent site state:
- https://support.torproject.org/tor-browser/security/using-tor-with-other-browsers/
- https://support.torproject.org/tor-browser/features/fingerprinting-protections/

Therefore the release architecture for Tor mode should use the official, signature-verified Tor Browser runtime (which is Firefox/Gecko-based), or a separately maintained Tor Browser-derived build that follows Tor Project's documented patches and release process. The initial safe milestone is to launch the official Tor Browser runtime as a separate process/profile and preserve its upstream hardening.

Do not inject Brave-inspired blockers, extra extensions, custom fingerprint randomization, or arbitrary Gecko preferences into Tor Browser mode. Tor Browser's own protections and update process take precedence. Any future Tor Browser-derived changes require a dedicated security and licensing review.

The existing Launch-HugoTorFirefox.ps1 stock-Firefox-over-SOCKS path remains experimental and must not be marketed as anonymous or equivalent to Tor Browser. Do not silently fall back to it when Tor Browser is unavailable.

## Privacy controls and user safety

- Never disable Microsoft Defender, AMSI, SmartScreen, Windows Firewall, certificate validation, or other OS protections.
- Never add Defender exclusions or suppress security detections.
- Do not use broad PowerShell execution-policy bypasses in the release launcher.
- Fail closed for Tor mode: if the approved Tor Browser runtime cannot be verified or started, do not open a direct-network browser as a fallback.
- Do not claim anonymity, complete leak prevention, or Brave/Tor parity without reproducible tests.
- Keep normal, private, and Tor profiles separate. Never reuse cookies, cache, permissions, history, service workers, or credentials across modes.
- Do not auto-enable a VPN or combine VPN and Tor without a separately reviewed threat model.

## Filter-list and licensing policy

Before adding any third-party list or code:

1. Record its canonical source, version/update method, license, attribution requirements, and redistribution terms.
2. Pin and verify fetched list content; treat it as data, never executable code.
3. Define deterministic update behavior and a rollback path.
4. Add tests for false positives, list corruption, unavailable updates, and stale data.
5. Do not silently upload browsing destinations or filter telemetry to a third party.

Potential filter-list projects may be evaluated later, but none is approved or bundled by this design document.

## Phased implementation

### Phase 0 — audit and baseline

- Record exact Gecko version/revision and build provenance.
- Inventory existing preferences and distinguish supported settings from undocumented or obsolete ones.
- Add a baseline test matrix for tracking protection, storage partitioning, HTTPS-only behavior, DNS, IPv4/IPv6, WebRTC, background requests, and profile separation.
- Verify Windows Defender/AMSI remains enabled and record any detections without suppressing them.

### Phase 1 — safe Gecko-native protections

- Expose a HUGO privacy panel backed by supported Gecko settings.
- Use Gecko's native tracking protection, storage partitioning, and HTTPS-only capabilities.
- Add clear per-site status and explicit, origin-scoped exceptions.
- Test common sites and record breakage before changing defaults.

### Phase 2 — Shields-inspired content filtering

- Evaluate a filter-list engine that can be maintained within Gecko's supported architecture.
- Prefer a parent-process/native integration with a narrow API and strict input validation over injecting scripts into page contexts.
- Do not ship until list licensing, update integrity, process isolation, performance, and bypass tests pass.

### Phase 3 — Tor Browser mode

- Bundle or launch the official signature-verified Tor Browser distribution as a distinct runtime.
- Keep Tor Browser's own profile, update mechanism, extensions, and security preferences intact.
- Verify package signatures and update behavior before public distribution.
- Remove or clearly label the stock-Firefox-over-SOCKS prototype so users cannot mistake it for safe Tor browsing.

## Release gates

No privacy or anonymity claim is permitted until the relevant tests pass on supported Windows versions. At minimum:

- DNS and IPv6 leak tests
- WebRTC and direct-connection tests
- browser background/update traffic tests
- profile and storage isolation tests
- crash/forced-termination behavior
- filter-list integrity and rollback tests
- Defender/AMSI compatibility with no exclusions or bypasses
- reproducible build provenance, artifact hashes, and release signatures

A passing CI build is not a security certification.
