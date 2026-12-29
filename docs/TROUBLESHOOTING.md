[← Back to README](../README.md)

# Network, Troubleshooting & Optimization

## 🌐 Remote Recorders (WAN / NAT / Internet) & Port Forwarding Guide

> [!WARNING]
> **Security Best Practice — Prefer a VPN Over Opening NVR Ports:**
> * Exposing DVR/NVR ports (`8000` SDK, `554` RTSP, `80`/`443` HTTP) directly to the public Internet is strongly discouraged — even if vendor "Stream Encryption" is enabled. Encrypting the media payload alone does not protect the recorder's exposed web server, RTSP daemon, SDK listener, or login surface against unauthenticated firmware exploits, *Illegal Login Lock* DoS attacks, or closed-source vendor implementation bugs.
> * Whenever infrastructure permits, **tunnel traffic through a VPN** (e.g., **WireGuard**, **Tailscale**, **OpenVPN**, or **IPsec**). A VPN keeps all recorder ports closed to the Internet, avoids NAT/ALG and multi-port forwarding headaches, and encrypts **all** traffic (video, audio, Digest Auth credentials, ISAPI, PTZ, and SDK) using audited cryptography instead of relying on proprietary NVR firmware security. *(You can still enable **"Remote recorder (WAN / NAT)"** over a VPN tunnel when operating across high-latency WAN or cellular links.)*
> * If port forwarding is strictly unavoidable, lock forwarded ports down on the router firewall to a strict **source IP allowlist** rather than exposing them to the open Internet (`0.0.0.0/0`).

If you are migrating from **Hikvision iVMS-4200**, note a critical architectural difference when connecting to remote sites behind a router/NAT:

* **iVMS-4200** tunnels almost everything (login, Live View, and playback) over a single proprietary **SDK port (`8000`)**.
* **KVision** separates traffic into three standard ports:

| Port | Default | Purpose in KVision | Required for Remote Live View? |
| :--- | :---: | :--- | :---: |
| **SDK** | `8000` | Authentication, NVR status, fallback channel discovery, archive timeline fallback (`NET_DVR_FindFile_V40`), archive playback & downloads | **Required** |
| **RTSP** | `554` | **All Live View video streaming** (via FFmpeg / `QmlAV`) | **REQUIRED** (forward on router!) |
| **HTTP / ISAPI** | `80` | Fast XML camera discovery & primary archive timeline search | Optional (falls back to SDK when closed) |

### Checklist for Remote NVR / DVR Sites
1. **Verify Port Reachability:** Open **NVR Settings** (gear icon), enter your remote IP/domain and ports, and click **"Test Ports"**.
   * Both **SDK** (default `8000`) and **RTSP** (default `554`) must show **Open**.
   * If **SDK** is open but **RTSP** is unreachable, KVision will log in and discover cameras, but Live View tiles will show **`RTSP port (554) unreachable`** — you must forward the RTSP port (`554` or your custom external RTSP port mapped to the recorder's internal `554`) on the remote router or connect over a VPN (e.g., WireGuard / Tailscale / OpenVPN).
   * Note that if you remap RTSP externally on your router (e.g., external `10554` → internal `554`), enter `10554` in the recorder's **RTSP Port** field in KVision.
2. **Enable "Remote recorder (WAN / NAT)":**
   * Check **"Remote recorder (WAN / NAT)"** in the recorder's settings panel.
   * KVision will automatically enforce `TCP` RTSP transport, use larger WAN-safe FFmpeg probe buffers and timeouts (`15s`–`20s`), stream Sub-Stream (`02`) in multi-camera grids while seamlessly switching to Main Stream (`01`) when a camera is enlarged (unless Sub-Stream is manually forced), stagger multi-camera startup, and use exponential reconnect backoff.
3. **Avoid Port Scanning Lockouts (*Illegal Login Lock*):**
   * Hikvision firmware locks accounts for ~30 minutes after several consecutive failed logins (`HTTP 401`). Double-check your username and password before clicking **Discover Cameras**.

---

## 🔧 Troubleshooting: Video Streams & Ubuntu / Debian Setup

### Cameras are discovered, but Live View shows a black screen or exclamation mark
If KVision connects to your NVR, retrieves the camera names, but the video feeds fail to play:

1. **Missing QtMultimedia runtime plugins (Ubuntu/Debian):**
   Make sure runtime multimedia plugins are installed (these are separate from development headers):
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Without `libqt5multimedia5-plugins`, Qt Quick's `VideoOutput` engine cannot render decoded video frames onto the screen.

2. **RTSP Transport Protocol (UDP vs TCP):**
   By default, RTSP stream negotiation may attempt UDP. Most network firewalls, routers with port forwarding (NAT), and many Hikvision units drop UDP packets.
   * In KVision, open **NVR Settings** (gear icon) and edit your recorder.
   * Set **RTSP Transport** to **`TCP`** (instead of Auto or UDP).

3. **Ensure full installation (`sudo cmake --install build`):**
   Do not run the binary directly from the `build/` folder without installation. Running `sudo cmake --install build` installs the Hikvision SDK binary components into the system multi-arch path (`/usr/lib/x86_64-linux-gnu/kvision`), which is required for playback and archive features to locate auxiliary renderers.

4. **Verify RTSP stream outside KVision:**
   You can verify whether your camera's RTSP feed is reachable on your system by running:
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   If `ffplay` streams video properly with `-rtsp_transport tcp`, but KVision displays a black screen, verify that `libqt5multimedia5-plugins` is installed.

5. **Isolate Network/Router vs Local Issues using the Mock NVR Server:**
   You can run a local simulated Hikvision NVR to test streaming and custom ports in a completely isolated environment (no external network, router, or physical NVR needed):
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Then in KVision, add a new NVR with:
   * **IP:** `127.0.0.1`
   * **HTTP Port:** `17080`
   * **RTSP Port:** `17554`
   * **Username:** `admin`
   * **Password:** `12345`
   * **RTSP Transport:** `TCP`

   Click **"Discover Cameras"** and add. If video plays with the mock server, KVision and custom port handling are functioning properly on your system, and any streaming failure with your real NVR is due to network/NAT/firewall routing or physical device configuration.

---

## 🖥️ Desktop Scaling on KDE Plasma & Desktop Integration

Starting from version 2.4.4, KVision automatically detects and correctly applies fractional desktop scaling (e.g., 125%, 145%, 150%) configured in KDE Plasma settings by enforcing native High DPI pass-through policies in Qt. The user interface should now scale correctly out-of-the-box without any manual intervention.

### Native Wayland Support

To ensure the best scaling experience and performance under Wayland, make sure you have the optional `qt5-wayland` package installed on your system. This allows KVision to run natively on Wayland instead of falling back to XWayland.

For Arch Linux / Manjaro / CachyOS:
```bash
sudo pacman -S qt5-wayland
```

For Debian / Ubuntu / Linux Mint:
```bash
sudo apt install qtwayland5
```

### System Cursor Theme & Qt 5 Desktop Integration

KVision is built on Qt 5. On KDE Plasma 6 (and other modern desktops) a Qt 5 application that cannot find the Qt 5 platform theme plugin falls back to a generic cursor instead of your system cursor theme. Installing the Qt 5 integration package for your desktop fixes this and also makes KVision pick up your system style, fonts, and file dialogs:

| Distribution | Command |
| :--- | :--- |
| **Arch Linux / CachyOS / Manjaro** | `sudo pacman -S plasma5-integration` |
| **Fedora / RHEL / Rocky Linux** | `sudo dnf install plasma-integration-qt5` |
| **Debian 13+ / Ubuntu 24.10+ (KDE)** | `sudo apt install plasma5-integration` |
| **Debian 12 / Ubuntu 22.04–24.04 (KDE)** | `sudo apt install plasma5-integration` |
| **openSUSE Tumbleweed / Leap** | `sudo zypper install plasma5-integration-plugin` |

On GNOME / GTK desktops (or if the cursor theme is still not inherited), set it explicitly, e.g. `XCURSOR_THEME=Adwaita XCURSOR_SIZE=24 kvision`, or configure `qt5ct` and launch with `QT_QPA_PLATFORMTHEME=qt5ct`. The AppImage and Flatpak builds bundle their own Qt and are not affected by this note.

### Manual Scaling Override (Legacy/Fallback)

If you are running an older version, an unusual configuration, or simply wish to manually force a different scaling factor than the rest of the system, you can still override the application scaling using environment variables.

For example, to force **150%** scaling, launch the application from the terminal with:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

*(You can permanently apply this by editing the application launcher `kvision.desktop` in the KDE menu editor and adding these variables to the "Environment variables" field).*

---

## 💡 Recommended FFmpeg Options

For Hikvision and general low-latency camera streaming over RTSP, we recommend configuring new streams with the following FFmpeg Override settings in the app:

```text
-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay -rtsp_transport tcp
```

> **[RECOMMENDATION]** If you are migrating from an older version (prior to v2.6.0), it is highly recommended to change `-analyzeduration 0` to `-analyzeduration 100000`. Setting `0` on streams without an audio track causes delays in switching because FFmpeg will block for a hardcoded 5-second timeout waiting for audio packets. Setting a very low value (e.g., 100000 microseconds = 0.1s) completely resolves this issue while maintaining instant switching.

These parameters provide the lowest latency, fastest stream connection, and maximum stability over RTSP, preventing the camera streams from falling behind (drift) over long operational periods. The `-rtsp_transport tcp` option forces TCP transport instead of UDP for maximum stream stability on standard networks.

### What are the effects of these low-latency flags?
1. **`-fflags nobuffer`**: Instructs FFmpeg to process and output packets immediately without waiting to analyze and buffer the stream.
   - *Advantage*: Prevents video streams from accumulating delay over time.
   - *Side effect*: Disabling the packet buffer makes the stream more sensitive to network stutters. If the connection is unstable, you may experience minor frame stutters.
2. **`-flags low_delay`**: Prevents the decoder from waiting for out-of-order frames, forcing it to decode and present frames as soon as they arrive.
   - *Advantage*: Reduces decoding latency by a few frames.
   - *Side effect*: If your camera is configured to produce B-frames (highly compressed bidirectional frames), you might experience brief visual smearing or artifacts during rapid movement.

### How to manage or disable these options:
- **Global configuration**: You can edit the global default FFmpeg command-line options in the **Settings** tab (Gear icon).
- **Bulk Update**: You can apply your modified global settings to all active viewports by clicking the **"Update all cameras"** button in the settings window.
- **Viewport override**: If you have a specific camera on a bad network connection that suffers from stuttering, you can exclude it from global settings. Open the individual **Viewport Settings** dialog, check the **"Do not include global FFmpeg settings changes"** checkbox, and edit its options independently (e.g. remove `-fflags nobuffer`).
