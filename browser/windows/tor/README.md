# HUGO BROWSER — Tor mode migration notice

**Status: deprecated prototype; not the approved Tor mode.**

The scripts in this directory implement the old experimental design: stock Mozilla Firefox configured to use a locally managed Tor SOCKS listener. This is not Tor Browser and must not be described or relied upon as Tor Browser-equivalent.

The approved architecture is now documented in [docs/DUAL_RUNTIME_ARCHITECTURE.md](../../../docs/DUAL_RUNTIME_ARCHITECTURE.md):

- Standard mode uses the separately verified Mozilla Firefox ESR runtime.
- Tor mode launches the official, signature-verified Tor Browser as a separate application.
- HUGO must not alter Tor Browser preferences, extensions, profile, proxy configuration, or update mechanism.
- Tor Browser owns its own Tor connection and process lifecycle.
- Signature, version, installation, or launch failures must stop safely. No direct-network or stock-Firefox-over-SOCKS fallback is allowed.

Do not use `Launch-HugoTorFirefox.ps1` as the new Tor launcher. It is retained only as a deprecated prototype pending a reviewed removal from the user-facing launch path and release package.

No runtime implementation is complete yet. The current Portable artifact is still based on the deprecated prototype and is not the approved dual-runtime release.
