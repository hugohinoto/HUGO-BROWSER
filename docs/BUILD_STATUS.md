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
- [x] Pin Firefox ESR 153.9.0 source revision: `ddb95fa1bb32e33d7ed8c6b615d83b0fb18eadd1` (`FIREFOX_153_9_0esr_RELEASE`), recorded in `browser/windows/gecko-source.lock`. ESR 140 is end-of-support.
- [ ] Complete a successful build from the pinned source and archive provenance/artifact hashes.
- [ ] Validate proposed privacy preferences against the pinned Gecko revision.
- [ ] Establish and execute the standard/private/Tor privacy regression matrix.
- [ ] Implement Gecko-native ETP/HTTPS-Only controls only after the baseline is recorded.

The audit changed documentation only. No browser runtime, Tor launcher, Defender/AMSI settings, or `main` branch files were changed. Documentation-only commits do not produce a browser build or prove runtime behavior.


## Signed Firefox runtime gate — 2026-12-15

- [x] Update the Gecko source pin to supported Firefox ESR 153.9.0.
- [x] Keep the locally compiled Gecko package separate as `HUGO-BROWSER-Gecko-Unsigned-DevOnly`.
- [x] Download the official Mozilla ESR 153.9.0 x64 MSI for Portable assembly.
- [x] Verify the MSI against Mozilla's published SHA-256 manifest.
- [x] Require a valid Mozilla Corporation Authenticode signature on the MSI and every extracted Firefox executable.
- [x] Re-check the packaged `firefox.exe` signature after copying it into Portable.
- [x] Fail the job before Portable artifact upload if any signature/hash/version check fails.
- [ ] Run the updated GitHub Actions workflow and inspect the complete logs before using any artifact.
- [ ] Confirm F-Secure DeepGuard behavior on a separately verified test package; do not bypass or allow the earlier blocked binary.
- [ ] Obtain and configure a trusted code-signing certificate before claiming the HUGO launcher or complete HUGO BROWSER package is signed.

The Mozilla signature check covers the Firefox runtime only. The HUGO launcher is still locally compiled and unsigned; Tor runtime provenance/signature checks are separate. The Portable ZIP itself is not Authenticode-signed.


## Approved dual-runtime architecture — 2026-12-15

- [x] Decide on two separate modes: standard Mozilla Gecko and official Tor Browser.
- [x] Add `docs/DUAL_RUNTIME_ARCHITECTURE.md` defining separate runtimes, security boundaries, provisioning, verification, UI, migration, and release gates.
- [ ] Audit and remove the experimental stock-Firefox-over-SOCKS launcher from all user-facing paths and release artifacts.
- [ ] Pin and independently verify the Tor Browser Developers OpenPGP signing-key fingerprint and target stable release metadata.
- [ ] Confirm current official Windows installer behavior, installation layout, supported launch entry point, and licensing/distribution terms.
- [ ] Implement signature-verified Tor Browser provisioning using the official installation flow and explicit user consent.
- [ ] Add separate-mode UI and verify no cross-mode profile/state sharing.
- [ ] Test fail-closed behavior: missing, invalid, or unlaunchable Tor Browser must never fall back to direct networking or stock Firefox-over-SOCKS.
- [ ] Validate the official Tor Browser runtime remains unmodified, including preferences, extensions, profile, connection flow, and updater.

The architecture decision does not change runtime code. The current Portable artifact still contains the experimental SOCKS-routed Firefox launcher and is not the new approved Tor mode. Do not use it as a Tor Browser replacement. All changes remain on `feature/gecko-shields-privacy`; `main` is untouched.
