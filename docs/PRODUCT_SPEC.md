# Product specification

## Vision

HUGO BROWSER is a desktop browser where AI is the primary way to discover and understand web information, while ordinary web navigation remains available.

## Confirmed product decisions

- Project name: HUGO BROWSER.
- Initial target: Windows 11.
- Browser foundation: Gecko / Mozilla Firefox technology.
- Search default: Hybrid AI search.
- Search modes must be user-selectable:
  - Autonomous: AI plans and performs multi-page research, then synthesizes an answer.
  - Conversational: user and AI refine the question through follow-up turns.
  - Hybrid: autonomous research followed by conversational exploration. This is the default.
- Visual direction: futuristic dark interface, navy/black surfaces, cyan and electric-blue accents.

## Core browser capabilities

1. Tabs and multiple windows.
2. Address bar and direct URL navigation.
3. Back, forward, reload, stop.
4. Bookmarks and browsing history with user controls.
5. Download management.
6. Private browsing with clear separation from persistent history.
7. Accessible keyboard navigation and responsive layouts.

## AI search experience

- Search field accepts natural-language questions.
- Results are synthesized answers with source titles, URLs, and evidence snippets.
- Users can open sources directly.
- Users can ask follow-up questions.
- The selected search mode is visible and can be changed at any time.
- AI must distinguish sourced facts from inference and disclose when sources are unavailable or conflicting.

## Non-goals for the first milestone

- Building a new browser engine from scratch.
- Claiming Chromium/Firefox extension compatibility before testing.
- Uploading full browsing history or page contents to an AI service by default.
- Automatic publication or deployment of the AI backend.

## Release principles

Security, privacy, accessibility, and browser stability take priority over visual effects or feature count.
