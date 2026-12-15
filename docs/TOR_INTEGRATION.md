# Tor integration status

The earlier Tor prototypes in this repository are retired and are not an approved Tor mode.

## Retired prototypes

- A stock Firefox process routed through a local Tor SOCKS listener is **not Tor Browser**. It does not reproduce Tor Browser's patch set, fingerprinting defenses, browser configuration, extensions, Tor integration, or update behavior.
- A launcher that merely opens a separately installed or bundled official Tor Browser is not the requested HUGO-integrated browser.
- The old Windows launcher-only and Tor Expert Bundle workflows are being removed from this branch's active implementation path.

Do not use the retired scripts or artifacts for privacy-sensitive Tor browsing. Do not present them as Tor Browser or as a completed HUGO Tor mode.

## Approved implementation direction

Use the existing Tor Browser source tree and official Tor Browser Build system as the base. The source baseline and integration requirements are documented in [TOR_BROWSER_UPSTREAM_BASE.md](TOR_BROWSER_UPSTREAM_BASE.md) and pinned in [browser/tor-browser-upstream.lock](../browser/tor-browser-upstream.lock).

The work sequence is:

1. Build an unmodified upstream Tor Browser baseline for Windows x64 using the official build system.
2. Verify upstream runtime behavior before HUGO customization.
3. Add HUGO branding and browser-chrome/UI changes as a minimal, auditable patch series.
4. Preserve upstream Tor integration, Tor Connect, bridges, circuits, New Identity, site-specific circuit controls, NoScript, fingerprinting protections, security levels, and updater.
5. Test Tor failure behavior and prove that Tor mode never falls back to direct networking, while Standard Gecko remains independent.

## Current status

The repository does not yet contain an integrated Tor Browser-derived HUGO runtime or a native HUGO browser chrome shell. The source-based architecture is selected and documented, but the upstream build and HUGO UI patch are still outstanding. Do not claim Tor functionality is implemented until those milestones pass.

Keep Windows Defender, AMSI, SmartScreen, Firewall, and certificate validation enabled. Do not claim perfect anonymity or complete leak prevention.
