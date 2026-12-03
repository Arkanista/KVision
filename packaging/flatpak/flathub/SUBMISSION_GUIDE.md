# Flathub Submission Guide for KVision VMS (`io.github.arkanista.KVision`)

## Before Opening the Flathub PR

1. **Push `master`, verify CI, and tag `v2.8.6`:**
   - Push `master` and wait for the `Flatpak Package` GitHub Actions workflow to pass — check the `flatpak-builder-lint` step output.
   - Create and push the release tag (`git tag -a v2.8.6 -m "KVision VMS v2.8.6" && git push origin master v2.8.6`) so the `v2.8.6` screenshot URLs referenced in `io.github.arkanista.KVision.metainfo.xml` go live.
   - Copy the exact commit SHA of that tag (`git rev-parse v2.8.6`) into `packaging/flatpak/flathub/io.github.arkanista.KVision.yml` (`tag:` and `commit:`).

## Submitting to `flathub/flathub`

1. Fork <https://github.com/flathub/flathub> on GitHub.
2. Clone your fork and create a submission branch based on **`new-pr`** (Flathub requires targeting the `new-pr` branch, NOT `master`):
   ```bash
   git clone git@github.com:<YOUR_GITHUB_USER>/flathub.git flathub-pr
   cd flathub-pr
   git checkout -b add-kvision origin/new-pr
   cp /path/to/KVision/packaging/flatpak/flathub/io.github.arkanista.KVision.yml .
   cp /path/to/KVision/packaging/flatpak/flathub/flathub.json .
   git add io.github.arkanista.KVision.yml flathub.json
   git commit -m "Add io.github.arkanista.KVision"
   git push -u origin add-kvision
   ```
3. Open a Pull Request against `flathub/flathub` base branch **`new-pr`** with title:
   `Add io.github.arkanista.KVision`

## Ready-to-Copy PR Description Template

```markdown
### Summary
Submitting **KVision VMS** (`io.github.arkanista.KVision`), a Qt5/QML/FFmpeg desktop Video Management System for viewing RTSP/ONVIF IP cameras and managing Hikvision NVR/DVR live view and archive playback.

### Architecture & Permissions Justification
* **`flathub.json` (`only-arches: ["x86_64"]`):** KVision links against the Hikvision Device Network SDK (`src/hikvision_sdk/lib/`), which is provided as x86_64 shared libraries.
* **`--socket=fallback-x11` & `--socket=wayland`:** Supports native Wayland with X11 fallback (used by Qt5/VAAPI GLX hardware decoding when running on X11).
* **`--filesystem=xdg-videos`:** Required so users can export MP4 video clips directly from NVR archive recordings into their configured Videos folder (default `~/Videos/CCTV`).
* **`--filesystem=xdg-pictures`:** Required so users can save high-resolution live/archive camera snapshots directly into their configured Pictures folder (default `~/Pictures/CCTV`).
* **`--device=dri` & `--share=network`:** Required for VAAPI hardware-accelerated video decoding and connecting to local/WAN IP cameras and NVR/DVR devices over RTSP/HTTP/SDK.

### Note on Bundled Hikvision SDK
Upstream source code (`src/`) is licensed under `GPL-3.0-or-later` and links against the prebuilt Hikvision Device Network SDK (`V6.1.9.48`) shipped in `src/hikvision_sdk/lib/`. Hikvision distributes the SDK behind a login portal without stable anonymous direct-download URLs, so `extra-data` cannot fetch it unattended.
```
