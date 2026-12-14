# HUGO BROWSER

A Windows Gecko/Firefox-based browser project with an AI-first hybrid-search direction.

> Status: experimental integration prototype. The repository contains a verified Tor runtime workflow and a launcher that starts Firefox with a dedicated Tor-routed profile. It is not yet a fully branded native browser application or a Tor Browser-equivalent privacy product.

## Product direction

- **Engine:** Mozilla Gecko / Firefox desktop.
- **Initial platform:** Windows x64.
- **Search:** Hybrid AI search by default, with autonomous and conversational modes planned.
- **Interface:** Dark futuristic UI with restrained cyan / electric-blue accents.
- **Privacy:** Tor integration prototype; strict privacy hardening and leak prevention remain in progress.
- **AI backend:** Separate HUGO AI service, accessed through a versioned API.

## Try the Tor-integrated launcher

The current launcher expects this folder layout:

```text
HUGO-BROWSER/
  Start-HUGO-BROWSER.cmd
  Start-HugoBrowser.ps1
  Browser/                 # Extracted Windows Gecko/Firefox package
    firefox.exe
    ...
  Tor/                     # Extracted, signature-verified Tor runtime artifact
    .../tor.exe
  browser/windows/tor/     # Tor management PowerShell scripts from this repo
```

Double-click `Start-HUGO-BROWSER.cmd`. It locates `firefox.exe`, starts the managed Tor daemon, verifies a real HTTPS request through Tor (`IsTor=true`), and only then launches Firefox with a temporary SOCKS5 remote-DNS profile. Tor is stopped when the browser process exits.

You can also specify paths explicitly:

```powershell
.\Start-HugoBrowser.ps1 -BrowserRoot "D:\HUGO-BROWSER\Browser" -TorRoot "D:\HUGO-BROWSER\Tor"
```

## Important security limitations

- This is an experimental Tor-routed Firefox wrapper, **not** the Tor Browser.
- A successful Tor route test proves the test request used Tor; it does not prove every Gecko request is proxied.
- An OS-level firewall kill switch and comprehensive direct-connection blocking are not implemented yet.
- Fingerprinting resistance, browser-internal traffic, DNS, IPv6, WebRTC, crash recovery, and leak behavior still require dedicated validation.
- Do not use this prototype as a guarantee of anonymity or for high-risk activity.

## Phase 0 audit

The current repository/source findings and the baseline verification matrix are recorded in [docs/PHASE0_AUDIT.md](docs/PHASE0_AUDIT.md). This is an audit report, not a runtime security certification.

## Privacy architecture

See [Gecko privacy protection architecture](docs/GECKO_PRIVACY_ARCHITECTURE.md) for the Shields-inspired Gecko design, the separate Tor Browser mode, licensing rules, and release security gates. This is a design document; it does not mean these protections are already implemented.

## Repository layout

- `docs/` — architecture, product requirements, security and development notes.
- `browser/` — Gecko integration investigation and Tor runtime scripts.
- `ai-search/` — hybrid search contracts and orchestration design.
- `security/` — threat model and security requirements.
- `tests/` — test strategy and future automated tests.

## Licensing

Do not assume the entire project can be licensed under Apache-2.0 without reviewing Mozilla source licensing and bundled dependencies. Firefox source contains files under multiple licenses, including MPL-2.0. Preserve all upstream notices and comply with each component's applicable license.
