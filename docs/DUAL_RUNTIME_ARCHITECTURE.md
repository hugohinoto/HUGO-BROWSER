# HUGO BROWSER dual-runtime architecture

Status: approved architecture. The current launcher and Portable build have been changed to Standard Gecko only; the separate official Tor Browser runtime is still not implemented.

## Decision

HUGO BROWSER has two separate browser modes with separate runtimes and security boundaries:

1. **Standard Gecko mode** — Mozilla Firefox ESR, with HUGO-owned UI and only reviewed Gecko-supported privacy settings.
2. **Tor mode** — the official Tor Browser for Windows, launched as its own application/runtime. It is not stock Firefox pointed at a SOCKS proxy, and it is not a custom Firefox profile.

Work is confined to `feature/gecko-shields-privacy`. Do not commit, merge, cherry-pick, or push any change to `main) without a separate explicit approval.

## Security boundary

Tor Browser is a hardened product, not merely a Firefox executable plus a Tor process. Its fingerprinting defenses, patches, browser preferences, extensions, profile handling, and update lifecycle are part of the security design.

Therefore HUGO's Tor mode is an **orchestrator/launcher around the official Tor Browser**, not a modified Tor Browser fork:

- HUGO may show a mode chooser and a clearly labelled launch/status surface.
- Selecting Tor mode launches the verified official Tor Browser in its own process and profile using the supported upstream entry point established during implementation.
- Tor Browser owns its tabs, chrome, profile, Tor connection, bridges, updates, security-level controls, and browser preferences.
- HUGO must not inject extensions, user.js preferences, proxy settings, certificates, custom fingerprint settings, or content blockers into Tor Browser.
- Do not embed Tor Browser's browser engine into the HUGO window or wrap its internal browser UI.
- Do not reuse cookies, cache, credentials, history, permissions, service workers, or profile data between modes.
- Do not run the old stock-Firefox-over-SOCKS launcher in Tor mode. Retire it from the user-facing path; retain historical source only if clearly marked deprecated and unreachable from release launchers.

The Tor mode window may look separate from the standard HUGO window. This is intentional: preserving upstream security takes priority over visual uniformity.

## Mode architecture

### Standard Gecko mode

- Continue using the separately verified Mozilla Firefox ESR runtime.
- Keep HUGO's standard Gecko profile separate from Tor Browser's profile and installation.
- Apply only documented, supported Gecko privacy controls after compatibility and regression tests.
- Keep tracking protection, storage partitioning, HTTPS-Only, telemetry choices, and per-site exceptions observable.
- Never weaken certificate validation or OS security controls.

### Tor mode

- Obtain Tor Browser only from official Tor Project distribution endpoints.
- Verify the Windows installer/package's OpenPGP detached signature (.asc) against the Tor Browser Developers signing key whose full fingerprint is independently pinned and reviewed. Do not treat HTTPS, a filename, a checksum from the same untrusted download, or Windows Authenticode alone as a substitute for the Tor Project's documented OpenPGP verification.
- Pin an explicit stable release version and signing-key fingerprint in reviewed release metadata; update the pin through a deliberate review process. Do not silently track an unreviewed latest binary.
- Install or provision Tor Browser using its official installer and supported installation flow. Do not unpack, relocate, repackage, or redistribute internal files unless Tor Project's current licensing and distribution terms have been reviewed.
- Launch the official Tor Browser entry point discovered and tested for the pinned Windows release. Do not launch its internal Firefox binary directly.
- Leave connection setup, bridges, circuit behavior, SOCKS/control ports, and Tor process lifecycle to Tor Browser.
- If signature verification, version validation, installation, or launch fails, stop and show a clear error. Never fall back to direct networking, standard Gecko, or the experimental SOCKS prototype.
- Do not add HUGO extensions or custom content filters to Tor Browser. Users can still use the official Tor Browser's own settings and built-in protections.
- Do not claim that the HUGO launcher itself makes Tor Browser more anonymous. HUGO is only selecting and launching the upstream application.

## UI and user experience

- The HUGO start surface presents two explicit choices: **Standard (Gecko)** and **Tor Browser**.
- The Tor choice explains that it opens the separate official Tor Browser application.
- The HUGO window must not pretend that a Tor session is active until the official application has been successfully launched.
- If Tor Browser is missing or cannot be verified, display a safe setup/error flow with the official Tor Project download and verification instructions. Do not silently download and execute an installer without clear user consent.
- Do not pass search text, URLs, credentials, history, or page contents from standard mode to Tor mode automatically.
- HUGO AI search must not proxy, observe, or receive Tor Browser page content. Any future explicit integration requires a separate privacy and threat-model review.

## Distribution and updates

Preferred first milestone: HUGO installer/launcher plus an independently installed, official Tor Browser. This avoids repackaging upstream internals and lets Tor Browser retain its own updater.

Before implementation, verify the current Tor Project Windows installer format, install layout, launch entry point, stable channel metadata, signing-key fingerprint, and redistribution/licensing conditions. Do not assume an old filename or path remains valid.

The standard Gecko runtime and Tor Browser must have independent version tracking and update checks. A HUGO update must never overwrite or downgrade Tor Browser. A Tor Browser update must not alter the standard Gecko runtime.

## Migration plan

### D0 — design and repository audit

- [x] Approve two separate modes: standard Gecko and official Tor Browser.
- [x] Keep all work on `feature/gecko-shields-privacy`.
- [x] Define Tor Browser as an external, upstream-managed runtime.
- [x] Remove the old SOCKS-routed Firefox launcher from the user-facing launch path and current Portable package. Historical prototype scripts remain isolated under `browser/windows/tor/` and are not shipped.
- [x] Remove the old Tor Expert Bundle artifact dependency from the current Gecko Portable workflow; the package now contains Standard Gecko only.
- [ ] Retire or clearly isolate legacy Tor Expert Bundle staging workflows so they cannot be mistaken for the official Tor Browser runtime.
- [x] Confirm the official Windows installation flow and detached OpenPGP signature procedure from current Tor Project documentation.
- [ ] Pin the exact stable installer version and signing-key fingerprint in reviewed release metadata for the implementation release.
- [ ] Review upstream licensing and whether any redistribution is permitted; default to user-installed upstream runtime until proven otherwise.

### D1 — safe Tor Browser provisioning

Current status: **not implemented**. The old Expert Bundle is not Tor Browser and is not included in the current Portable package. The current launcher exposes Standard Gecko mode only; users who need Tor should use the independently installed official Tor Browser until this phase passes.

- [ ] Implement detached OpenPGP verification using a pinned, independently reviewed Tor Browser Developers fingerprint.
- [ ] Add version and signature verification tests, including tampered installer, wrong key, missing signature, and stale release.
- [ ] Use the official installation flow with explicit user consent.
- [ ] Discover and test the supported Windows launch entry point; never invoke the internal Firefox binary.
- [ ] Confirm upstream Tor Browser profile, preferences, extensions, and updater are untouched.

### D2 — mode separation and UX

The current Portable build no longer exposes the old SOCKS prototype. It is deliberately Standard Gecko only until the official Tor Browser launch path is implemented and validated.

- [ ] Add a mode chooser and Tor Browser launch/status surface.
- [ ] Remove the old SOCKS-routed Firefox flow from the user-facing launcher and release package.
- [ ] Ensure no automatic transfer of browsing state or data between modes.
- [ ] Ensure missing/unverified Tor Browser causes a fail-closed error, not a direct-network fallback.

### D3 — release validation

- [ ] Verify official Tor Browser signature and version from a clean Windows 10/11 test VM.
- [ ] Verify Tor Browser launches and connects using its own supported flow.
- [ ] Verify HUGO does not alter Tor Browser preferences, profile, extensions, proxy settings, or update mechanism.
- [ ] Verify standard Gecko mode still launches and uses its own profile.
- [ ] Verify no fallback or cross-mode state sharing.
- [ ] Verify Defender, AMSI, SmartScreen, Firewall, and certificate validation remain enabled.
- [ ] Publish provenance, hashes, version metadata, and limitations. A passing CI build is not a security certification.

## Explicitly out of scope

- A custom Tor Browser fork or rebranding of upstream Tor Browser.
- A single unified tab strip embedding both browser engines.
- HUGO AI access to Tor Browser tabs, page contents, URLs, or history.
- Custom proxy chaining, VPN+Tor combinations, or an OS firewall kill switch in this migration.
- Claims of perfect anonymity or complete leak prevention.

## Official references

- Tor Browser Windows installation: https://support.torproject.org/tor-browser/getting-started/installing/
- Official downloads: https://www.torproject.org/download/
- Tor Browser signature verification: https://support.torproject.org/tor-browser/getting-started/verifying-tor-browser/
- Why other browsers should not be configured to use Tor: https://support.torproject.org/tor-browser/security/using-tor-with-other-browsers/
- Tor Browser fingerprinting protections: https://support.torproject.org/tor-browser/features/fingerprinting-protections/

The official Tor Project currently documents Windows installation via its installer and recommends verifying the package signature. Its Windows package signature is OpenPGP (.asc), verified with the Tor Browser Developers signing key. This verification is a release gate, not an optional warning.
