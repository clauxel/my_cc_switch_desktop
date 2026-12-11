# CC Switch desktop downloads

Independent Windows and macOS builds of [CC Switch](https://github.com/farion1231/cc-switch), distributed by [cc-switch.org](https://cc-switch.org/download/).

## Explore cc-switch.org

[CC Switch](https://cc-switch.org/) is a hosted AI API workspace for text, coding, image and video workflows. Create and manage API keys, view request history and credit usage, and connect your applications to the models available with your plan. The homepage introduces the service, subscription options and a quick-start guide.

**[Visit the CC Switch homepage →](https://cc-switch.org/)**

The hosted API service is separate from the free, open-source desktop application. Downloading the desktop app does not require a subscription to cc-switch.org.

## Desktop builds

The application source is pinned to upstream **v4.0.52**, commit `74136b06f997d59f3f5847bb4529596e30b52ba9`. GitHub Actions checks out that exact commit, runs the upstream frontend and Rust tests, builds native installers, and checks installation and startup on Windows x64, macOS Apple Silicon and macOS Intel before publishing a release.

## Downloads

Download the installers directly from [cc-switch.org](https://cc-switch.org/download/). Files are hosted on Cloudflare. GitHub retains the build workflow and release records. The downloadable build-source archive contains the packaging scripts and workflow.

- Windows 10 or later, x64: MSI installer; Microsoft Edge WebView2 is required.
- macOS 12 or later, Apple Silicon: ARM64 DMG.
- macOS 12 or later, Intel: x64 DMG.

These are independently compiled community builds, not official upstream releases. Windows packages are not Authenticode-signed. macOS applications use an ad-hoc signature and are not Apple-notarized. The operating system may display a security warning. Official upstream downloads are also available from [farion1231/cc-switch](https://github.com/farion1231/cc-switch/releases).

The application functionality and upstream update endpoints are preserved. In-app updates, when available, come from the upstream project and use its existing signature verification. No private upstream signing keys are used. Provider accounts and API usage are separate from downloading the application.

## Build and validation

The **Desktop installers** workflow runs when packaging files are pushed to the `main` branch. It builds from the pinned upstream source with its frozen pnpm lockfile and pinned Rust toolchain. Packaging only disables generation of updater artifacts (which require the upstream private key), includes the MIT license and distribution notice, uses an ad-hoc macOS signature, and gives the Windows distribution documents HKCU registry key paths required by the upstream per-user installer.

Releases include SHA-256 checksums, the exact upstream source archive, and this repository's build scripts. Native smoke checks install the MSI or mount/copy the DMG, launch the packaged executable, verify its window and SQLite database, and uninstall/unmount afterward. Test logs and screenshots are retained with the Actions run. These checks do not claim paid provider connectivity or Apple notarization.

## License and attribution

CC Switch is copyright (c) 2025 Jason Young, licensed under the [MIT License](LICENSE). The upstream license is included in the application bundles and release. This distribution is independently maintained and is not affiliated with or endorsed by the upstream author.
