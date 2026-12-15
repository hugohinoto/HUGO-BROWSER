# Third-party notices — Tor Browser source integration

HUGO BROWSER has selected the upstream Tor Browser source tree and its official build system as the basis for a future Tor-mode build. This repository does not currently redistribute a Tor Browser binary as part of the integrated HUGO application.

Upstream projects:
- Tor Browser: https://gitlab.torproject.org/tpo/applications/tor-browser
- Tor Browser Build: https://gitlab.torproject.org/tpo/applications/tor-browser-build
- Current pinned source/build baseline: see [browser/tor-browser-upstream.lock](../browser/tor-browser-upstream.lock)

Tor Browser includes multiple third-party components, including Firefox ESR and NoScript, and each component has its own applicable license and source-distribution requirements. Preserve upstream license files, copyright notices, patches, build metadata, and corresponding source when producing or distributing a derivative build.

This notice is not a complete license inventory and does not grant permission to use Tor Project trademarks. Before publishing a HUGO-branded derivative, generate an exact component/license manifest from the selected upstream source/build revision, publish the corresponding source and build instructions, and review Tor Project trademark and redistribution requirements.

HUGO BROWSER is not an official Tor Project product and does not guarantee perfect anonymity.
