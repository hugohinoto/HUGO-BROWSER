# Browser implementation

No browser runtime is implemented in this directory yet.

## Initial engineering investigation

1. Select and pin a Mozilla Firefox source revision.
2. Review the Mozilla build instructions and supported Windows toolchain.
3. Establish a reproducible local build on Windows 11.
4. Determine the supported route for branding, UI customization, packaging, updates, and code signing.
5. Keep upstream changes isolated and document every patch.
6. Add smoke tests for navigation, tabs, downloads, private browsing, and process isolation.

Do not replace Gecko with WebView2 or Chromium without an explicit product decision.
