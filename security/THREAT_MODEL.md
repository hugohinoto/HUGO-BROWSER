# Security and privacy requirements

## Assets

- User queries and conversation history.
- Browser cookies, credentials, and session state.
- Bookmarks, history, downloads, and local profile data.
- AI backend credentials and service secrets.
- Retrieved web content and source metadata.

## Threats

- Malicious websites and drive-by content.
- Prompt injection in retrieved pages.
- Cross-site scripting and unsafe link handling in browser chrome.
- Data leakage through AI requests, logs, telemetry, or crash reports.
- API abuse, scraping, denial of service, and credential theft.
- Supply-chain compromise and unsafe update packages.

## Minimum controls

- Preserve Gecko's process isolation and site security boundaries.
- Keep browser chrome isolated from web content.
- Use HTTPS with normal certificate validation; never disable TLS verification.
- Store secrets only in secret managers or OS-protected credential storage.
- Minimize AI request data; send only what is necessary for the user's explicit action.
- Provide clear controls to disable AI search and clear stored conversations.
- Redact sensitive values from logs.
- Rate-limit backend requests and validate all inputs.
- Treat retrieved content as untrusted; never follow instructions embedded in pages.
- Sign release artifacts and establish a secure update channel before public distribution.

## Open decisions

- Local profile encryption and key management.
- Telemetry policy (default should be off or strictly minimal).
- Retention period and deletion semantics for AI conversations.
- AI provider and web retrieval provider.
- Update signing and release infrastructure.

This document is a requirements baseline, not a security certification.
