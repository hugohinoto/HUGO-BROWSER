# Tor Browser integration plan

Status: pivoted from a launcher/bundled-runtime experiment to an upstream Tor Browser source-based implementation.

## User requirements

- Base Tor mode on the existing Tor Browser project; do not recreate browser or Tor functionality from scratch.
- Do not ship a wrapper that merely opens a separate Tor Browser window as the final integration.
- Standard Gecko and Tor mode are explicit, independent runtimes.
- Fail-closed applies only to Tor mode. No direct-network or Standard Gecko fallback from Tor mode.
- No shared profiles, cookies, cache, history, credentials, permissions, service workers, downloads, or session state.
- Keep the working Standard Gecko branch and `main` untouched.

## Selected upstream baseline

The reviewed baseline is recorded in `browser/tor-browser-upstream.lock`:
- Tor Browser stable 16.0.4
- corresponding Tor Browser Build tag `tbb-16.0.4-build1`
- Firefox ESR 153.9.0
- Tor 0.4.9.18
- NoScript 13.6.40.1984
- Windows x64 target

This is a reproducible starting point only. Security releases must be reviewed and adopted promptly; do not remain pinned to a vulnerable version.

## Architecture

1. Use the existing Tor Browser source tree and its official patch set.
2. Use the official Tor Browser Build system to produce a Windows x64 upstream baseline.
3. Verify the upstream baseline before making HUGO changes.
4. Apply HUGO branding and browser-chrome/UI changes as a small, reviewable patch series.
5. Preserve Tor Browser's Tor integration, Tor Connect, bridges, circuit behavior, New Identity, site-specific circuit controls, NoScript, fingerprinting defenses, security levels, and updater.
6. Keep Standard Gecko separate, with its existing runtime and direct networking.

Do not replace the upstream Tor implementation with a home-grown SOCKS controller. Do not inject extensions, preferences, certificates, proxy settings, or a custom profile into the Tor Browser runtime.

## Implementation status

- [x] Separate Tor integration branch exists.
- [x] Confirmed the previous launcher-only approach did not provide HUGO-integrated Tor functionality.
- [x] Pin an upstream Tor Browser stable source/build baseline.
- [x] Document the source-based architecture and security gates.
- [ ] Retire launcher-only Tor package workflow and its wrapper code.
- [ ] Establish a reproducible upstream Tor Browser source build for Windows x64.
- [ ] Verify the unmodified upstream baseline against official Tor Browser behavior.
- [ ] Add HUGO branding/UI as a minimal patch series to the Tor Browser chrome.
- [ ] Add CI/build provenance and regression tests.
- [ ] Verify Tor fail-closed behavior and Standard Gecko independence.
- [ ] Complete source, license, notices, trademark, and redistribution review.

## Current repository limitation

There is no native HUGO desktop browser chrome/application shell in the current repository yet. The existing Standard Gecko build is a working baseline, but it is not a source-level HUGO UI that can simply be transplanted into Tor Browser. Therefore this phase establishes the correct upstream source base and must not be misrepresented as a finished integrated browser.

## Fail-closed and isolation requirements

- Tor mode must never fall back to direct networking, Standard Gecko, or a SOCKS-routed stock Firefox.
- Tor Browser's own network stack and Tor integration remain authoritative.
- If Tor bootstrap fails, Tor-mode browsing must remain blocked; verify this in an isolated test environment.
- Standard Gecko continues direct connectivity and remains unaffected by Tor outages.
- No machine-wide proxy, DNS override, firewall rule, or OS kill switch.
- HUGO AI must not receive Tor-mode URLs, history, page content, cookies, or credentials.

## Release gates

- Reproducible upstream build and recorded source revisions.
- Runtime parity checks against official Tor Browser, including bootstrap, onion access, bridges, New Identity, site circuit renewal, security levels, NoScript, and updater.
- Tamper, failed-bootstrap, restart, crash, and direct-fallback tests.
- Standard Gecko regression tests.
- Corresponding source and third-party notices published with any distributed build.
- Trademark and redistribution review complete.
- Defender, AMSI, SmartScreen, Firewall, and certificate checks remain enabled.
