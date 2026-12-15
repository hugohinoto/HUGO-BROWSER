# HUGO BROWSER dual-runtime architecture

Status: architecture updated to use the existing Tor Browser source project as the Tor-mode base. No integrated Tor Browser-derived HUGO binary is available yet.

## Decision

HUGO BROWSER has two separate modes:

1. **Standard Gecko mode** — the existing independently built Mozilla Firefox ESR runtime with its own HUGO profile and direct networking.
2. **Tor mode** — a future HUGO-branded product derived from the upstream Tor Browser source tree and its official patches/build system.

Tor mode is not stock Firefox pointed at a SOCKS proxy, and the final product is not a wrapper that simply opens a separate Tor Browser window. We will use the existing Tor Browser codebase and preserve its security architecture rather than recreating it.

All work stays on `feature/self-contained-tor-runtime`. Do not change `main` or the already working Gecko branch without separate explicit approval.

## Tor mode source architecture

- Pin a reviewed stable Tor Browser source/build release in `browser/tor-browser-upstream.lock`.
- Build using the official Tor Browser Build system and its Windows x64 target.
- First produce and validate an unmodified upstream baseline.
- Add HUGO branding and browser chrome/UI changes as a minimal, auditable patch series.
- Keep Tor integration, Tor Connect, bridges, circuits, New Identity, site-specific circuit renewal, NoScript, fingerprinting defenses, security levels, and updater behavior upstream-owned.
- Do not modify or disable upstream security controls to make the product look or behave like ordinary Firefox.
- Do not launch the internal Firefox executable directly or replace Tor Browser's supported startup path.

## Standard Gecko mode

- Continue using the separately verified Mozilla Firefox ESR runtime.
- Keep the Standard Gecko profile separate from Tor mode.
- Standard Gecko retains direct internet connectivity.
- Tor startup/bootstrap failures must not affect Standard Gecko.

## Isolation and fail-closed behavior

- Never share cookies, cache, history, credentials, permissions, service workers, downloads, or profile data between modes.
- Tor mode must never fall back to direct networking, Standard Gecko, or the old stock-Firefox-over-SOCKS prototype.
- If Tor bootstrap fails, Tor-mode browsing remains blocked; verify this at runtime/network level in an isolated test environment.
- No machine-wide firewall rule, system proxy, DNS override, or OS kill switch is introduced.
- HUGO AI must not access Tor-mode tabs, URLs, page content, credentials, or history.

## Current implementation reality

The repository currently has a working Standard Gecko build, but no native HUGO desktop browser chrome/application shell to transplant into Tor Browser. The previous launcher-only prototype is retired because it did not integrate Tor functionality into HUGO. The first real Tor milestone is an upstream Tor Browser source/build baseline, followed by a narrow HUGO browser-chrome patch.

A successful CI build is not a security certification. Do not claim anonymity guarantees or complete leak prevention.

## Build and release requirements

- Use the official Tor Browser source and build repositories.
- Preserve upstream revision metadata, component versions, patches, notices, and build provenance.
- Establish adequate Linux build capacity before enabling an expensive full Windows x64 source build in hosted CI.
- Adopt security updates promptly; source pins are for reproducibility, not to freeze an outdated version.
- Publish corresponding source and third-party notices; review Tor Project trademark and redistribution requirements before release.
- Keep Defender, AMSI, SmartScreen, Firewall, and certificate validation enabled.
