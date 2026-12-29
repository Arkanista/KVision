# KVision Workspace Rules & Agent Guide

## Core Workspace Rules
* **GitHub Descriptions, Changelogs & Commits**: All GitHub release descriptions, tags, commit messages, PRs, and changelog files (`CHANGELOG.md`, `packaging/arch/changelog`, `debian/changelog`) must be in **English only**. Do not mix Polish and English in GitHub-facing or changelog descriptions.
* **GitHub Release & Automated Tag Workflow (`vX.Y.Z`)**: Releases are automated via [release-tag.yml](../.github/workflows/release-tag.yml) and [tools/generate_release_notes.py](../tools/generate_release_notes.py). To publish a new version `X.Y.Z`, follow these steps:
  1. Write English release notes in [CHANGELOG.md](../CHANGELOG.md) under the exact heading format `## [X.Y.Z] - YYYY-MM-DD` (plus matching English entries in `debian/changelog`, `packaging/arch/changelog`, localized in-app changelog entries in [src/OptionsPanel.qml](../src/OptionsPanel.qml) via [tools/translate_ts.py](../tools/translate_ts.py), and updated feature descriptions in [docs/FEATURES.md](../docs/FEATURES.md)).
  2. Bump version references with `./tools/bump_version.sh <X.Y.Z>`.
  3. Commit, create annotated tag `vX.Y.Z` with a concise English summary of the top 1–3 new features/changes in its title (`git tag -a vX.Y.Z -m "KVision VMS vX.Y.Z - <Short Feature Summary>"`, keeping the tag name itself strictly `vX.Y.Z` so update checks, download URLs, and Nix Flakes continue to work), and push (`git push origin master vX.Y.Z`).
  4. CI automatically builds and attaches all packages (Windows `.exe`/`.zip`, `.AppImage`/`.zsync`, `.flatpak`, Arch `.pkg.tar.zst`, Debian/Ubuntu `.deb`, Fedora/EL `.rpm`, and `version.json`), sets the GitHub Release title from the annotated tag's first line (`KVision VMS vX.Y.Z - <Short Feature Summary>`, falling back to `KVision VMS vX.Y.Z` if untitled), extracts the `## [X.Y.Z]` section from `CHANGELOG.md`, and generates all download links + NixOS Flakes (`docs/INSTALL.md#nixos--nix-flakes-x86_64-linux`). Wait for CI to finish cleanly and verify the published release/assets without manually rewriting CI-generated notes unless fixing an error.
* **Localization & Translations (`LNG_XXXXX` / `.ts`) — Token-Saving Rule**: **NEVER** translate UI strings or in-app changelog entries into the 20+ target languages manually inside your LLM context/response. Always use Google Translate API via the reusable script [`tools/translate_ts.py`](../tools/translate_ts.py) (e.g., `python3 tools/translate_ts.py --id LNG_XXXXX --en "..." --pl "..." --compile` or `--json ... --compile`) to populate all 23 `.ts` language files and compile `.qm` binaries.
* **Version Bumping — Token-Saving Rule**: Whenever bumping the application version for a release commit, **always** run `./tools/bump_version.sh <X.Y.Z>` first to automatically update `CMakeLists.txt`, `packaging/arch/PKGBUILD`, `packaging/rpm/kvision.spec`, `README.md`, `docs/INSTALL.md`, and `kvision.rc` instead of editing version strings and download links manually.
* **CI Monitoring — Token-Saving Rule**: **NEVER** stream raw `gh run watch` tables into tool output (polling every 3s dumps tens of KB of redundant logs). Whenever waiting for a CI run (e.g., before finalizing a tag release or when verifying a CI fix), always silence the watch output and print only a compact per-job summary at the end: `gh run watch <id> -R Arkanista/KVision --exit-status >/dev/null 2>&1; gh run view <id> -R Arkanista/KVision --json jobs --jq '.jobs[] | "\(.name): \(.conclusion)"'`. Do not auto-watch CI on every push unless verifying CI changes or preparing a release tag.
* **Local Pacman Package Output Directory**: Always output locally built Arch/pacman packages (`.pkg.tar.zst`) to `dist/` (e.g. `PKGDEST="$PWD/dist"`), which is gitignored. Never drop built packages into `packaging/arch/` (keep only source files like `PKGBUILD` and `changelog` there).
* **Knowledge Base Maintenance (`.agents/`)**: Keep `.agents/` (`CODEBASE_MAP.md`, `ARCHITECTURE.md`, `CONFIG_SCHEMA.md`, `DATA_FLOWS.md`, `DEVELOPMENT_GUIDE.md`, `THEMING_GUIDE.md`, `QML_MAP.md`) in sync when adding new C++ classes, QML windows, `QSettings` keys, CLI flags, or preparing a release.
* **Feature Reference Maintenance (`docs/FEATURES.md` & `README.md`)**: Whenever adding, modifying, or removing user-facing features, settings, UI controls, or workflows (and before every release), always update [docs/FEATURES.md](../docs/FEATURES.md) — and the Highlights summary in [README.md](../README.md) when major capabilities change — so public feature documentation never drifts behind the application.
* **Code Style & Structure**: Follow modern Qt/C++ (C++17) idioms. Keep QML code declarative and separate business logic into C++ classes where appropriate.
* **Modular Architecture & Incremental Extraction (Small, Testable Units)**: Always build new features and non-trivial logic as small, focused, single-responsibility modules instead of growing legacy monolithic files ([OptionsPanel.qml](../src/OptionsPanel.qml), [PlaybackWindow.qml](../src/PlaybackWindow.qml), [RootWindow.qml](../src/RootWindow.qml), [Player.qml](../src/Player.qml), [hikvisionarchiveplayer.cpp](../src/hikvisionarchiveplayer.cpp)):
  * **C++ Logic**: Isolate state machines, parsers, caches, and policy logic into small, SDK/UI-independent C++ classes (like `PlaybackScrubber`, `PreviewFrameCache`, `ConfigBackup`, `IpAccessControl`, `WindowPlacement`) and add standalone unit tests for them (`src/qmlav/src/tests/` or `tests/` under `KVISION_BUILD_TESTS`).
  * **QML Components**: Extract self-contained UI sections, dialogs, settings pages, and motion/interaction controllers into dedicated `.qml` files (like `TimelineGlide.qml`, `SettingsCard.qml`, `MainTopBarDock.qml`) and register every new file in [kvision.qrc](../kvision.qrc) and [.agents/QML_MAP.md](../.agents/QML_MAP.md).
  * **Incremental Cleanup**: When substantially modifying an area inside a legacy monolithic file, opportunistically extract that self-contained block into its own module rather than attempting risky big-bang rewrites.
* **Theme Isolation & Declarative Tokens (No Hardcoded Theme Exceptions)**: Keep themes strictly decoupled from UI components (QML, C++, and `src/remote.html`). **NEVER** scatter hardcoded theme-ID checks (e.g. `Theme.currentThemeId === "cloud-light"`, `isLight`, `isCloud`) or chains of theme-specific `if`/ternary branches inside UI files to patch colors, spacing, borders, icons, or visibility for individual themes. Express all visual and layout variations declaratively as semantic tokens inside [`ThemePresets.js`](../src/imports/CCTV_Viewer/Themes/ThemePresets.js) (exposed through [`Theme.qml`](../src/imports/CCTV_Viewer/Themes/Theme.qml)), icon packs in [`TopBarIcons.js`](../src/imports/CCTV_Viewer/Themes/TopBarIcons.js), or swapped top-level components via `Loader` (e.g. `Theme.topBarMainComponent`), so components bind directly to `Theme.<token>` and modifying or adding a theme requires editing theme presets rather than branching across the codebase. Avoid piling up one-off per-theme boolean flags; prefer clean, reusable semantic tokens defined consistently across presets.
* **Mandatory Windows Build & Cross-Platform Verification (`MSVC` / `_WIN32`)**: Every C++, QML, and CMake change **MUST** be verified to ensure it does not break the Windows x64 (`MSVC 2022`) compiler or Windows runtime behavior:
  * **Platform-Specific Headers & APIs**: Never include Linux/POSIX-only headers (e.g., `<unistd.h>`, `<malloc.h>`, `<sys/resource.h>`, `<sys/utsname.h>`) or call Linux-specific functions (`malloc_trim`, `/proc/*` reads) without guarding them inside `#ifndef _WIN32 ... #endif` (or `#ifdef _WIN32 ... #else ... #endif`).
  * **MSVC Compiler Compatibility**: Avoid GCC/Clang-only extensions (such as VLAs, statement expressions, or unguarded `__attribute__`). Ensure all standard integer/string types and lambdas conform to strict MSVC C++17 rules.
  * **Cross-Platform Paths & `QSettings`**: Always use `QSettings::IniFormat` on both Linux and Windows. Never strip `"file://"` using fixed string offsets like `.substring(7)` (which leaves a leading `/` before drive letters like `/C:/...` on Windows) or concatenate `"file://" + path` directly; always use `Context.urlToLocalFile()`, `Context.pathToUrl()`, and `Context.sanitizePlatformPath()`.
  * **CMake Changes**: Any changes to `CMakeLists.txt` or `src/qmlav/CMakeLists.txt` must preserve the `if(WIN32)` / `else()` branches and Windows SDK/FFmpeg linking rules.
* **Mandatory Pre-Commit Cross-Platform, Visual & Packaging Checklist**: **Before every `git commit` or `git push` to GitHub**, agents **MUST** audit the full diff against these three checks and fix any issues (or flag unverified platform runtime assumptions):
  * **Windows Safety**: Verify C++ changes compile cleanly under MSVC C++17 without Linux-only headers/APIs, verify all new QML/JS/SVG/translation files are registered in `kvision.qrc`, and verify any QML imports or Qt modules used exist in [build-windows.yml](../.github/workflows/build-windows.yml) (`qtbase`, `qtdeclarative`, `qtmultimedia`, `qttools`, `qttranslations`, `qtsvg`, `qtquickcontrols2`, `qtquickcontrols`, `qtgraphicaleffects`).
  * **Visual Parity (Windows vs Linux)**: Verify UI changes look consistent on both Windows and Linux: keep `Style=Compact` in [qtquickcontrols2.conf](../qtquickcontrols2.conf), use `Compact` theme controls or explicit dark `background:`/`contentItem:` overrides (avoid platform-native chrome), prefer vector `.svg` / inline SVG icons over OS-dependent emojis, verify any special Unicode symbols render cleanly with Windows font fallback (`DejaVu Sans Condensed` is Linux-only; Windows falls back to `Segoe UI`), and anchor modal dialogs cleanly (e.g. `parent: Overlay.overlay`) so scrolling does not shift popups.
  * **Package Integrity & No Conflicts**: Verify `CMakeLists.txt` `install()` destinations, [kvision.qrc](../kvision.qrc), [packaging/arch/PKGBUILD](../packaging/arch/PKGBUILD), [debian/control](../debian/control), and [tools/build_appimage.sh](../tools/build_appimage.sh) do not introduce unpackaged assets, missing runtime dependencies, or filesystem path collisions with system libraries or other packages (`.pkg.tar.zst`, `.deb`, `AppImage`, Windows `.zip`).

---

## AI Agent Knowledge Base Index

To understand the architecture and locate relevant files quickly, refer to the following documentation in the `.agents/` directory:

1. [**Architecture Overview**](../.agents/ARCHITECTURE.md)
   * High-level system overview (C++ Core + Qt/QML UI).
   * Process model: Main process vs Auxiliary multi-monitor processes (`--auxiliary`).
   * Multimedia architecture: `QmlAV` (FFmpeg-based) and `Hikvision SDK / ISAPI`.
   * Configuration, state management, and multi-process hot-reloading (`QSettings` / `QFileSystemWatcher`).
   * Memory management and background cleanup (`trimMemory()`).

2. [**Codebase Map & API Reference**](../.agents/CODEBASE_MAP.md)
   * Detailed breakdown of all C++ classes, QML components, and project directories.
   * File-by-file responsibilities and key methods/properties.

3. [**Data Flows & Lifecycles**](../.agents/DATA_FLOWS.md)
   * Live streaming pipeline (RTSP / SDK / FFmpeg).
   * Archive search, playback, and timeline synchronization.
   * Video export / download pipeline (ISAPI / SDK -> FFmpeg MP4 remuxing).
   * NVR status & health monitoring background loop.
   * Multi-window configuration sync.

4. [**Configuration Schema & Dictionary**](../.agents/CONFIG_SCHEMA.md)
   * Exhaustive dictionary of all `QSettings` keys, sections, types, and defaults.
   * JSON schemas for dynamic configurations (`recordersJson`, `models`).

5. [**Development Guide & SDK Gotchas**](../.agents/DEVELOPMENT_GUIDE.md)
   * Domain rules: Hikvision NVR logical vs physical channel calculation (`byStartDChan`).
   * Thread safety and callback guidelines for `libhcnetsdk.so`.
   * Audio PCM format adaptation and memory management (`malloc_trim`).
   * Build, run, and diagnostic commands cheat-sheet.

6. [**Theming & Layout Authoring Guide**](../.agents/THEMING_GUIDE.md)
   * Declarative theme engine architecture (`ThemePresets.js`, `Theme.qml`, `ThemeIcon.qml`, `ThemedWindow.qml`).
   * Complete token dictionary for colors, badge borders/styles, SVG icon roles, typography, metrics, and top bar layout (`dock` vs `fullwidth`, `overlay` vs `push`).
   * Step-by-step guide and blueprint for creating neutral gray (dark/light) themes.

7. [**QML File Map & Section Landmarks**](../.agents/QML_MAP.md)
   * **"Where Is X?" quick lookup** and complete catalog of all 50 QML/JS files (44k lines).
   * Exact line landmarks for large files (`OptionsPanel.qml`, `RootWindow.qml`, `PlaybackWindow.qml`, `Player.qml`, `ViewportsLayout.qml`, `NvrSettingsPanel.qml`, `RecorderCard.qml`). **Check this map first before scanning whole QML files.**
