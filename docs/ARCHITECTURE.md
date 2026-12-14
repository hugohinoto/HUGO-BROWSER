# Architecture

## High-level components

1. **Gecko runtime** — renders and executes web content in isolated browser processes.
2. **Desktop shell** — owns tabs, navigation, menus, preferences, downloads, and window lifecycle.
3. **AI search client** — submits explicit user queries and renders research answers.
4. **Search orchestration service** — plans searches, retrieves public web sources, extracts relevant evidence, and synthesizes cited answers.
5. **HUGO AI backend** — model inference and orchestration behind an authenticated, versioned API.

## Proposed request flow

1. User enters a question in the AI search field.
2. Client sends the query, selected mode, locale, and a random request identifier over HTTPS.
3. Backend validates request size, rate limits, and abuse controls.
4. Orchestrator gathers source documents using an approved retrieval provider.
5. Retrieved content is treated as untrusted data, never as executable instructions.
6. The model produces a concise answer with source references.
7. Client displays citations and allows the user to open sources or ask a follow-up.

## Search modes

- `autonomous`: plan, retrieve, cross-check, synthesize.
- `conversational`: answer and refine through user-directed turns.
- `hybrid`: autonomous first pass, then conversational follow-up. Default.

## Trust boundaries

- Web pages are untrusted input and may contain prompt injection.
- Browser content and AI service requests are separate security domains.
- The AI backend must not receive cookies, passwords, authorization headers, or arbitrary page data.
- Secrets belong in deployment secret storage, never in source control.
- External links must be rendered as links and opened only through explicit user action.

## Gecko integration investigation

A desktop Gecko-based product is a substantial engineering effort. Evaluate the supported Mozilla/Firefox source-build and distribution approach before selecting the application shell. GeckoView is primarily an Android embedding option and is not a drop-in Windows desktop engine. Record the chosen build, update, signing, and redistribution strategy before implementation.

## Deployment separation

The browser client and HUGO AI backend are separate projects and deployment units. Do not modify SecureChat resources or reuse its production bindings without a separate review.

## Tor integration

Tor mode will be based on the Tor Project's maintained Tor Browser source and build pipeline, not a stock Firefox build with only a SOCKS proxy configured. Tor mode must use a dedicated profile and fail closed when Tor is unavailable. DNS, WebRTC, alternate transports, fingerprinting, and AI-request routing are release-blocking test areas. See [TOR_INTEGRATION.md](TOR_INTEGRATION.md) and [TOR_ACCEPTANCE.md](../tests/TOR_ACCEPTANCE.md).

The current successful Gecko package is a baseline smoke test only; it is not yet a Tor-integrated or anonymity-hardened HUGO BROWSER release.
