[← Back to README](../README.md)

# Headless CLI & Remote Control (SSH / Console)

You can inspect a running KVision instance and configure or toggle the built-in LAN **Web Remote Control** panel directly from SSH or a terminal **without `DISPLAY` or Wayland**. Commands talk to the running desktop instance over a user-scoped local IPC socket (`kvision-ctl-<hash>`) as the same OS user (or `sudo -u <user>`), and work identically with installed packages and `.AppImage` binaries (supporting `--config <path>` and `--demo`). On Linux, `libPlayCtrl.so` is lazy-loaded so CLI output and `--json` stay completely clean without `XOpenDisplay` noise.

```bash
# Check binary version and the actually running instance version (PID, uptime, mismatch warning)
kvision version
kvision version --running          # print only the running version (exits 1 if not running)
kvision version --running --json

# Show running instance status, station name, config path, and WebUI URLs
kvision status
kvision status --json

# Show live WebUI Remote Control status (or saved KVision.conf if not running)
kvision remote status
kvision remote status --json --require-running

# Interactive terminal setup wizard (hidden password input — ideal over SSH)
kvision remote setup

# Configure and enable WebUI in one command (safe password input via stdin)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin

# Update IP ACL rules or regenerate self-signed TLS cert live
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Disable WebUI immediately (the CLI IPC bridge stays active)
kvision remote disable
```

* When KVision is **not** running, `kvision remote enable|config|disable` validates your settings and writes them offline to `KVision.conf` (including the Digest `passwordHash`) so they apply on next start — pass `--require-running` in scripts to fail instead.
* When KVision **is** running, changes take effect immediately and sync live to the desktop *Settings → Remote Control* panel.

---

## Remote Launch / Stop over SSH on a Selected User Account (Linux)

To start, stop, restart, or inspect the KVision desktop GUI over SSH inside any logged-in Linux user's graphical session (Wayland or X11 — Arch, Debian, Ubuntu, Fedora, Rocky/EL9, NixOS, Flatpak, or AppImage), install `kvision-ctl` globally directly from GitHub:

```bash
# Global system-wide install (Arch, Debian, Ubuntu, Fedora, Rocky/EL9)
curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash

# User-local install without sudo (e.g. NixOS):
curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash -s -- --local

# Or from a cloned repository:
sudo ./tools/kvision-ctl.sh install
```

Once installed, run `kvision-ctl` from anywhere without specifying paths:

```bash
kvision-ctl -u user start -- -f -k      # Launch fullscreen/kiosk in user 'user' GUI session
kvision-ctl -u user status              # Check running status and detected Wayland/X11 session
kvision-ctl -u user --activate restart  # Restart and switch active VT/monitor to user 'user'
kvision-ctl -u user stop                # Graceful shutdown (--force for SIGKILL fallback)
kvision-ctl update                      # Update to the latest version from GitHub
kvision-ctl uninstall                   # Remove installed kvision-ctl
```
