# HUGO BROWSER self-contained Tor runtime plan

Status: implementation plan approved by the project owner on 2026-12-15. This supersedes the external-installation preference in the earlier dual-runtime proposal.

## User requirement

Tor mode must work from the HUGO BROWSER distribution without asking the user to install Tor Browser, Tor Expert Bundle, a proxy, or another browser separately.

Interpret "no dependencies" as **no separately installed runtime or user-managed prerequisite**. Build-time toolchains and upstream source dependencies may still be required in CI. They must not become prerequisites on the user's Windows machine.

## Architecture decision

Use the Tor Project's Tor Browser source/build system as the security baseline and produce a self-contained, separately isolated Tor runtime as part of HUGO BROWSER's Windows distribution.

- Do not route stock Firefox/Gecko through a bundled tor.exe and call it Tor Browser.
- Do not use the deprecated SOCKS prototype.
- Do not strip Tor Browser patches, extensions, browser preferences, updater/security components, or profile behavior to make packaging easier.
- Do not inject HUGO extensions, user.js, proxy settings, or custom fingerprinting overrides into the Tor runtime.
- Keep Tor mode isolated from Standard Gecko: separate process tree, profile, cache, cookies, history, permissions, service workers, and downloads.
- Tor runtime owns Tor process lifecycle, circuits, bridges, and its browser configuration.
- HUGO may provide the outer mode selection/launch surface, but the Tor browser UI remains the upstream Tor Browser UI unless a future audited design proves an equivalent safe integration.
- No browsing content, URL, history, credentials, or tab data may be sent to HUGO AI or Standard Gecko.

## Packaging model

1. Build from pinned Tor Project source revisions using the upstream Tor Browser build system, rather than downloading an arbitrary executable at runtime.
2. Pin the Tor Browser release, source commits, build configuration, signing-key fingerprint, and provenance in reviewed metadata.
3. Keep build toolchains and source dependencies inside CI/build workers. The end-user package must contain everything required to launch Tor mode.
4. Include the complete upstream runtime payload in a clearly separated directory in the HUGO Portable package, subject to a completed license/redistribution review.
5. If redistribution is not permitted or cannot be established, stop the release and report the blocker. Do not silently substitute an external installer.
6. Verify provenance, hashes, signatures where applicable, expected versions, and required files before packaging. A locally compiled unsigned HUGO launcher must not be described as publisher-signed.
7. Do not silently fetch and execute installers or runtime binaries on the user's machine.

## Mode-specific network behavior

Fail-closed behavior applies **only while Tor mode is selected**.

- **Tor mode:** Never fall back to direct networking or Standard Gecko if Tor startup, bootstrap, integrity, or runtime checks fail. Block Tor-mode browser traffic until the Tor runtime is healthy; on failure, keep Tor-mode traffic blocked and show a clear error.
- **Standard Gecko mode:** Continue to use ordinary direct internet connectivity as before. A Tor outage, Tor bootstrap failure, or Tor runtime integrity failure must not block, proxy, or otherwise affect Standard Gecko networking.
- **Mode selection:** The user explicitly chooses Standard Gecko or Tor mode. Never switch modes automatically in either direction.
- **Isolation:** Apply Tor-mode network blocking only to the Tor-mode process/runtime and its traffic. Do not install a machine-wide firewall rule, system proxy, DNS override, or network kill switch that can affect Standard Gecko or other applications.
- **No cross-mode fallback:** A Tor-mode failure must never open a direct connection. A Standard Gecko session must never be silently routed through Tor.

## Security gates

- Never expose a Tor mode that is only stock Gecko + SOCKS.
- Keep Defender, AMSI, SmartScreen, firewall, certificate validation, and other OS security controls enabled.
- Tor mode must not report connected until the upstream Tor Browser reports a successfully bootstrapped connection through a supported, non-invasive status mechanism. If no safe status mechanism exists, show "launched; connection status is managed by Tor Browser" rather than guessing.
- Preserve Tor Browser's upstream update and security behavior. HUGO updates must not downgrade or overwrite its runtime.
- Keep Defender, AMSI, SmartScreen, firewall, certificate validation, and other OS security controls enabled.
- No claim of perfect anonymity or complete leak prevention.

## Work plan

### T0 — branch and source/build audit
- [x] Create isolated branch from the verified Gecko branch head.
- [ ] Inspect the current Tor Browser source and tor-browser-build repositories.
- [ ] Confirm the current supported Windows build target, exact pinned stable source/tag, build instructions, and artifact layout.
- [ ] Review Tor Project license notices and redistribution requirements for every shipped component.
- [ ] Record build resource requirements and determine whether GitHub-hosted Windows runners can produce the runtime or whether a supported Linux/container build pipeline is needed.

### T1 — reproducible upstream runtime build
- [ ] Add a separate CI workflow that builds the pinned Tor Browser runtime using upstream-supported build instructions.
- [ ] Do not change the existing Gecko build workflow while prototyping.
- [ ] Preserve upstream patches, extensions, defaults, and updater behavior.
- [ ] Produce a provenance manifest and hashes for all runtime artifacts.

### T2 — self-contained packaging and launcher
- [ ] Add a Tor runtime directory to a separate HUGO package variant only after T1 and licensing gates pass.
- [ ] Add a mode selector that starts the Tor Browser's supported entry point without editing its internal files or profile.
- [ ] Keep Standard Gecko and Tor process/profile boundaries separate.
- [ ] Fail closed on missing, altered, or version-mismatched files.

### T3 — validation
- [ ] Verify clean-machine launch with no separately installed Tor Browser or Tor runtime.
- [ ] Verify Tor Browser bootstrap and onion-site access.
- [ ] Verify tampered/missing runtime, blocked bootstrap, and failed integrity checks do not fall back to direct networking.
- [ ] Verify Standard Gecko still launches and browses normally.
- [ ] Verify no cross-mode state sharing.
- [ ] Review the final package contents, licenses, provenance, and update path before release.

## Current implementation state

This branch currently contains only this plan. No Tor runtime has been built or packaged yet. The existing Gecko Portable workflow and the user's working build remain unchanged. Do not merge this branch into the Gecko branch or main without explicit approval.
