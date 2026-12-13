# Build status

## Current status — 2026-12-14

- [x] Private GitHub repository created.
- [x] Product, architecture, AI search, and security scaffold committed.
- [x] Dedicated `prototype/gecko-windows-build` branch created.
- [x] Windows Gecko build instructions added.
- [ ] Check Windows host free disk space (40 GB minimum per Mozilla guide).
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
