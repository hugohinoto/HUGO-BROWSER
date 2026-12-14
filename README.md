# HUGO BROWSER

A Windows Gecko/Firefox-based browser project with an AI-first hybrid-search direction.

> Status: experimental. The current launcher and Portable workflow provide **Standard Gecko mode only**. The old stock-Firefox-over-Tor-SOCKS prototype has been removed from the user-facing launch path and Portable package. **Tor mode is not yet implemented.**

## Product direction

- **Engine:** Mozilla Gecko / Firefox desktop.
- **Initial platform:** Windows x64.
- **Search:** Hybrid AI search by default, with autonomous and conversational modes planned.
- **Interface:** Dark futuristic UI with restrained cyan / electric-blue accents.
- **Privacy:** Standard Gecko runtime is independently verified. Tor mode is planned as a separate launch of the official Tor Browser, not a proxy configuration applied to Firefox.
- **AI backend:** Separate HUGO AI service, accessed through a versioned API.

## Current Windows launcher

The current Portable package uses this layout:

```text
HUGO-BROWSER/
  HUGO-BROWSER.exe
  Start-HUGO-BROWSER.cmd
  Browser/
    firefox.exe
    ...
```

Double-click `HUGO-BROWSER.exe` or `Start-HUGO-BROWSER.cmd` to launch **Standard Gecko mode**. The native launcher:

1. Locates exactly one packaged Firefox executable.
2. Validates its Authenticode signature with Windows trust verification.
3. Requires the signing certificate subject to identify Mozilla Corporation.
4. Uses a dedicated persistent HUGO Gecko profile under the current user's Local AppData.
5. Starts Firefox without configuring Tor or a SOCKS proxy.

If the signature check fails, the launcher stops. It does not run an unverified executable. The Portable launcher does not invoke PowerShell or change the machine's execution policy.

## Tor mode status

**Tor mode is unavailable in the current package.** The previous experimental design ran stock Firefox through a locally managed Tor SOCKS listener. That approach is not Tor Browser and is no longer exposed by the main launcher or included in the Portable package.

The approved future design launches the separately installed, official Tor Browser as its own application and runtime. Tor Browser must retain control of its own profile, preferences, extensions, connection, bridges, and updater. HUGO must not inject settings or browser state into it.

Before that mode can be enabled, the project must:
- Verify the official Windows Tor Browser installer using its detached OpenPGP signature and an independently reviewed signing-key fingerprint.
- Use the official installation and launch flow.
- Test missing, tampered, stale, and failed-launch cases.
- Prove that no direct-network or Standard Gecko fallback occurs from a Tor launch request.
- Keep the two runtimes and their profiles completely separate.

Until those gates pass, use the official Tor Browser independently when Tor browsing is needed. Do not treat old Portable artifacts as the new approved Tor mode.

## Important security limitations

- Standard Gecko mode is not Tor Browser and does not provide Tor routing.
- Mozilla's signature on Firefox does not sign the HUGO launcher or the complete ZIP.
- The HUGO launcher and ZIP are currently unsigned unless a future release explicitly states otherwise.
- Privacy preferences, fingerprinting resistance, browser-internal traffic, DNS, IPv6, WebRTC, crash recovery, and leak behavior still require dedicated validation.
- Do not use this prototype as a guarantee of anonymity or for high-risk activity.

## Phase 0 audit

The current repository/source findings and the baseline verification matrix are recorded in [docs/PHASE0_AUDIT.md](docs/PHASE0_AUDIT.md). This is an audit report, not a runtime security certification.

## Privacy architecture

See [Gecko privacy protection architecture](docs/GECKO_PRIVACY_ARCHITECTURE.md) and [dual-runtime architecture](docs/DUAL_RUNTIME_ARCHITECTURE.md). These are design documents; they do not mean all proposed protections are already implemented.

## Repository layout

- `docs/` — architecture, product requirements, security and development notes.
- `browser/` — Gecko integration investigation and deprecated Tor prototype source.
- `ai-search/` — hybrid search contracts and orchestration design.
- `security/` — threat model and security requirements.
- `tests/` — test strategy and future automated tests.

## Licensing

Do not assume the entire project can be licensed under Apache-2.0 without reviewing Mozilla source licensing and bundled dependencies. Firefox source contains files under multiple licenses, including MPL-2.0. Preserve all upstream notices and comply with each component's applicable license.
