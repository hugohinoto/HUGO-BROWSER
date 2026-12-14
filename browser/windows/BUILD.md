# Windows Gecko build: first engine smoke test

## Goal

Produce a locally built Windows x64 Gecko browser executable from the Mozilla Firefox source tree, then use it as the engine baseline for HUGO BROWSER customization.

This first smoke test is **not yet a branded HUGO BROWSER release**. It validates that the Gecko source can be built and launched. Do not redistribute the resulting binary until branding, notices, licensing, and packaging have been reviewed.

## Hardware and disk prerequisites

Mozilla's current Windows build guide lists:
- Windows 10 or later (Windows 11 is supported).
- 4 GB RAM minimum; 8 GB or more recommended.
- At least 40 GB free disk space.
- x64 Windows build host.

Check free disk space before downloading the source. Keep the source path short and without spaces, for example `C:\mozilla-source`.

## 1. Install MozillaBuild

Follow Mozilla's current official Windows build instructions:
https://source.firefox.dev/docs/setup/windows_build.html

Install MozillaBuild to its default path, `C:\mozilla-build`, then launch:

```bat
C:\mozilla-build\start-shell.bat
```

Run all Firefox bootstrap/build commands inside this shell.

## 2. Bootstrap Firefox source

In the MozillaBuild shell:

```bash
cd /c/
mkdir -p mozilla-source
cd /c/mozilla-source
GECKO_SOURCE_COMMIT="ddb95fa1bb32e33d7ed8c6b615d83b0fb18eadd1"
curl -L --fail -o bootstrap.py "https://raw.githubusercontent.com/mozilla-firefox/firefox/$GECKO_SOURCE_COMMIT/python/mozboot/bin/bootstrap.py"
python3 bootstrap.py
```

Choose the Firefox desktop build. If you are not changing Gecko C++/Rust internals yet, choose an Artifact Mode option when offered. Follow the bootstrap prompts and allow it to install required dependencies.
After bootstrap has cloned the source into `/c/mozilla-source/firefox`, pin the checkout to the exact Mozilla ESR commit used by this project:

```bash
cd /c/mozilla-source/firefox
git fetch --depth 1 origin ddb95fa1bb32e33d7ed8c6b615d83b0fb18eadd1
git checkout --detach ddb95fa1bb32e33d7ed8c6b615d83b0fb18eadd1
test "$(git rev-parse HEAD)" = "ddb95fa1bb32e33d7ed8c6b615d83b0fb18eadd1"
```

The pinned upstream release is Firefox ESR 153.9.0 (`FIREFOX_153_9_0esr_RELEASE`). The immutable commit SHA above, rather than the moving `main` branch or tag name alone, is the build source of record. The lock record is `browser/windows/gecko-source.lock`.

## 3. Build

After bootstrap completes, enter the cloned Firefox source directory (the exact directory is shown by bootstrap), then run:

```bash
./mach build
```

The first build downloads and compiles a large set of dependencies and may take a long time.

## 4. Launch the local build

From the Firefox source directory:

```bash
./mach run
```

This is the first Gecko smoke test. Confirm that the browser opens and can navigate to a trusted HTTPS site.

## 5. Locate the executable and package

The exact object directory depends on the generated build configuration. Inspect it with:

```bash
./mach environment
```

The built application is normally under the configured object directory's `dist/bin/firefox.exe`. Use Mozilla's packaging commands and current build output instructions rather than copying a partial set of DLLs by hand.

## 6. HUGO BROWSER work after smoke test

Once the Gecko baseline launches:
1. Establish the supported Firefox source revision and record its commit.
2. Add HUGO branding and browser-chrome changes while preserving upstream notices.
3. Implement the HUGO search surface and mode selector (hybrid default; autonomous and conversational selectable).
4. Integrate the separate HUGO AI service through a versioned HTTPS API.
5. Run navigation, tab, download, private-browsing, and security regression tests.

## Important

- Do not use GeckoView as a Windows desktop embedding shortcut; GeckoView is primarily an Android embedding technology.
- Do not disable TLS validation or weaken Gecko process isolation.
- Do not commit build outputs, user profiles, cookies, credentials, signing keys, or API secrets.
- Firefox source includes multiple licenses. Review each component's license and retain notices; do not assume the entire resulting product is Apache-2.0.
- This repository does not currently contain the Firefox source tree. The Firefox source must be bootstrapped separately as described above.


## Distribution security gate (2026-12-15)

The locally compiled `./mach package` output is an **unsigned development artifact**. It must never be used as the Firefox runtime in a distributable Portable package.

The Windows Actions workflow now obtains the official Mozilla Firefox ESR 153.9.0 x64 MSI from the Mozilla release archive, verifies its SHA-256 against Mozilla's published `SHA256SUMS`, verifies the MSI Authenticode signature, extracts it using Mozilla's documented `EXTRACT_DIR` option, and requires every extracted `.exe` (including `firefox.exe`) to have a valid Authenticode signature from Mozilla Corporation. It repeats the `firefox.exe` signature check after copying the runtime into Portable. Any failure stops the job before the Portable artifact upload step.

The source-built Gecko ZIP is retained only as an Actions artifact named `HUGO-BROWSER-Gecko-Unsigned-DevOnly`. It is not included in Portable.

Important limitation: the HUGO launcher compiled by this repository is not Authenticode-signed. The workflow reports that explicitly; Mozilla's signature on Firefox does not sign the HUGO launcher or the complete ZIP. A trusted code-signing certificate and a separately reviewed signing process are required before claiming that the whole HUGO BROWSER application is signed. The Tor runtime also has its own provenance/signature requirements and is not covered by Mozilla's signature check.

Official references:
- Firefox ESR 153.9.0 release: https://releases.mozilla.org/pub/firefox/releases/153.9.0esr/
- Mozilla checksum manifest: https://releases.mozilla.org/pub/firefox/releases/153.9.0esr/SHA256SUMS
- Mozilla MSI extraction and deployment options: https://support.mozilla.org/en-US/kb/deploy-firefox-msi-installers
- Firefox ESR 153.9 security advisory: https://www.mozilla.org/en-US/security/advisories/mfsa2026-138/
