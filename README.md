# HUGO BROWSER

A Gecko-based desktop browser with AI-first hybrid search.

> Status: early planning / architecture scaffold. This repository does not yet contain a working browser engine or a production-ready AI search service.

## Product direction

- **Browser engine:** Mozilla Gecko / Firefox codebase (desktop integration path to be validated).
- **Initial platform:** Windows 11.
- **Search experience:** Hybrid AI search, combining autonomous web research with conversational follow-up.
- **Interface:** Dark futuristic UI with restrained cyan / electric-blue accents.
- **AI backend:** Separate HUGO AI service, accessed through a versioned API.
- **Security:** Explicit trust boundaries, secure transport, minimal data retention, and no secrets committed to Git.

## Repository layout

- `docs/` — architecture, product requirements, security and development notes.
- `browser/` — Gecko integration investigation and desktop application work.
- `ai-search/` — hybrid search contracts and orchestration design.
- `security/` — threat model and security requirements.
- `tests/` — test strategy and future automated tests.

## Development status

This is an architecture scaffold, not a functioning browser. Gecko integration, AI provider integration, browsing/search UI, and security controls must be implemented and tested before release.

## Licensing

Do not assume this entire project can be licensed under Apache-2.0 without reviewing Mozilla source licensing and any bundled dependencies. Mozilla Firefox source contains files under multiple licenses, including MPL-2.0. Keep notices and comply with each component's applicable license.
