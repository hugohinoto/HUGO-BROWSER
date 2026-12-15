# HUGO BROWSER self-contained Tor runtime

Status: implementation in progress on `feature/self-contained-tor-runtime`.

## User requirements
- No separate Tor Browser, Tor Expert Bundle, proxy, or browser installation on the user's Windows machine.
- Tor and Standard Gecko are explicit, independent modes.
- Fail-closed networking applies **only to Tor mode**. Standard Gecko keeps normal direct connectivity and is unaffected by Tor outages.
- No automatic mode switching or cross-mode state sharing.
- `main` and the already working Gecko branch remain untouched.

## Architecture
The Windows x64 test package stages the unmodified official Tor Browser runtime inside HUGO. CI downloads the pinned upstream portable package and verifies its detached OpenPGP signature against the pinned full Tor Browser Developers fingerprint before executing it on the disposable CI runner. The staged runtime is copied to a separate `TorBrowser/` directory.

HUGO launches only the upstream `Start Tor Browser.exe` entry point. It must not launch the internal Firefox executable directly or modify Tor Browser's profile, extensions, preferences, proxy configuration, bridges, circuits, or updater.

## Mode-specific networking
- **Tor mode:** Upstream Tor Browser owns networking. If Tor cannot bootstrap, Tor Browser must remain unable to browse. HUGO never falls back to direct networking or Standard Gecko. Missing runtime/launcher files stop Tor mode.
- **Standard Gecko mode:** ordinary direct internet connectivity continues. Tor startup/bootstrap/integrity failures do not block or proxy Standard Gecko.
- **Isolation:** no machine-wide firewall rule, system proxy, DNS override, or OS kill switch. No automatic mode changes.
- Tor-mode fail-closed behavior must not affect Standard Gecko or other applications.

## Implementation state
- [x] Dedicated branch created from verified Gecko branch head.
- [x] Pin Tor Browser 16.0.4 Windows x64 and official signing-key fingerprint.
- [x] Add explicit Standard Gecko / Tor mode chooser.
- [x] Tor mode launches upstream launcher only and stops on missing runtime.
- [x] Add independent CI workflow to verify, stage, and package a self-contained Tor runtime test artifact.
- [ ] Run CI and correct installer/staging issues.
- [ ] Verify clean-machine Tor launch, bootstrap, onion access, and failure behavior.
- [ ] Combine Tor runtime with existing Gecko Portable package after validation.
- [ ] Complete exact component license/source and trademark review before production redistribution.

## Release constraints
The Tor-only artifact is development/test only. Tor Project's distribution guidance notes that Tor Browser includes Firefox ESR and NoScript and recommends making corresponding source code available with redistributed bundles. Production release is blocked until source availability, notices, and branding are complete.

Keep Defender, AMSI, SmartScreen, firewall, certificate validation, and OS security controls enabled. Do not claim perfect anonymity or comprehensive leak prevention.
