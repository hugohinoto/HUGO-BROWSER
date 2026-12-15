# HUGO BROWSER

A Windows Gecko-based browser project with an AI-first hybrid-search direction.

> Status: experimental. The working Windows Portable build is **Standard Gecko only**. Tor mode is being redesigned to use the existing Tor Browser source tree and official Tor Browser Build system as its base. No integrated HUGO Tor build is available yet.

## Product direction

- **Standard mode:** existing Mozilla Gecko/Firefox ESR build, with its own profile and direct networking.
- **Tor mode:** a future HUGO-branded build derived from upstream Tor Browser source and patches, not stock Firefox configured with a SOCKS proxy and not a separate launcher that opens another browser.
- **Build:** use the upstream Tor Browser reproducible build system and its Windows x64 target.
- **Search:** hybrid AI search by default, with autonomous and conversational modes planned.
- **Privacy:** preserve Tor Browser's upstream hardening, fingerprinting protections, Tor integration, NoScript, bridge/circuit handling, New Identity, and updater behavior.

## Tor integration status

The selected approach is to build on the existing Tor Browser project rather than recreate its engine or Tor functionality. The source baseline is pinned in [browser/tor-browser-upstream.lock](browser/tor-browser-upstream.lock), and the integration plan is in [docs/TOR_BROWSER_UPSTREAM_BASE.md](docs/TOR_BROWSER_UPSTREAM_BASE.md).

The previous launcher-only approach is retired. Simply launching an unmodified Tor Browser next to HUGO does not satisfy the integrated product goal. The old stock-Firefox-over-SOCKS prototype is not an acceptable Tor mode either.

The repository does not yet contain a native HUGO browser chrome/application shell that can be merged into Tor Browser. The first implementation milestone is therefore an unmodified upstream Tor Browser source/build baseline. Only after that passes will HUGO branding and UI be applied as a small, auditable patch set to the existing Tor Browser chrome.

## Runtime separation

- Standard Gecko and Tor Browser-derived HUGO are independent runtimes.
- Profiles, cookies, cache, history, credentials, permissions, service workers, and downloads are never shared.
- Tor mode must fail closed and must never fall back to direct networking or Standard Gecko.
- Standard Gecko remains ordinary direct-connect and must not be affected by Tor outages.
- No machine-wide proxy, DNS override, firewall change, or OS kill switch is introduced.
- HUGO AI must not inspect Tor-mode browsing content, URLs, history, cookies, or credentials.

## Current Standard Gecko launcher

The current Portable package uses a dedicated Firefox runtime and profile. It validates the Firefox Authenticode signature before launching and does not configure Tor or a SOCKS proxy. This remains a separate, working baseline and must not be broken by Tor development.

## Security and release limitations

- Standard Gecko is not Tor Browser and does not provide Tor routing.
- Tor Browser-derived HUGO is not implemented until the upstream source baseline is built and tested.
- A successful source build is not a security certification.
- Keep Defender, AMSI, SmartScreen, Firewall, and certificate validation enabled.
- Do not claim perfect anonymity or comprehensive leak prevention.
- Before distribution, publish corresponding source, component notices, provenance, build instructions, and review Tor Project trademark requirements.

## Repository layout

- `docs/` — architecture, product requirements, security and development notes.
- `browser/` — Gecko integration and pinned Tor Browser upstream source metadata.
- `ai-search/` — hybrid search contracts and orchestration design.
- `security/` — threat model and security requirements.
- `tests/` — test strategy and future automated tests.
