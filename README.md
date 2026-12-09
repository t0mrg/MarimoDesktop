# Marimo Desktop

[![Download](https://img.shields.io/badge/Download-macOS%20app-blue?logo=apple&logoColor=white)](https://github.com/t0mrg/MarimoDesktop/releases/latest/download/MarimoDesktop.zip)
[![Latest release](https://img.shields.io/github/v/release/t0mrg/MarimoDesktop)](https://github.com/t0mrg/MarimoDesktop/releases/latest)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-black?logo=apple)

A native macOS 26 app for [Marimo](https://marimo.io) notebooks: tabs, native New/Open/Save As, a live variable browser and a Git panel.

## Requirements
- macOS 26 (Tahoe) on Apple Silicon (the released build is arm64 only)
- To build from source: a Swift 6.2+ toolchain (Command Line Tools are enough)
- `uv` (recommended: `brew install uv`) or Python 3.9+. On first launch the app builds a private venv in `~/Library/Application Support/MarimoDesktop/venv` and installs Marimo there. This needs internet access once.

## Install

**Homebrew**
```bash
brew install --cask t0mrg/tap/marimo-desktop
```
Use the full name above. If Homebrew warns that the tap is untrusted, approve this one cask first:
```bash
brew trust --cask t0mrg/tap/marimo-desktop
```

**Direct download:** get `MarimoDesktop.zip` from the [latest release](https://github.com/t0mrg/MarimoDesktop/releases/latest), unzip it, and move the app to Applications. Releases are signed with a Developer ID and notarised by Apple. macOS will show its usual "downloaded from the Internet" prompt the first time you open it.

## Build and run
```bash
scripts/build_app.sh                 # builds build/MarimoDesktop.app (ad-hoc signed)
open build/MarimoDesktop.app
```
If macOS blocks the app: `xattr -dr com.apple.quarantine build/MarimoDesktop.app`.

## Release
```bash
scripts/release.sh
```
Builds, signs, notarises and staples `build/MarimoDesktop.zip`. Needs a *Developer ID Application* certificate and a notarytool keychain profile named `marimo-notary` (`xcrun notarytool store-credentials marimo-notary`). Use `--dry-run` to check the build without either.

## Test
```bash
scripts/test.sh                              # fast, offline unit tests
MARIMO_INTEGRATION=1 scripts/test.sh         # also runs real-Marimo integration tests
```
Build products go to `~/.cache/marimodesktop-build` (override with `MD_BUILD_DIR`).

## Packages and environments
Settings (⌘,) ▸ Environments lists installed packages with versions and lets you install or uninstall them. Create named environments, or link an existing venv/conda folder. Pick the environment per notebook from the toolbar; after package changes, notebooks offer **Restart to apply**.

## Shortcuts
⌘N new · ⌘O open · ⌘S save · ⇧⌘S save as · ⌘W close tab · ⇧⌘[ / ⇧⌘] switch tab · ⌥⌘I variables · ⌘↩ commit (in Git panel)

## Project docs
SPECIFICATION.md · WORKPLAN.md · DEVLOG.md · AGENTS.md · SKILLS.md

## License
Apache License 2.0. See [LICENSE](LICENSE).
