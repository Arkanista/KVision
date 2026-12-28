# Benutzerhandbuch für KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Unterstützen Sie KVision:** Wenn Sie diese Software nützlich finden und Freude daran haben, sie zu verwenden, können Sie ihre Entwicklung unterstützen, indem Sie mir einen Kaffee kaufen (https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Diese Bedienungsanleitung wurde mithilfe künstlicher Intelligenz (KI) automatisch übersetzt und formatiert.

**KVision** ist eine fortschrittliche Desktop-Anwendung der VMS-Klasse (Video Management System), die für die gleichzeitige Anzeige von Live-Videostreams (RTSP/ONVIF) und die Integration mit Hikvision NVR/DVR-Rekordern (sowohl im Live-Modus als auch im Wiedergabe-Archivmodus) entwickelt wurde.

Das Programm wurde auf Stabilität, reibungslosen Betrieb (60 FPS) und minimalen Systemressourcenverbrauch optimiert.

---

## Inhaltsverzeichnis
1. [Beschreibung der Schaltflächenaktionen](#1-description-of-button-actions)
2. [Installation und Start](#2-installation-and-launching)
3. [NVR/DVR-Recorder verwalten](#3-managing-nvrdvr-recorders)
4. [Live-Ansicht und Viewport-Overlays](#4-live-view-and-viewport-overlays)
5. [Bildschirmlayouts, Voreinstellungen und Symbolleiste](#5-screen-layouts-presets-and-toolbar)
6. [Systemstatistik-Panel (Systemstatistiken)](#6-system-statistics-panel-system-stats)
7. [Archiv-Player wiedergeben](#7-playback-archive-player)
8. [Aufnahmen herunterladen (Downloader)](#8-downloading-recordings-downloader)
9. [Erweiterte Einstellungen und Anpassung im Optionsfenster](#9-advanced-settings-and-customization-in-options-window)
10. [Tastaturkürzel und Maussteuerung](#10-keyboard-shortcuts-and-mouse-controls)
11. [Schnappschüsse machen und Pfadkonfiguration](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI-Fernsteuerung und Versionsprüfung (SSH/Konsole)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Beschreibung der Tastenaktionen

In diesem Abschnitt wird die Bedeutung aller in der Anwendung verwendeten Symbole und Schaltflächen beschrieben.

### Obere Symbolleiste
* {ICON:quit} **Fenster schließen**: Fordert zur Bestätigung auf und beendet die Anwendung sauber.
* {ICON:pin} **Leiste anheften**: Sperrt die erweiterte obere Leiste oder ermöglicht ihr automatisches Ausblenden, wenn der Zeiger sie verlässt.
* {ICON:fullscreen} **Vollbild**: Schaltet den Vollbildmodus für das aktive Fenster um.
* {ICON:minimize} **Minimieren**: Minimiert das Fenster zur System-Taskleiste.
* {ICON:options} **Optionen**: Öffnet oder schließt den Seitenbereich mit Rekordern, Layouts, Einstellungen und Tools.
* {ICON:new_window} **Neues Fenster**: Öffnet ein unabhängiges Hilfsfenster für die Kameraansicht auf mehreren Monitoren.
* {ICON:search} **Kamerasuche (`Ctrl+F` / `Ctrl+S`)**: Öffnet die schnelle Kamerasuche nach Name oder IP für alle Rekorder und Layouts.
* {ICON:nvr_status} **NVR-Gesundheitsstatus**: Grüne (OK) oder pulsierende rote (Fehler) Überwachungsanzeige – klicken Sie, um `NvrStatusDialog` zu öffnen.
* {ICON:archive} **Archiv**: Öffnet das Fenster „Wiedergabearchiv“.
* {ICON:instructions} **Handbuch**: Öffnet dieses Benutzerhandbuchfenster.
* {ICON:stats} **Statistik**: Schaltet den linken Systemüberwachungsbereich um (CPU, RAM, GPU, VRAM, Netzwerk).
* {ICON:lock} **Raster sperren**: Verhindert versehentliches Bearbeiten oder Ändern der Größe des Kamerarasters.
* {ICON:hamburger} **Weitere Optionen**: Öffnet erweiterte Layout- und Rastertools (Seitenverhältnis, Dekodierung, asymmetrische Zellenzusammenführung).

### Ansichtsfenster-Overlays (Kameras)
* {ICON:snapshot} **Schnappschuss**: Erfasst ein JPEG-Bild in voller Auflösung direkt vom Decoder.
* {ICON:play} **Kameraarchiv**: Öffnet die Archivwiedergabe für diese Kamera mit dem konfigurierten Rückspulversatz.
* {ICON:quick_play} **Schnellwiedergabe (Miniplayer)**: Spielt die letzten 30 Minuten direkt in der Kamerakachel ab, ohne die Live-Ansicht zu verlassen oder das vollständige Archivfenster zu öffnen.
* {ICON:grid_1x1} **1:1-Modus**: Zeigt das Video in seiner nativen Pixelauflösung ohne Dehnung an.
* {ICON:zoom_in} **Vergrößern**: Aktiviert den interaktiven Marquee-Zoom. Halten Sie `Shift` gedrückt, während Sie ziehen, um ein Seitenverhältnis von 16:9 festzulegen. Halten Sie die mittlere Maustaste gedrückt und ziehen Sie sie, um die vergrößerte Ansicht zu verschieben.
* {ICON:zoom_out} **Zoom zurücksetzen**: Beendet den Digitalzoom und stellt den gesamten Kamerarahmen wieder her.
* {ICON:ptz} **PTZ-Steuerung**: Öffnet das 8-Wege-D-Pad auf dem Bildschirm, die Geschwindigkeitsauswahl (`1–7`), den optischen Zoom (`+` / `−`), den Ziehgriff und die Schließtaste (`×`) für PTZ-fähige Hikvision-Kameras.
* {ICON:speaker_unmute} **Audio stummschalten**: Zeigt aktives Audio an; Klicken Sie zum Stummschalten.
* {ICON:speaker_mute} **Stummschaltung von Audio aufheben**: Zeigt stummgeschaltetes Audio an; Klicken Sie, um die Stummschaltung aufzuheben.

### Fenster „Wiedergabearchiv“.

**Obere Leiste:**
* {ICON:close} **Schließen**: Schließt das Wiedergabearchivfenster.
* {ICON:pin} **Pin-Leiste**: Sperrt die erweiterte obere Leiste oder ermöglicht das automatische Ausblenden.
* {ICON:fullscreen} **Vollbild**: Schaltet den Vollbildmodus um.
* {ICON:sidebar} **Seitenleiste anzeigen/ausblenden**: Blendet die Seitenleiste der Kamera- und Rekorderliste ein und aus.
* {ICON:timeline_show} / {ICON:timeline_hide} **Zeitleiste anzeigen/ausblenden**: Schaltet die untere Zeitleiste und die Navigationssteuerelemente um.
* {ICON:video_folder} **Videoordner**: Öffnet den Systemordner mit heruntergeladenen MP4-Clips.
* {ICON:photo_folder} **Snapshots-Ordner**: Öffnet den Systemordner mit gespeicherten Snapshots.
* Rasterschaltflächen `1x1`, `1x2`, `2x1`, `2x2`: Schalten Sie die gleichzeitige Wiedergabe zwischen 1, 2 (horizontal/vertikal) oder 4 Kameras um.

**Untere Leiste und Zeitleiste:**
* {ICON:prev_day} **Vorheriger Tag**: Springt zu den Aufnahmen des Vortages.
* {ICON:calendar_select} **Datumsauswahl (Kalender)**: Öffnet einen interaktiven Kalender zur Auswahl eines Datums.
* {ICON:next_day} **Nächster Tag**: Springt zu den Aufnahmen des nächsten Tages.
* {ICON:today} **Heute**: Springt direkt zurück zu den heutigen Aufnahmen.
* {ICON:refresh_recordings} **Aufzeichnungen aktualisieren**: Löscht den Cache und fragt den Rekorder erneut nach verfügbaren Segmenten ab.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zeitleisten-Zoom**: Legt die sichtbare Zeitleistenspanne auf 1 Stunde, 8 Stunden oder 24 Stunden fest.
* {ICON:timeline_center} **Timeline zentrieren**: Zentriert die Timeline-Ansicht auf den aktuellen Abspielkopf.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Wiedergabegeschwindigkeit**: Wechselt zwischen 1x, 2x und 4x Geschwindigkeit.
* {ICON:download} **Herunterladen**: Öffnet das Aufnahme-Export-Tool, um einen Clip auf der Festplatte zu speichern.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Zurückspringen**: Spult um 60, 45 oder 15 Sekunden zurück.
* {ICON:play} / {ICON:pause} **Wiedergabe / Pause**: Startet oder pausiert die Archivwiedergabe.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Vorwärts springen**: Springt um 15, 45 oder 60 Sekunden vorwärts.

**Andere Diagnose- und Kontrollsymbole:**
* {ICON:calendar} **Kalender**: Kalenderbezogene Aktionen.
* {ICON:clock} **Zeit**: Zeitnavigation und Bereichsauswahl.
* {ICON:zoom} **Skalieren**: Zoomansichten und Zeitleisten.
* {ICON:timeline_toggle} **Timeline-Umschaltung**: Sichtbarkeit und Aktualisierung der Timeline.
* {ICON:trash} **Löschen**: Entfernt konfigurierte Rekorder oder Layouts sicher.
* {ICON:warning} **Warnung**: Wichtige Systemhinweise und Bestätigungsdialoge.

---

## 2. Installation und Start

Vorgefertigte Pakete für alle unterstützten Plattformen werden auf [GitHub Releases](https://github.com/Arkanista/KVision/releases) veröffentlicht.

### Windows (x64)
* **Installer:** Laden Sie `KVision-windows-x64-setup.exe` herunter und führen Sie es aus.
* **Portabel:** Extrahieren Sie `KVision-windows-x64.zip` in einen beliebigen Ordner und führen Sie `kvision.exe` aus.

### Arch Linux / CachyOS / Manjaro (Pacman)
So installieren Sie es aus dem vorgefertigten Paket:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Dadurch werden die Anwendung, der `.desktop`-Launcher und die Hikvision SDK-Bibliotheken unter `/usr/lib/kvision` installiert.

### Debian / Ubuntu (vorgefertigtes `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Ausführbare Datei erstellen und ausführen (Delta-Updates werden über die zugehörige `.zsync`-Datei unterstützt):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux-Flatpak
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Erstellen aus dem Quellcode (Linux)
Wenn Sie es vorziehen, manuell zu erstellen:

1. Installieren Sie Build- und Laufzeitabhängigkeiten. Unter Arch Linux/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Mit CMake konfigurieren:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Kompilieren:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installieren:
   ```bash
   sudo cmake --install build
   ```

### Aufbauend auf Ubuntu / Debian (und Derivaten)

#### Option A: Schnellinstallationsskript (empfohlen)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Option B: Manueller Build Schritt für Schritt
1. Aktivieren Sie das `universe`-Repository (erforderlich unter Ubuntu 22.04/24.04 für Qt5-Multimediapakete) und installieren Sie Abhängigkeiten:
   ```bash
   sudo add-apt-repository -y universe
   sudo apt update
   sudo apt install -y cmake build-essential git ffmpeg \
     qtdeclarative5-dev qtmultimedia5-dev qtquickcontrols2-5-dev \
     libqt5svg5-dev libqt5multimedia5-plugins qttools5-dev libgtest-dev libva-dev \
     libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libavdevice-dev \
     qml-module-qtgraphicaleffects qml-module-qtquick-controls2 \
     qml-module-qtquick-layouts qml-module-qtmultimedia \
     qml-module-qt-labs-platform qml-module-qt-labs-settings \
     qml-module-qt-labs-folderlistmodel qml-module-qtquick-dialogs \
     qml-module-qtquick-shapes \
     qtwayland5
   ```
2. Konfigurieren und erstellen:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installieren:
   ```bash
   sudo cmake --install build
   ```

### Starten und nützliche CLI-Flags
Starten Sie KVision über Ihr Anwendungsmenü oder indem Sie Folgendes ausführen:
```bash
kvision
```

Häufige Startflags:
* `--full-screen` – sofort im Vollbildmodus starten (wird auch beim Login-Autostart verwendet).
* `-c, --config <path>` – Verwenden Sie eine benutzerdefinierte `KVision.conf`/`KVision.ini`-Konfigurationsdatei.
* `--verbose` – detaillierte Diagnoseprotokolle auf der Konsole drucken (`[PTZ]`, GPU, WebUI usw.).
* `--demo` – Starten Sie den isolierten Demo-Modus mit virtuellen Kameras und PTZ-Simulation (berührt nicht Ihre reale Konfiguration).
* `--auxiliary` – internes Flag, das beim Erzeugen zusätzlicher Multi-Monitor-Fenster verwendet wird.

Headless CLI-Befehle (`kvision version`, `kvision status`, `kvision remote ...`), die ohne Anzeigeserver ausgeführt werden, sind in [Abschnitt 12](#12-headless-cli-remote-control--version-inspection-ssh--console) dokumentiert.

### Fehlerbehebung: Live-Ansicht und Videostreams (Ubuntu / Debian)

#### Kameras werden erkannt, aber auf den Kacheln wird ein schwarzer Bildschirm oder ein Ausrufezeichen angezeigt
1. **Fehlende QtMultimedia-Plugins unter Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Ohne `libqt5multimedia5-plugins` kann Qt Quick `VideoOutput` dekodierte Frames nicht rendern.

2. **RTSP-Transportprotokoll (UDP blockiert):**
   Die meisten Router (insbesondere mit NAT/Portweiterleitung) und viele Hikvision-Recorder blockieren UDP-Pakete. Öffnen Sie **Recorder**, bearbeiten Sie den Recorder und schalten Sie **RTSP Transport** von `Auto` oder `UDP` auf **`TCP`** um.

3. **Vollständige Installation erforderlich (`sudo cmake --install build`):**
   Führen Sie KVision nicht direkt von `build/` aus, ohne es zu installieren. `sudo cmake --install build` kopiert die Hikvision SDK-Bibliotheken in `/usr/lib/x86_64-linux-gnu/kvision`, das für die Archivwiedergabe erforderlich ist.

4. **Testen Sie den RTSP-Stream außerhalb von KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Wenn `ffplay` ordnungsgemäß mit `-rtsp_transport tcp` funktioniert, während KVision einen schwarzen Bildschirm anzeigt, installieren Sie `libqt5multimedia5-plugins`.

5. **Lokal testen mit dem integrierten NVR-Simulator:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Fügen Sie in KVision einen Rekorder mit IP `127.0.0.1`, HTTP-Port `17080`, RTSP-Port `17554`, Benutzer `admin`, Passwort `12345` und Transport `TCP` hinzu, klicken Sie dann auf **Kameras erkennen** und speichern Sie. Wenn Testdiagramme mit Live-Uhren angezeigt werden, funktioniert KVision ordnungsgemäß und das Problem liegt in den Netzwerk- oder physischen NVR-Einstellungen.

### Fehlerbehebung bei der Anzeigeskalierung (KDE Plasma)

Seit Version 2.4.4 erkennt und wendet KVision automatisch die in KDE Plasma konfigurierte fraktionierte Desktop-Skalierung (125 %, 145 %, 150 %) an.

#### Native Wayland-Unterstützung
Für optimale Skalierung und Leistung unter Wayland installieren Sie `qt5-wayland` (Arch / Manjaro / CachyOS) oder `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuelle Skalierungsüberschreibung
So erzwingen Sie einen bestimmten Skalierungsfaktor (z. B. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. NVR/DVR-Rekorder verwalten

So konfigurieren Sie einen Hikvision-Recorder:
1. Öffnen Sie das seitliche Optionsfeld und wählen Sie die Registerkarte **Recorder** (Serversymbol).
2. Geben Sie die Geräteverbindungseinstellungen ein:
   * **IP-Adresse**: Netzwerkadresse des Rekorders.
   * **SDK-Port**: Hikvision SDK-Port (Standard `8000`).
   * **HTTP/ISAPI-Port**: HTTP/ISAPI-Port für Kameraerkennung und PTZ-Fähigkeitsprüfungen (Standard `80`).
   * **RTSP-Port**: RTSP-Video-Streaming-Port (Standard `554`).
   * **RTSP-Transport**: `TCP`, `UDP` oder `Auto` (`TCP` wird empfohlen).
   * **Benutzername**: Benutzername des Rekorders (z. B. `admin`).
   * **Passwort**: Passwort des Rekorders.
   * **Stream-Schlüssel (BETA, optional)**: Geben Sie für Rekorder mit aktivierter Hikvision *Stream-Verschlüsselung* den Bestätigungscode ein, bei dem die Groß-/Kleinschreibung beachtet wird (einschließlich einer Option zum Anzeigen/Ausblenden). Ermöglicht die AES-128-Entschlüsselung für Live-Ansicht (über SDK), Archivwiedergabe, Miniaturansichten und spontane entschlüsselte MP4-Downloads. Da verschlüsselte Videos auf der CPU und nicht auf der GPU dekodiert werden, lassen Sie dieses Feld für unverschlüsselte Rekorder leer.
   * **PTZ-Umschaltung deaktivieren**: Blendet die PTZ-Steuerung für alle Kanäle auf diesem Rekorder aus (nützlich für analoge DVRs mit festen Kameras).
3. Klicken Sie auf **Verbinden** (oder **Speichern**).
4. KVision erkennt automatisch aktive Kameras (Kanäle) und fügt sie der Rekorderliste hinzu.
5. **Farbcodierte Aktionen und Wiederherstellen des NVR-Layouts**: Die Aktionsschaltflächen der Rekorderkarte sind zum schnellen Scannen farbcodiert. Wenn das voreingestellte Rasterlayout eines Rekorders gelöscht wurde, klicken Sie auf **NVR-Layout wiederherstellen**, um es neu zu erstellen (wird automatisch deaktiviert, wenn bereits ein Layout vorhanden ist, einschließlich ausgeblendeter).
6. **Kameralistenfenster (`NvrCamerasWindow`)**: Klicken Sie auf das Monitorsymbol auf einer Rekorderkarte, um die gekachelte Kameraliste zu öffnen. Von hier aus können Sie:
   * **Miniaturansichten generieren**: Ruft Hintergrund-Schnappschüsse von Unterstreams ab, damit Sie Kameras schnell erkennen können.
   * **Deaktivieren Sie inaktive NVR/DVR-Kanäle**: Verwenden Sie Pro-Kanal- oder Massenumschaltungen (*Alle auswählen/abwählen*, *Deaktivierte Kanäle anzeigen*). Deaktivierte Kanäle werden in der Archiv-Seitenleiste weggelassen (unnötige Aufbewahrungs- und Bewegungsabfragen werden übersprungen), in der Kamerasuche, in der Batch-Miniaturbildgenerierung, *Alle Kanäle hinzufügen* und in der voreingestellten NVR-Rastergröße, während benutzerdefinierte Namen bei der Neuerkennung erhalten bleiben.
   * **PTZ pro Kamera deaktivieren**: Schnelles Umschalten, um die PTZ-Steuerung für einen einzelnen Kanal auszublenden.
   * **Videoanpassung pro Kamera (`Fill` / `Fit` / `Stretch`)**: Einzelkachel-Umschaltsymbol und Massenaktion für ausgewählte Kameras.
   * **Kameras zuweisen (Drag & Drop oder Klicken & Zuweisen)**: Ziehen Sie eine beliebige Kamerakachel direkt auf ein Ansichtsfenster oder wählen Sie ein Ansichtsfenster aus und klicken Sie auf die grüne Schaltfläche ***+**.
   * **Kameras lokal umbenennen**: Klicken Sie auf das Stiftsymbol, um einen lokalen Alias zuzuweisen, ohne den NVR selbst zu ändern (klicken Sie auf **Zurücksetzen**, um den Standardnamen wiederherzustellen).
7. **SDK-Anmeldestatuspunkt**:
   * **Grün (ANGEMELDET)**: Aktive Hikvision SDK-Sitzung (erforderlich für PTZ, Archivwiedergabe und Downloads).
   * **Rot (NICHT ANGEMELDET)**: Keine aktive SDK-Sitzung. Unverschlüsselte RTSP-Livestreams funktionieren weiterhin unabhängig (verschlüsselte `streamKey`-Kanäle erfordern ein SDK).
8. **Überwachung des NVR-Gesundheitsstatus (`NvrStatusDialog`)**: KVision fragt Rekorder im Hintergrund nach Offline-/Anmeldefehlern, CPU-Überlastung (>85 %), Hardwarefehlern, Festplatten-/S.M.A.R.T.-Fehlern ab. Fehler, unformatierte Laufwerke und vollständige Laufwerke ohne Schleifenüberschreibung. Der Status ist über die obere Leiste und die WebUI zugänglich, mit Alarmstummschaltung pro Rekorder und manueller **Jetzt prüfen**.
9. **Entfernen eines Rekorders**: Klicken Sie auf das rote Papierkorbsymbol und führen Sie die zweistufige Bestätigung durch (*Löschen des NVR bestätigen* -> *Warnung!*). KVision meldet sich ab, entfernt den Rekorder aus der Konfiguration und bereinigt seine automatisch generierten voreingestellten Raster.

---

## 4. Live-Ansicht und Viewport-Overlays

Das Hauptfenster rendert Live-Videostreams:
* **Kameraraster**: Zeigt gleichzeitig RTSP-Streams oder direkte Hikvision SDK-Streams an.
* **Auswahl der Stream-Qualität**: Klicken Sie mit der rechten Maustaste auf eine Kachel, um **Hauptstream** (höchste Qualität) oder **Unterstream** (geringere Bandbreite und Auslastung) auszuwählen. Sie können alle *Auto*-Kameras auch global unter *Einstellungen → Dekodierung & Qualität* umschalten.
* **Videoanpassung und Seitenverhältnis (`Stretch` / `Fit` / `Fill`)**: Steuern Sie, wie Kamera-Feeds ihre Kacheln auf drei Ebenen füllen:
  * **Global** in *Einstellungen → Benutzeroberfläche* und *Layout- und Rastertools*.
  * **Pro Kamera** in *Recorder-Kameras*.
  * **Pro Ansichtsfenster** über das Rechtsklick-Untermenü **Seitenverhältnis**, *Ansichtsfenster-Einstellungen* oder *Layout- und Raster-Tools* (mit der Schaltfläche **Ansichtsfenster zurücksetzen**, um manuelle Überschreibungen des Ansichtsfensters zu löschen, ohne die Kameraeinstellungen auf Rekorderebene zu beeinflussen).
* **Kamerasuche (`Ctrl+F` / `Ctrl+S`)**: Suche in allen Rekordern und Layouts nach Name oder IP. Wenn Sie auf ein Ergebnis klicken, wird zu dessen Ansicht gesprungen und die Kachel hervorgehoben. Sie können ein Ergebnis auch direkt in ein beliebiges Ansichtsfenster ziehen.
* **Schnelles Umschalten in den Vollbildmodus (Doppelklick)**: Doppelklicken Sie auf eine beliebige Kamerakachel, um sie auf den Vollbildmodus zu maximieren. Doppelklicken Sie erneut, um das Raster wiederherzustellen.
* **Obere Leiste automatisch ausblenden**: Die obere Leiste anpinnen oder automatisch ausblenden (konfigurierbare Triggerhöhe in px, Ausblendverzögerung in ms und Hintergrundtransparenz in *Einstellungen → Benutzeroberfläche*).
* **Multi-Monitor und Hilfsfenster**: Öffnen Sie unabhängige Hilfsfenster über `Ctrl+N` oder **Neues Fenster** (Limit `0–3`). KVision merkt sich den Zielmonitor jedes Fensters (übereinstimmend mit Seriennummer, Ausgabename, Modell oder Index – einschließlich Linux Wayland / KDE KWin / GNOME), die normalen Abmessungen, die Position, den Status (`windowed`/`maximized`/`fullscreen`), die Liste der geöffneten Hilfsfenster und das zuletzt geladene Layout jedes Hilfsfensters bei Neustarts. Wenn Sie auf **Fensterpositionen auf Standard zurücksetzen** klicken, werden das Hauptfenster und alle geöffneten Hilfsfenster gleichzeitig zurück auf den primären Monitor verschoben, ohne dass Live-Streams unterbrochen werden.

### Ansichtsfenster-Steuerungsüberlagerungen
In der unteren rechten Ecke jeder Kamerakachel (je nach UI-Einstellungen immer sichtbar oder beim Schweben) befindet sich eine **einheitliche segmentierte Aktionsleiste** (mit einstellbarer Hintergrundtransparenz) mit bis zu sechs Steuerelementen. In der oberen linken Ecke können auch der Verbindungsstatus und ein **GPU/CPU-Dekodierungsabzeichen** (mit optionalem Treiber und geschätzten VRAM-Details) angezeigt werden.

1. **Kamerasymbol (Schnappschuss)**: Nimmt ein JPEG-Bild mit nativer Auflösung (Qualität 98) direkt vom Decoder auf und blinkt 1 Sekunde lang orange (`#ff7a00`).
2. **Abspielsymbol (Archiv)**: Öffnet `PlaybackWindow` für diese Kamera, beginnend mit dem konfigurierten Rückspulversatz (*Einstellungen → Wiedergabe*).
3. **Symbol mit gebogenem Pfeil (Schnellwiedergabe/Miniplayer)**: Spielt die letzten 30 Minuten direkt in der Kamerakachel ab, ohne die Live-Ansicht zu verlassen.
   * **Steuerelemente**: Wiedergabe/Pause, Zeitstempel und relativer Offset (z. B. `-12:34`), interaktiver Timeline-Schieberegler mit blaugrünen Aufnahmesegmenten, Geschwindigkeitsumschaltung (`1x`, `2x`, `4x`) und Schaltfläche zum Schließen (`✕`).
   * **Zoom & Schwenk**: Vollständiges interaktives Zoomen mit Laufschrift und Schwenken mit mittlerer Maustaste funktionieren im Miniplayer.
4. **1:1-Symbol (nativer Maßstab)**: Zeigt das Video Pixel für Pixel in seiner nativen Auflösung ohne Dehnung an (bei Aktivierung in hellem Blaugrün hervorgehoben).
5. **Lupe-Symbol (interaktiver Zoom)**: Ziehen Sie ein Rechteck, um einen Bereich digital zu vergrößern:
   * **Proportionaler Zoom**: Halten Sie beim Ziehen die **Umschalttaste** gedrückt, um ein Seitenverhältnis von 16:9 festzulegen.
   * **Schwenken-Zoom**: Halten Sie die **mittlere Maustaste** gedrückt und ziehen Sie, um das gezoomte Bild zu schwenken (Live, Archiv und Mini-Player).
   * **Zurücksetzen**: Klicken Sie auf die rot umrandete Minus-Lupe, um zum Vollbild zurückzukehren.
6. **Vier-Pfeil-Symbol (PTZ-Steuerung)**: Wird nur auf PTZ-fähigen Kanälen angezeigt (automatische Prüfung über ISAPI `PTZCtrlProxy` / `PTZCtrl`; bleibt sichtbar, wenn die Funktionen nicht bestimmt werden können). Kann pro Rekorder oder pro Kamera deaktiviert werden. Klicken Sie, um das PTZ-Pad auf dem Bildschirm umzuschalten:
   * **8-Wege-Steuerkreuz**: Zum Schwenken/Neigen/Diagonalbewegen gedrückt halten; loslassen, um zu stoppen.
   * **Geschwindigkeitswähler (Mitte)**: `1–7` (Standard `4`). Linksklick schneller, Rechtsklick langsamer.
   * **+ / −**: Optisches Vergrößern/Verkleinern beim Halten.
   * **Griff ziehen und Schaltfläche „Schließen“**: Ziehen Sie den Griff an der Ecke, um das Pad neu zu positionieren (zum Zurücksetzen doppelklicken). Klicken Sie auf die kreisförmige Schließen-Schaltfläche (`×`) in der oberen rechten Ecke, um die Bewegung zu stoppen, das Pad auszublenden und den Tastaturfokus wieder auf das Ansichtsfenster zu richten.
   * **Tastatur**: Pfeiltasten schwenken/neigen, während sie im Vollbildmodus, im 1x1-Layout oder bei geöffnetem PTZ-Pad gehalten werden (`Esc` schließt das Pad in der Rasteransicht). Die Bewegung stoppt automatisch, wenn der Fokus verloren geht, die Quelle gewechselt wird oder der Vollbildmodus verlassen wird.

---

## 5. Bildschirmlayouts, Voreinstellungen und Symbolleiste

Verwalten Sie gespeicherte Layouts im Reiter **Voreinstellungen** (Sternsymbol):
* **Neue Voreinstellungen erstellen**: Fügen Sie benutzerdefinierte Layouts mit beliebiger Spalten-/Zeilenanzahl hinzu (z. B. 2x2, 3x3, 4x4).
* **Benutzerdefinierte Badge-Farbe und Dekodierungsmodus**: Weisen Sie eine benutzerdefinierte Badge-Farbe zu und überschreiben Sie **Video-Dekodierung (`Default` / `GPU` / `CPU`)** pro Layout.
* **Kameras zuweisen und austauschen**: Ziehen Sie Kameras aus *Recorder-Kameras* oder *Kamerasuche* in ein beliebiges Ansichtsfenster (oder wählen Sie eine Kachel aus und klicken Sie auf ***+**). Ziehen Sie ein Ansichtsfenster auf ein anderes, um sie zu vertauschen, oder klicken Sie mit der rechten Maustaste auf **Ansichtsfenster vertauschen**.

### Steuerelemente der oberen Symbolleiste
1. **Fenster schließen (rot ✕)**: Fordert zur Bestätigung des Beendens auf.
2. **Leiste anheften**: Sperrt die Sichtbarkeit der oberen Leiste oder aktiviert das automatische Ausblenden.
3. **Vollbild**: Schaltet den Vollbildmodus um.
4. **Minimieren**: Minimiert das Fenster und stellt seinen vorherigen Zustand wieder her.
5. **OPTIONEN**: Öffnet den linken Seitenbereich (Rekorder, Layouts, Gruppen, Einstellungen, Import/Export, Änderungsprotokoll, Info).
6. **NEUES FENSTER**: Öffnet ein zusätzliches Multi-Monitor-Fenster.
7. **SUCHE**: Öffnet die Kamerasuche (`Ctrl+F` / `Ctrl+S`).
8. **NVR-STATUS**: Grüne oder pulsierende rote Gesundheitsanzeige öffnet `NvrStatusDialog`.
9. **ARCHIV**: Öffnet das Fenster „Wiedergabearchiv“.
10. **HANDBUCH**: Öffnet dieses Dokumentationsfenster.
11. **STATS**: Schaltet den linken Systemstatistikbereich um.
12. **Raster sperren (Vorhängeschloss)**: Sperrt die Rastermaße gegen versehentliche Änderungen.
13. **Schaltflächen für die Rastergröße (1x1 bis 9x9)**: Wechselt zwischen 1 und 81 gleichzeitigen Kacheln.
14. **Weitere Optionen (Hamburger-Menü)**: Öffnet `Layout & Grid Tools`.
15. **Voreinstellungen/Ansichts- und Gruppenschaltflächen**: Dynamisch gerenderte Layout- und Gruppenschaltflächen.

### Layout- und Rastertools (`ToolsWindow`)
Das aktualisierte `ToolsWindow` zeigt den Header der aktiven Ansicht, unterstützt den Vollbildmodus für Hilfsfenster und schließt mit `Esc`:
1. **Werkzeugbereich entsperren**: Sicherheitsschalter verhindert versehentliche Bearbeitungen.
2. **Benutzerdefinierte Rasteraufteilung (`F2` / Halten)**: Halten Sie eine Rastergrößentaste gedrückt oder wählen Sie sie aus und drücken Sie **`F2`**, um sie mit einer benutzerdefinierten asymmetrischen Aufteilung neu zu programmieren (z. B. `2x3`, `1x4`).
3. **Geometrieverhältnis**: Erzwingen Sie die Rastergeometrie **16:9** oder **4:3**.
4. **Video-Anpassungs- und Reset-Ansichtsfenster**: Integrierter `Stretch` / `Fit` / `Fill`-Selektor und **Ansichtsfenster zurücksetzen**-Schaltfläche.
5. **Dekodierungsmodus pro Layout**: Schalten Sie das aktive Layout zwischen *Standard*, *GPU* und *CPU* um.
6. **Rastersperre und Zellenoperationen**: Synchronisierte Rastersperre-Umschaltung, **Hervorgehobene Zellen zusammenführen** und **Ausgewählte Zelle teilen**.

### Layoutgruppen, zusammenklappbare Dockboxen und Drag-and-Drop-Reihenfolge
Der neu gestaltete **Layout-Gruppen**-Editor verfügt über ein zweispaltiges Layout mit einer **Live-Vorschau in der oberen Leiste**, Drag-and-Drop-Reihenfolge, Trennzeichen und klaren Umschaltern zwischen **Versteckt / Nur Gruppe / In der Leiste**.

#### Gruppen erstellen, umbenennen und löschen
1. Öffnen Sie Optionen (**{ICON:options}**) und wählen Sie **Layoutgruppen** (unter **Voreinstellungen**).
2. Geben Sie einen Namen in **Neuer Gruppenname...** ein und klicken Sie auf **Gruppe erstellen** (oder drücken Sie **Enter**).
3. Klicken Sie auf das Gruppennamensfeld, um es umzubenennen, und bestätigen Sie mit **Enter**.
4. Das Papierkorbsymbol löscht nur die Gruppe (Layouts bleiben erhalten). **Gruppe auflösen** entfernt alle Gruppen auf einmal.

#### Layouts zuweisen & „Auch als nicht gruppiert anzeigen“
* Jedes Layout („Benutzerdefiniert“, „NVR-Ansicht“ oder „NVR-Raster“) kann einer oder mehreren Gruppen angehören.
* Wenn Sie **Auch als nicht gruppiert anzeigen** aktivieren, bleibt zusätzlich zu seiner Gruppenmitgliedschaft eine unabhängige Schaltfläche für dieses Layout in der oberen Leiste erhalten.

#### Reduzierte Schaltfläche vs. erweitertes Feld
* **Reduziert**: Entspricht der Höhe einer Standardansichtsschaltfläche und zeigt den Gruppennamen in Großbuchstaben an (plus den Namen der aktiven Ansicht darunter, wenn eine Mitgliedsansicht aktiv ist).
* **Erweitert**: Lässt sich nahtlos in einen umrandeten Container mit einem Stecknadelsymbol, einem Minimierungspfeil (`▾`) und Schaltflächen für alle zugewiesenen Ansichten animieren.

#### Anheften & „Standardmäßig minimiert“ ({ICON:pin})
* **Vertikal fixiert (aus)**: Bleibt erweitert, bis es manuell reduziert wird.
* **Standardmäßig minimiert (ein)**: Wird automatisch minimiert, wenn Sie außerhalb klicken, die obere Leiste verlassen, die obere Leiste ausblenden oder eine andere automatisch reduzierende Gruppe erweitern.

#### Drag-and-Drop-Reihenfolge und Zeilenumbruch-Trennzeichen (`↵`)
* Ziehen Sie Kacheln horizontal in der **Reihenfolge der oberen Leiste**, um nicht gruppierte Ansichten, Gruppen und Trennzeichen anzuordnen.
* Klicken Sie auf **Trennzeichen hinzufügen**, um eine `↵ New line`-Markierung einzufügen (teilt Zeilen, wenn benachbarte Gruppen erweitert werden).
* Alle Änderungen werden live zwischen Haupt- und Hilfsfenstern synchronisiert, ohne dass die Videostreams unterbrochen werden.

---

## 6. Systemstatistik-Panel (Systemstatistiken)

Wird vom linken Rand der Live-Ansicht herausgeschoben, um den Computerzustand und die Anwendungslast zu überwachen:
* **Dual-Line-Diagramme (Gesamtsystem vs. KVision)**:
  * **CPU**: Gesamtsystem-CPU-Auslastung zusammen mit KVisions eigener Prozess-CPU-Auslastung.
  * **GPU/VRAM**: Grafikkarten-Kernauslastung und VRAM-Nutzung (Gesamtsystem vs. KVision) sowie aktive GPU-Steckplätze. Unterstützt dedizierte GPUs (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) und **integrierte GPUs** (Intel `i915`/`xe`, AMD APU, Windows Shared GPU Memory).
  * **RAM**: Speichernutzung von `kvision` und untergeordneten Prozessen.
  * **Netzwerk**: Tatsächliche eingehende Bitrate über alle aktiven Live-, Archiv- und Download-Sitzungen hinweg.
* **Multithreaded (`StatsWorker`)**: Die Datenerfassung wird in einem dedizierten Thread ausgeführt, um Video-Frame-Drops zu vermeiden.
* **Pin umschalten**: Klicken Sie auf **Offen halten** (Pin-Symbol), um das erweiterte Bedienfeld zu sperren.

---

## 7. Archiv-Player wiedergeben

Öffnen Sie es über das Wiedergabe-/Archivierungssymbol auf einer beliebigen Kamera oder einem Rekorder, um synchronisierte Hikvision-Aufzeichnungen über mehrere Kanäle hinweg anzusehen.

### Zeitleiste und Kontrollen:
* **Konfigurierbarer Rücklauf-Offset**: Das Öffnen der Archivwiedergabe aus der Live-Ansicht springt um den in *Einstellungen → Wiedergabe* (`playbackOffsetSeconds`) konfigurierten Offset zurück.
* **Konfigurierbare Standardzeitleistenspanne**: Legen Sie die standardmäßige sichtbare Zeitleistendauer (`playbackTimelineHours`) unter *Einstellungen → Wiedergabe* fest.
* **Große Raster im Archiv anhalten**: Aktivieren Sie `pauseLargeGridsOnArchive` (mit einem Kameraschwellenwert), um umfangreiche Live-Raster anzuhalten, während Sie Archivmaterial überprüfen.
* **Navigation & Zoom**: Ziehen Sie die Zeitleiste mit der Maus nach links/rechts und zoomen Sie stufenlos mit dem Scrollrad.
* **Schnellzoom-Verknüpfungen**: Runde Tasten **1h**, **8h** und **24h** sowie das Symbol **Mitte (Fadenkreuz)**.
* **Datumsnavigation**: **<** (previous day), **>** (nächster Tag), **Kalender**, **Aktualisieren** (Cache leeren und erneute Abfragen durchführen) und **Heute**.
* **Geschwindigkeit und VCR-Sprünge**: **1x**, **2x**, **4x** Wiedergabegeschwindigkeiten und **15**, **45**, **60** Sekunden-Sprungtasten.
* **Verfügbarkeitsbalken und Auto-Follow**: Farbige Balken zeigen aufgezeichnete Segmente auf der Festplatte. Der rote Abspielkopf wird kontinuierlich verfolgt und zentriert sich beim Verlassen der Ansicht automatisch (angehalten beim manuellen Ziehen).

### Seitenleiste der Archivkamera
Listet alle aktiven (nicht deaktivierten) Kanäle aller konfigurierten Rekorder auf:
* **Hinzufügen und Tauschen (Drag & Drop oder Klicken)**: Klicken Sie auf einen Kanal (oder seine ***+**-Schaltfläche) oder ziehen Sie ihn auf einen beliebigen Spielerplatz, ohne laufende Spieler zu unterbrechen. Ziehen Sie Spieler zwischen den Slots, um sie auszutauschen.
* **Kontextmenü**: Klicken Sie mit der rechten Maustaste auf einen Slot, um zwischen Haupt- und Nebenstream zu wechseln oder den Player zu schließen.

---

## 8. Aufnahmen herunterladen (Downloader)

Exportieren Sie ausgewählte Aufnahmebereiche direkt aus dem Wiedergabearchivfenster in MP4:
1. Klicken Sie auf das Download-Symbol (Pfeil nach unten) für die Kamera.
2. Wählen Sie den Start- und Endzeitbereich aus.
3. Wählen Sie den Zielpfad.
4. Klicken Sie auf **Herunterladen**.

### Erweiterte Download-Funktionen:
* **Sequentielles Herunterladen von Segmenten (1-GB-Teile)**: Teilt große Bereiche automatisch in ~1-GB-Segmente auf und lädt sie sequentiell über temporäre `.pspart`-Dateien in `.mp4` herunter/remuxt sie.
* **On-the-Fly-Entschlüsselung (Stream Encryption BETA)**: Rekorder mit konfiguriertem `streamKey` entschlüsseln automatisch abspielbare `.mp4`-Dateien und geben sie aus.
* **Benutzerdefinierter temporärer Download-Ordner (`Default` / `Custom`)**: Wählen Sie unter *Einstellungen → Speichern* ein dediziertes Verzeichnis für temporäre `.pspart`-Dateien – ideal für USB-Laufwerke, NAS-Freigaben oder mit der Cloud synchronisierte Ordner.
* **Gesamtfortschrittsvisualisierung**: Zeigt sowohl den aktuellen Teilefortschritt als auch den Gesamtprozentsatz über alle Segmente hinweg an.
* **Dateinamen-IP-Bereinigung**: Entfernt automatisch die IP-Adressen des Rekorders aus Video- und Snapshot-Dateinamen (z. B. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Erweiterte Einstellungen und Anpassung im Optionsfenster

Die Optionen-Seitenleiste ist in übersichtliche Hauptregisterkarten und Unterregisterkarten unterteilt (*Ansichtsfensterdetails* und *Layout- und Rastertools*, die kontextabhängig per Rechtsklick oder über das Hamburger-Menü geöffnet werden):

### 1. Rekorder (Serversymbol)
Vollständiger Hikvision NVR/DVR-Verbindungsmanager, einschließlich SDK/HTTP/RTSP-Ports, Stream-Taste, PTZ-Umschaltung, Layout-Wiederherstellung und Kameraverwaltung mit inaktivem Kanal-Umschalten (siehe Abschnitt 3).

### 2. Voreinstellungen / Ansichten (Sternsymbol)
Erstellen Sie gespeicherte Rasterlayouts, ordnen Sie sie per **Drag-and-Drop** neu an, schalten Sie die Sichtbarkeit der oberen Leiste um, wählen Sie eine **Badge-Farbe** und überschreiben Sie **Videodekodierung (`Default` / `GPU` / `CPU`)** pro Layout.

#### 2a. Layoutgruppen (unter Voreinstellungen)
Zweispaltiger Editor mit Live-Vorschau in der oberen Leiste: reduzierbare gerahmte Gruppen, **Standardmäßig minimiert** / Pin-Standardeinstellungen, Trennzeichen **Zeilenumbruch** (`↵`), Umschalter *Ausgeblendet / Nur Gruppe / In der Leiste* und Drag-and-Drop-Reihenfolge (siehe Abschnitt 5).

### 3. Einstellungen (Zahnradsymbol)
* **Allgemein**:
  * **Erlaubt die Ausführung mehrerer Anwendungsinstanzen** (standardmäßig Einzelinstanzmodus).
  * **Hilfsfensterlimit** (`0–3`).
  * **Fensterpositionen, Monitore und geöffnete Fenster nach dem Neustart merken** (`rememberWindowPlacement`).
  * **Geladene Ansicht in Hilfsfenstern nach Neustart merken** (`rememberAuxiliaryLayouts`).
  * **Fensterpositionen auf Standard zurücksetzen** – verschiebt das Hauptfenster und alle geöffneten Hilfsfenster zurück auf den primären Monitor, ohne Live-Streams zu unterbrechen.
  * **Generieren Sie vollständige Diagnoseprotokolle** (`kvision_diagnostic.log`) – auch live umschaltbar ohne Neustart über die WebUI.
  * **Automatisch nach Updates suchen** (alle 12 Stunden), **Pulsierendes Update-Glühen stummschalten** und **Benutzerdefinierter Update-Kanal** (`updateChannel`).
* **Kamerastation**:
  * **Schlafmodus des Computers verhindern, während KVision geöffnet ist** (standardmäßig aktiviert).
  * **Bildschirmausblendung und Bildschirmschoner verhindern, während KVision geöffnet ist** (standardmäßig aktiviert; unter Linux werden D-Bus-Inhibitoren automatisch erneut aktiviert, wenn Desktop-Dienste zu spät starten oder neu gestartet werden).
  * **KVision im Vollbildmodus starten, wenn ich mich anmelde** (Linux XDG-Autostart außerhalb von Flatpak; Windows-Registrierungsschlüssel `HKCU\...\Run`; standardmäßig deaktiviert).
* **Audio**:
  * **Audio vollständig deaktivieren**.
  * **Durch das Maximieren der Kamera auf den Vollbildmodus wird die Stummschaltung nicht aufgehoben**.
* **NVR-Statusüberwachung (`NvrMonitoring`)**:
  * Individuelles Umschalten für Offline-/Anmeldefehler, CPU-Überlastung (>85 %), Rekorder-Hardwarefehler, Festplattenfehler, unformatierte Laufwerke und vollständige Laufwerke ohne Schleifenüberschreibung.
* **Wiedergabe**:
  * Standard-Rücklaufoffset (`playbackOffsetSeconds`), Standard-Zeitleistenspanne (`playbackTimelineHours`) und **Live-Ansicht in großen Rastern anhalten, wenn das Archiv geöffnet ist** (`pauseLargeGridsOnArchive` + Schwellenwert).
* **Einsparung**:
  * Standard-Schnappschusspfad, Standardaufzeichnungspfad und **Temporärer Download-Ordner (`Default` / `Custom`)** für `.pspart`-Dateien.
* **Systemmedienkonfiguration (FFmpeg)**:
  * Globale Standard-FFmpeg-Optionen für neue Kameras (empfohlen: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) und die Schaltfläche **Alle Kameras aktualisieren**.
  * > [!TIP]
  * > Ändern Sie bei älteren Konfigurationen `-analyzeduration 0` in `-analyzeduration 100000` (0,1 s), damit Kameras ohne Audiospuren nicht für das 5-Sekunden-Timeout von FFmpeg anhalten.
  * `-fflags nobuffer` verringert die Latenz, kann jedoch bei instabilen Verbindungen stottern; `-flags low_delay` beschleunigt das Rendern, kann jedoch dazu führen, dass B-Frame-Streams im Zeitraffer verschmiert werden.
  * Aktivieren Sie **„Globale FFmpeg-Einstellungen ignorieren“** in einem einzelnen Dialogfeld „Ansichtsfenstereinstellungen“, um diese Kachel von Massenaktualisierungen auszuschließen.
* **Sprache**: Systemstandard plus **22 zusätzliche Sprachen** (insgesamt 23 Gebietsschemas).

#### 3a. Benutzeroberfläche (unter Einstellungen)
* **Kontextmenü-Einstellungen (9 Umschalter)**: Rechtsklick-Menü aktivieren, Austauschen von Ansichtsfenstern zulassen, *Kamera entfernen* aktivieren, *Umbenennen* aktivieren, Ändern von Ansichtsfenstereinstellungen zulassen, *Stream-Auswahl* aktivieren, Ändern des Ansichtsfenster-Seitenverhältnisses zulassen (*Videoanpassung*), Zusammenführen und Teilen von Ansichtsfenstern aktivieren und *Kamera hinzufügen* aktivieren.
* **Videoanpassung**: Globaler Modus `Stretch` / `Fit` / `Fill` und Schaltfläche **Ansichtsfenster zurücksetzen**.
* **Viewport-Overlays**: Kanalstatus (oben links), Kamerainformationen (unten links), **Dekodierungsdetails im Badge**, Steuersymbole nur beim Hover, Infofelder nur beim Hover, **Schriftgröße des Viewport-Badges (`viewportBadgeFontSize`)** und **Hintergrundtransparenz der Aktions- und Lautstärkeleiste (`0%–100%`)**.
* **Verhalten der oberen Leiste und des Fensters**: Obere Leiste standardmäßig anzeigen, **Hover-Triggerhöhe (px)**, **Verzögerung ausblenden (ms)**, **Hintergrundtransparenz der oberen Leiste (`0%–100%`)**, Mauszeiger im Vollbildmodus ausblenden und **Zoomanimation im Ansichtsfenster deaktivieren**.

#### 3b. Dekodierung und Qualität (unter Einstellungen)
Die Hardwarebeschleunigung ist **ausschließlich optional** – KVision verwendet standardmäßig die CPU-Dekodierung:
* **Videodekodierung (GPU / CPU)**:
  * Globaler Modus: `CPU` (Standard) oder `Auto (GPU)`.
  * Automatischer Kamera-Layout-Schwellenwert (`maxGpuStreams`) und gemeinsames gleichzeitiges **GPU-Steckplatzlimit (`1–64`, `maxGpuSlots`)** in allen Fenstern (Live-Änderungen werden nach 300 ms reibungslos neu ausgeglichen).
  * **Vollbildpriorität** und automatischer **VRAM-/RAM-Sicherheitsschutz** (NVML, Linux DRM sysfs, Windows DXGI) mit einem 30-Sekunden-Treiberschutzschalter und `VRAM limit`-Statusanzeige.
  * **GPU-Dekodierung in Hilfsfenstern zulassen** und **Dekodierungsdetails im Ansichtsfenster-Badge anzeigen**.
  * Überschreibungen pro Layout (*Standard / GPU / CPU*).
* **Leistungsprofil (schwache Hardware)** (unabhängig von der CPU/GPU-Dekodierung):
  * **Normal (Voll)**: Native Auflösung, sanfte Skalierung, unbegrenzte FPS (Standard).
  * **Eco (Smooth)**: Konfigurierbare Raster-FPS-Obergrenze (`5 / 8 / 10 / 12 / 15`), B-Frame-Überspringen, intelligentes Herunterskalieren von Streams, die breiter als `960 px` sind, auf `640 px` (wobei reguläre Unterstreams unberührt bleiben) und deaktivierte Rasterglättung.
  * **Ultra-Eco (Keyframes)**: Keyframes nur auf Rastern mit mehr als 4 Kameras.
  * Volle native Qualität und FPS werden automatisch im Vollbildmodus, im 1:1-Modus und bei schneller Wiedergabe wiederhergestellt.
* **Videodekodierung und -rendering anhalten, wenn das Fenster minimiert ist**: Unter Windows,
* **Globaler Kamerastream**: Schalten Sie alle *Auto*-Kameras global zwischen `Auto`, `Main stream` und `Sub-stream` um (manuell angeheftete Kameras behalten ihre Wahl).

#### 3c. Fernbedienung – LAN WebUI (unter Einstellungen)
Integriertes Web-Kontrollfeld für das lokale Netzwerk (**standardmäßig deaktiviert**):
* **Protokoll und Sicherheit**: Standardmäßig ist **HTTPS (TLS 1.2+)** mit einem automatisch generierten selbstsignierten Zertifikat (oder benutzerdefiniertem `.crt`/`.key`), HTTP-Digest-Authentifizierung, konfigurierbarem Arbeitsstationsnamen und Port (Standard `8787`).
* **WebUI-Funktionen**:
  * Fensterspezifische Steuerelemente für das Hauptfenster und jedes Hilfsfenster (Layoutwechsel, Vollbild, Hilfsfenster öffnen/schließen, 3-Sekunden-Overlay **Monitore identifizieren**, Umschalten zwischen Platzierung und Anzeigepersistenz, Zurücksetzen der Fensterpositionen).
  * **Live-Rastervorschau**: Unterstützt bis zu `9×9` (81 Kameras), On-Demand-Schnappschüsse unter Beibehaltung des Seitenverhältnisses und `Video fit` sowie die Option **Ausweise ausblenden**.
  * Remote-GPU/CPU, Steckplatzbeschränkungen, Leistungsprofil, Schriftgröße des Logos, Overlay und Kontextmenü-Steuerelemente.
  * Zweizeilige Echtzeit-Statistikdiagramme (CPU/GPU/VRAM/RAM/Netzwerk).
  * **NVR-Status modal** (Fehlerdetails, Stummschaltung pro Rekorder, *Jetzt prüfen*).
  * **Backup-Manager (`ConfigBackup`) und Export/Import**: Erkennt `backups/` und `KVision.conf.bak`, erstellt neue Backups (`0600`), unterstützt lokale hostseitige Wiederherstellung und Import mit einem **obligatorischen Sicherheits-Backup** und **doppelter Bestätigung**. Downloads erfordern **HTTPS** und bieten **keine Passwörter** (Schwärzung von WebUI-Passwörtern/Hashes, NVR-Passwörtern, `streamKey` und RTSP-URL-Anmeldeinformationen) oder **vollständig** (nach einer Sicherheitswarnung).
  * Live **Diagnoseprotokollierung umschalten** und Protokoll-Download, schreibgeschützter **Audit-Protokoll-Viewer**, Update-Prüfung und Remote-Neustart.
* **IP-Zugriffskontrolle (nur Desktop/CLI, standardmäßig verweigert)**: Ermöglicht standardmäßig private LAN-Netzwerke (RFC 1918) und Localhost. Unterstützt einzelne IPs, CIDR-Subnetze und IPv4-Bereiche (Blockierungsliste hat immer Vorrang vor Zulassungsliste), einen Live-IP-Tester, öffentliche/Platzhalter-Warnungen und kürzlich blockierte IPs mit einem Klick *+ Zulassen*.
* **30-Tage-Überwachungsprotokoll (`remote_audit.jsonl`)**: Persistentes, nur für den Besitzer vorgesehenes Protokoll von Anmeldungen, Sperrungen, blockierten IPs, Serverereignissen und WebUI-Aktionen mit Kategoriefilterung (*Alle / Anmeldungen / Aktionen / Blockiert*) und Suche. Die Aufbewahrung (Standard `30` Tage, Bereich `1–3650`) kann absichtlich nur über `KVision.conf` oder CLI bearbeitet werden.

### 4. Importieren/Exportieren (Backup-Symbol)
Übertragen Sie vollständige Konfigurationen (`KVision.conf` / `KVision.ini`) zwischen Linux und Windows mit automatischer Pfadbereinigung, Bereinigung inkompatibler Ordner/TLS-Zertifikatspfade, einem Sicherheitsbackup vor dem Import und Informationen zum aktiven Konfigurationsdateipfad.

### 5. Änderungsprotokoll (Dokument-/Uhrsymbol)
Interaktiver Veröffentlichungsverlauf der KVision-Versionen, neue Funktionen und Fehlerbehebungen.

### 6. Über (Info-Symbol)
Versionsinformationen, Autoren-Credits, Original-`cctv-viewer`-Credits, GitHub-/Support-Links und Links zu hilfreichen Repository-Skripten unter `tools/`.

---

## 10. Tastaturkürzel und Maussteuerung

### Tastaturkürzel:
| Schlüssel/Verknüpfung | Aktion |
|---|---|
| **F** / **F11** | Schalten Sie den Vollbildmodus um. |
| **M** | Audio stummschalten/Stummschaltung aufheben (aktive Kamera mit Audio). |
| **Raum** | Wiedergabe/Pause im Fenster „Wiedergabearchiv“. |
| **Alt + 1** bis **Alt + 9** | Wechseln Sie zu den Voreinstellungen/Layout-Indexen 1 bis 9. |
| **Alt + Pfeil nach links** | Wechseln Sie zur vorherigen Voreinstellung/zum vorherigen Layout. |
| **Alt + Rechtspfeil** | Zur nächsten Voreinstellung/Layout wechseln. |
| **Pfeiltasten (Auf/Ab/Links/Rechts)** | Navigieren Sie durch die aktive Auswahl zwischen Kameraansichtsfenstern. |
| **Umschalt + Pfeiltasten** | Wählen Sie mehrere benachbarte Ansichtsfenster aus (z. B. zum Zusammenführen von Zellen). |
| **Strg + F** / **Strg + S** | Kamerasuche öffnen/umschalten. |
| **Strg + N** | Öffnen Sie ein neues Hilfsfenster. |
| **Strg + Q** | Beenden Sie KVision (mit Sicherheitsabfrage). |
| **F2** | Bearbeiten Sie die benutzerdefinierte Rasteraufteilung in *Layout- und Rastertools*. |
| **+** / **-** | Optisches Vergrößern/Verkleinern (PTZ-fähige Hikvision-Kameras). |
| **Pfeiltasten** (Vollbild / 1x1 / PTZ-Pad geöffnet) | Schwenken/Neigen von PTZ-fähigen Hikvision-Kameras im gehaltenen Zustand; loslassen, um zu stoppen. |
| **Umschalt** (Ziehmarke) | Sperren Sie das Seitenverhältnis 16:9 während des interaktiven Zooms. |
| **Esc** | Verlassen Sie den Vollbildmodus / schließen Sie aktive Dialoge, schließen Sie das PTZ-Pad, *Optionen/Einstellungen*, *Recorder-Kameras* oder *Layout- und Raster-Tools*. |

### Mausinteraktion:
* **Linke Maustaste**:
  * **Doppelklicken** Sie auf eine Kamerakachel, um sie auf den Vollbildmodus zu maximieren. Doppelklicken Sie erneut, um das Raster wiederherzustellen.
  * Ziehen Sie die Zeitleiste im Wiedergabearchiv für eine reibungslose Navigation.
* **Mittlere Maustaste (Klicken und Ziehen mit dem Rad)**:
  * Schwenken Sie digital gezoomte Videos (Live, Archiv und Mini-Player).
* **Rechte Maustaste (Kontextmenü)**:
  * Öffnet Schnellaktionen für die angeklickte Kachel (Entfernen, Umbenennen, Kamera hinzufügen, Haupt-/Unterstream-Auswahl, Seitenverhältnis, Zusammenführen/Teilen, Ansichtsfenstereinstellungen).
* **Mausrad**:
  * Zoomen Sie die Zeitleiste im Wiedergabearchiv.

---

## 11. Erstellen von Snapshots und Pfadkonfiguration

Erfassen Sie hochwertige Schnappschüsse aus jedem Ansichtsfenster in der Live-Ansicht oder im Wiedergabearchiv.

### Schnappschüsse machen:
1. Klicken Sie auf das Kamerasymbol-Overlay in der unteren rechten Ecke eines beliebigen Ansichtsfensters.
2. Das Bild wird als JPEG gespeichert (Qualität 98 – praktisch verlustfrei).
3. Zur Bestätigung blinkt das Kamerasymbol 1 Sekunde lang orange (`#ff7a00`).
4. **Volle Auflösung**: Archiv-Snapshots werden unabhängig von der Kachelgröße oder der Anzeigeskalierung mit der vollen nativen Decoder-Auflösung des Streams erfasst.

### Pfadkonfigurationen speichern:
1. Gehen Sie zu **Einstellungen** (Zahnradsymbol).
2. Konfigurieren Sie unter **Speichern** Folgendes:
   * **Standardpfad für Schnappschüsse**: Ordner für Schnappschüsse (standardmäßig der Ordner „OS Pictures“, z. B. `Pictures/CCTV`).
   * **Standardaufzeichnungspfad**: Ordner für heruntergeladene MP4-Clips (standardmäßig der OS-Videosordner, z. B. `Videos/CCTV`).
   * **Temporärer Download-Ordner (`Default` / `Custom`)**: Ordner für temporäre `.pspart`-Dateien, die während MP4-Exporten erstellt wurden.
3. Durch Klicken auf `...` wird die Ordnerauswahl für das native Betriebssystem geöffnet.
4. **Verhalten der Browser-Schaltfläche**: Wird im konfigurierten Pfad geöffnet, sofern vorhanden; Andernfalls wird auf Ihr Home-Verzeichnis zurückgegriffen.

### Benutzeroberflächeneinstellungen (UI):
1. Gehen Sie zu **Einstellungen → Benutzeroberfläche**.
2. Passen Sie Kachelüberlagerungen und Lesbarkeit an:
   * **Kanalstatus in der oberen linken Ecke anzeigen** (standardmäßig aktiviert).
   * **Kamerainformationen in der unteren linken Ecke anzeigen** (standardmäßig aktiviert).
   * **Dekodierungsdetails im Ansichtsfenster-Badge anzeigen** (standardmäßig deaktiviert) – zeigt GPU/CPU-Treiber und geschätzten VRAM an.
   * **Steuersymbole nur anzeigen, wenn Sie mit der Maus darüber fahren** (standardmäßig aktiviert).
   * **Infofelder nur anzeigen, wenn Sie mit der Maus darüber fahren** (standardmäßig deaktiviert).
   * **Schriftgröße des Ansichtsfenster-Logos** und **Hintergrundtransparenz der Aktions- und Lautstärkeleiste** (`0%–100%`).

---

## 12. Headless CLI-Fernsteuerung und Versionsprüfung (SSH/Konsole)

KVision verfügt über einen Headless-Konsolenmodus, der **ohne einen Desktop-Anzeigeserver (`DISPLAY` / Wayland)** läuft und sich somit ideal für die Verwaltung einer Kamera-Workstation über SSH eignet. Es kommuniziert mit der laufenden Desktop-Instanz über einen benutzerspezifischen lokalen IPC-Socket (`kvision-ctl-<hash>`) – unter Linux wird `libPlayCtrl.so` verzögert geladen, sodass die Ausgabe von stdout und `--json` kein `XOpenDisplay`-Rauschen enthält.

### Grundlegende Befehle
```bash
# Check binary version and the running KVision instance version (PID, uptime)
kvision version
kvision version --running          # prints only the running version (exit 1 if stopped)
kvision version --running --json

# Show running instance status, station name, config file, and active WebUI URLs
kvision status
kvision status --json

# Inspect WebUI Remote Control status (live or saved KVision.conf if stopped)
kvision remote status
kvision remote status --json

# Interactive setup wizard in the terminal (hidden password prompt)
kvision remote setup

# Enable and configure WebUI in one command (recommended: --password-stdin)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin

# Update IP access rules or regenerate the self-signed TLS certificate on the fly
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Disable WebUI immediately (version/status/remote CLI remains available)
kvision remote disable
```

### Allgemeine Optionen

* `-c, --config <path>` – zielt auf eine benutzerdefinierte `KVision.conf`/`KVision.ini`-Datei ab.
* `--demo` – zielt auf eine isolierte Instanz im `--demo`-Modus ab.
* `--json` – maschinenlesbares JSON ausgeben (funktioniert einwandfrei mit `jq`).
* `--require-running` – Beenden mit einem Fehler, wenn keine passende KVision-Instanz ausgeführt wird.
* `-u, --user <name>` – HTTP-Digest-Benutzername.
* `--password-prompt` / `--password-stdin` – Geben Sie das Passwort sicher ein, ohne es im Shell-Verlauf zu belassen, oder `ps` (mindestens 8 Zeichen).
* `-p, --port <1024-65535>` – WebUI-Abhörport (Standard `8787`).
* `--https` / `--http` – Bereitstellung über TLS 1.2+ (Standard) oder einfaches HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` – Verwenden Sie benutzerdefinierte PEM-Zertifikate/Schlüsseldateien oder generieren Sie das automatisch selbstsignierte Zertifikat neu.
* `--station-name <name>` – benutzerdefinierter Workstation-Name, der im WebUI-Header angezeigt wird.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` – RFC 1918 LAN- und Localhost-Zugriff umschalten.
* `--allow-ip <rules>` / `--block-ip <rules>` – IP/CIDR/IPv4-Bereichs-Zulassungsliste und -Blockliste (Blockliste hat immer Vorrang vor der Zulassungsliste).
* `--audit-retention <days>` – Aufbewahrungsfrist für Überwachungsprotokolle (`1–3650` Tage).

### Offline-Fallback und Sicherheitshinweise

* **Wenn KVision nicht läuft**, validiert `kvision remote enable|config|disable` alle Eingaben und speichert sie offline in `KVision.conf` (einschließlich Digest `passwordHash`), sodass sie beim nächsten Start automatisch angewendet werden. Übergeben Sie `--require-running` in Automatisierungsskripten, um eine Live-Instanz anzufordern.
* **Wenn KVision ausgeführt wird**, werden Updates sofort angewendet und live mit *Einstellungen → Fernsteuerung* synchronisiert, wenn das Fenster „Einstellungen“ geöffnet ist.
* **Benutzerbesitz**: Der lokale IPC-Socket ist auf denselben Betriebssystembenutzer beschränkt, der KVision auf dem Desktop ausführt. Wenn Sie eine Verbindung über SSH als `root` herstellen, führen Sie `sudo -u <desktop-user> kvision remote ...` aus.
* Funktioniert identisch mit gepackten Binärdateien und `.AppImage`-Dateien (verwenden Sie den vollständigen Pfad zu `.AppImage`, wenn er sich nicht in `$PATH` befindet).
