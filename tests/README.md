# Test strategy

## Browser tests

- Launch and clean shutdown.
- Navigate to HTTPS and local test pages.
- Back, forward, reload, and stop.
- Create, switch, and close tabs.
- Verify downloads and user-selected save locations.
- Verify private browsing does not persist private history.
- Verify browser chrome cannot be controlled by untrusted page content.

## AI search tests

- Validate all three modes and default to hybrid.
- Verify source URLs are preserved and clickable.
- Reject malformed or oversized requests.
- Handle unavailable retrieval sources and model timeouts.
- Detect conflicting source evidence and disclose uncertainty.
- Test prompt injection in retrieved page content.
- Verify no cookies, credentials, or unrelated browsing history are sent.

## Release gates

No public release until the browser builds reproducibly, core navigation tests pass, AI citations are verified, and security/privacy review is complete.
