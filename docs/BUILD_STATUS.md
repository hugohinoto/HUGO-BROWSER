# Build status

## Current status — 2026-12-14

- [x] Private GitHub repository created.
- [x] Product, architecture, AI search, and security scaffold committed.
- [x] Dedicated `prototype/gecko-windows-build` branch created.
- [x] Windows Gecko build instructions added.
- [x] Add a GitHub Actions Windows runner preflight workflow (checks free disk, RAM/CPU, and Mozilla build guide reachability).
- [ ] Review the preflight run and confirm whether the hosted runner has enough disk for Gecko.
- [ ] Install/update MozillaBuild.
- [ ] Bootstrap Firefox source.
- [ ] Complete first Gecko build.
- [ ] Launch and verify the local executable.
- [ ] Apply HUGO Browser branding and UI.
- [ ] Integrate AI hybrid search.
- [ ] Package a HUGO-branded test EXE and run regression tests.

## Why no EXE is attached yet

A real Gecko-based Windows executable must be compiled from Mozilla's large Firefox source tree using the supported Windows toolchain. The GitHub repository currently contains HUGO BROWSER project scaffolding, not the Gecko engine source or compiled Windows artifacts. A placeholder executable would not satisfy the product requirement, so it is intentionally not presented as a working browser.

Official build guide: https://source.firefox.dev/docs/setup/windows_build.html

## Gecko privacy work — 2026-12-15

- [x] Create isolated `feature/gecko-shields-privacy` branch from the Tor integration work.
- [x] Add the Gecko privacy architecture proposal.
- [x] Audit current repository state and document Phase 0 findings in `docs/PHASE0_AUDIT.md`.
- [x] Pin Firefox ESR 140.17.0 source revision: `6fed6a98fa2b24fe2dcb9bd3e7f13569ce24aeea` (`FIREFOX_140_17_0esr_RELEASE`), recorded in `browser/windows/gecko-source.lock`.
- [ ] Complete a successful build from the pinned source and archive provenance/artifact hashes.
- [ ] Validate proposed privacy preferences against the pinned Gecko revision.
- [ ] Establish and execute the standard/private/Tor privacy regression matrix.
- [ ] Implement Gecko-native ETP/HTTPS-Only controls only after the baseline is recorded.

The audit changed documentation only. No browser runtime, Tor launcher, Defender/AMSI settings, or `main` branch files were changed. Documentation-only commits do not produce a browser build or prove runtime behavior.
