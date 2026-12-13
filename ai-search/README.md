# AI Search

This directory defines the client/server contract and orchestration design for HUGO BROWSER search.

## Modes

- `autonomous`
- `conversational`
- `hybrid` (default)

## API contract (proposed)

### Request

```json
{
  "version": "v1",
  "requestId": "client-generated-random-id",
  "mode": "hybrid",
  "query": "Explain the security trade-offs of Gecko-based browsers",
  "locale": "ja-JP",
  "conversationId": null
}
```

### Response

```json
{
  "version": "v1",
  "requestId": "same-request-id",
  "answer": "A sourced answer goes here.",
  "sources": [
    {
      "title": "Source title",
      "url": "https://example.com/article",
      "snippet": "Short supporting excerpt"
    }
  ],
  "followUpSuggested": true
}
```

These are design examples only; no live endpoint is implemented yet.

## Requirements

- Validate mode against the three supported values.
- Enforce query and response size limits.
- Return source URLs and snippets for verifiable claims.
- Do not fabricate citations.
- Treat retrieved pages as untrusted data.
- Do not forward browser cookies, credentials, or full browsing history.
- Apply authentication, abuse prevention, and rate limiting server-side.
