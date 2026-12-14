# HUGO BROWSER — deprecated Tor prototype

<badge>Deprecated — not shipped</badge>

The scripts in this directory implement the former experimental design: stock Mozilla Firefox configured to use a locally managed Tor SOCKS listener. This is **not Tor Browser**, is not Tor Browser-equivalent, and must not be used as the project's Tor mode.

The prototype has been removed from:
- The top-level HUGO BROWSER launcher.
- The current Windows Portable packaging workflow.
- The user-facing Tor launch path.

The source is retained temporarily for historical review only. Do not call these scripts from a release launcher or package them into a user-facing build.

The approved architecture is documented in [docs/DUAL_RUNTIME_ARCHITECTURE.md](../../../docs/DUAL_RUNTIME_ARCHITECTURE.md):

- Standard mode uses a separately verified Mozilla Firefox ESR runtime.
- Future Tor mode will launch the official, signature-verified Tor Browser as a separate application.
- Tor Browser owns its own profile, preferences, extensions, proxy configuration, connection, and update mechanism.
- Signature, version, installation, or launch failures must stop safely. No direct-network or stock-Firefox-over-SOCKS fallback is allowed.

**Current status:** Standard Gecko mode only. Tor Browser integration has not yet been implemented or validated. Older Portable artifacts containing the prototype should not be used as the approved Tor mode.
