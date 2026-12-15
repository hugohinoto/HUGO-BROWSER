# Tor Browser upstream-base integration

Status: source-baseline decision and migration scaffold. This is **not yet a completed HUGO browser fork or a passing Windows build**.

## Decision

HUGO BROWSER will be based on the existing Tor Browser source tree and its official build system. We will not recreate Tor, the browser engine, Tor connection management, New Identity, site circuits, Tor Connect, or fingerprinting defenses ourselves.

The starting point is the stable Tor Browser 16.0.4 source release, with its corresponding Tor Browser Build release tag recorded in `browser/tor-browser-upstream.lock`. This is a reproducible starting pin, not a promise to remain on 16.0.4: security updates must be reviewed and adopted promptly.

Upstream references:
- Tor Browser source: https://gitlab.torproject.org/tpo/applications/tor-browser
- Tor Browser build system: https://gitlab.torproject.org/tpo/applications/tor-browser-build
- Tor Browser 16.0.4 release notes: https://blog.torproject.org/new-release-tor-browser-1604/
- Build instructions mirror (including release and Windows x64 targets): https://github.com/tor-actions/tor-browser-build

## What "based on Tor Browser" means

1. Start from the upstream Tor Browser source revision and patch set, not an ordinary Firefox binary.
2. Use the upstream `tor-browser-build` machinery and dependency definitions to build the Windows x64 product.
3. Keep Tor daemon integration, Tor Connect, bridge handling, circuit behavior, New Identity, NoScript, browser hardening, fingerprinting defenses, and updater behavior upstream-owned.
4. Keep HUGO changes as a small, auditable patch series over upstream. Do not disable or silently replace upstream protections.
5. Maintain an explicit upstream revision, build tag, component versions, source provenance, and license/source notices.
6. Only after an upstream-derived build passes baseline tests, add HUGO branding and UI changes in the browser chrome layer.

## HUGO product architecture

- **Tor mode:** a Tor Browser-derived HUGO build. The Tor Browser codebase remains the actual browser and owns Tor networking.
- **Standard mode:** the existing Gecko build remains a separate product/runtime and keeps direct networking.
- Profiles, cookies, history, cache, permissions, service workers, credentials, downloads, and session state are never shared between modes.
- Tor mode must not fall back to Standard Gecko or direct networking if Tor fails. Standard mode must remain unaffected by Tor outages.
- No system-wide proxy, DNS override, firewall rule, or kill switch is introduced by this integration.
- HUGO AI must not inspect or receive Tor-mode URLs, history, page contents, cookies, or credentials.

## Current repository limitation

The repository currently has a working Gecko build workflow and a small launcher, but no native HUGO desktop browser chrome/application shell to merge with Tor Browser. The old launcher-only approach is therefore retired: launching an unmodified Tor Browser beside HUGO is not the requested integrated product.

The first real implementation milestone is an upstream Tor Browser source/build baseline. The next milestone is to apply HUGO branding and UI changes as a narrow patch set to Tor Browser's existing browser chrome. Do not claim that milestone is complete until the source fork, build, and runtime tests exist.

## Build constraints

The upstream build system is Linux-hosted and uses containerized builds. It documents the Windows x64 target as `torbrowser-windows-x86_64` and the release channel as `torbrowser-release`. The combined target is selected through the upstream Makefile/RBM configuration; do not substitute a Windows runner that merely downloads and repackages the portable installer.

A hosted GitHub runner may not have enough disk, RAM, or execution time for a full reproducible Tor Browser build. Before enabling an expensive CI job, establish runner capacity and a repeatable upstream build in an isolated Linux environment. Never weaken Windows Defender, AMSI, SmartScreen, Firewall, or certificate validation to make the build pass.

## Release and security gates

- Verify the pinned Tor Browser source/build tag and component revisions.
- Build an unmodified upstream baseline first; record build logs and artifact hashes.
- Compare behavior against official Tor Browser: bootstrap, Tor check, onion sites, New Identity, New Tor Circuit for this Site, bridges, security levels, NoScript, updater, and failure handling.
- Apply HUGO changes only after the baseline passes; review the complete patch diff against upstream.
- Test Tor failure and network isolation without allowing a direct fallback. Test that Standard Gecko still works independently.
- Preserve upstream update/security patch cadence. A pinned version is for reproducibility, not for delaying security updates.
- Publish corresponding source, third-party notices, trademarks disclaimer, provenance, and build instructions before distribution.
- Do not claim perfect anonymity or comprehensive leak prevention.

## Retired approach

The previous Windows launcher that selected between Gecko and a separately bundled official Tor Browser has been removed from this branch's implementation path. A wrapper is not a Tor Browser-derived HUGO browser. The old SOCKS-routed stock-Firefox prototype is also not an acceptable Tor mode.
