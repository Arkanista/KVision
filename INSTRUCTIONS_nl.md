# Gebruikershandleiding voor KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Ondersteun KVision:** Als u deze software nuttig vindt en deze graag gebruikt, kunt u de ontwikkeling ervan ondersteunen door [een kopje koffie voor mij te kopen](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Deze handleiding is automatisch vertaald en opgemaakt met behulp van kunstmatige intelligentie (AI).

**KVision** is een geavanceerde desktopapplicatie van VMS-klasse (Video Management System), ontworpen voor het gelijktijdig bekijken van live videostreams (RTSP/ONVIF) en integratie met Hikvision NVR/DVR-recorders (zowel in Live-modus als in Afspeelarchiefmodus).

Het programma is geoptimaliseerd voor stabiliteit, soepele werking (60 FPS) en minimaal verbruik van systeembronnen.

---

## Inhoudsopgave
1. [Beschrijving van knopacties](#1-description-of-button-actions)
2. [Installatie en lancering](#2-installation-and-launching)
3. [NVR/DVR-recorders beheren](#3-managing-nvrdvr-recorders)
4. [Liveweergave en Viewport-overlays](#4-live-view-and-viewport-overlays)
5. [Schermindelingen, voorinstellingen en werkbalk](#5-screen-layouts-presets-and-toolbar)
6. [Systeemstatistiekenpaneel (Systeemstatistieken)](#6-system-statistics-panel-system-stats)
7. [Archiefspeler afspelen](#7-playback-archive-player)
8. [Opnames downloaden (Downloader)](#8-downloading-recordings-downloader)
9. [Geavanceerde instellingen en aanpassingen in het optievenster](#9-advanced-settings-and-customization-in-options-window)
10. [Sneltoetsen en muisbediening](#10-keyboard-shortcuts-and-mouse-controls)
11. [Snapshots maken en padconfiguratie](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI afstandsbediening en versie-inspectie (SSH / console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Beschrijving van knopacties

In dit gedeelte wordt de betekenis beschreven van alle pictogrammen en knoppen die in de applicatie worden gebruikt.

### Bovenste werkbalk
* {ICON:quit} **Venster sluiten**: vraagt om bevestiging en sluit de applicatie netjes af.
* {ICON:pin} **Pin Bar**: Vergrendelt de bovenste balk uitgevouwen of zorgt ervoor dat deze automatisch wordt verborgen wanneer de aanwijzer weggaat.
* {ICON:fullscreen} **Volledig scherm**: Schakelt over naar volledig scherm voor het actieve venster.
* {ICON:minimize} **Minimaliseren**: Minimaliseert het venster naar de systeemtaakbalk.
* {ICON:options} **Opties**: Opent of sluit het zijpaneel met recorders, lay-outs, instellingen en hulpmiddelen.
* {ICON:new_window} **Nieuw venster**: Opent een onafhankelijk hulpvenster voor cameraweergave op meerdere monitoren.
* {ICON:search} **Camera zoeken (`Ctrl+F` / `Ctrl+S`)**: Opent snel zoeken naar camera's op naam of IP in alle recorders en lay-outs.
* {ICON:nvr_status} **NVR-status**: Groene (OK) of pulserend rode (fout) bewakingsindicator — klik om `NvrStatusDialog` te openen.
* {ICON:archive} **Archief**: Opent het venster Afspeelarchief.
* {ICON:instructions} **Handmatig**: Opent dit gebruikershandleidingvenster.
* {ICON:stats} **Statistieken**: Schakelt het linkersysteembewakingspaneel in of uit (CPU, RAM, GPU, VRAM, Netwerk).
* {ICON:lock} **Raster vergrendelen**: Voorkomt het per ongeluk bewerken of vergroten/verkleinen van het cameraraster.
* {ICON:hamburger} **Meer opties**: Opent geavanceerde lay-out- en rasterhulpmiddelen (beeldverhouding, decodering, asymmetrische celsamenvoeging).

### Viewport-overlays (camera's)
* {ICON:snapshot} **Momentopname**: legt een JPEG-frame met volledige resolutie rechtstreeks vanaf de decoder vast.
* {ICON:play} **Camera-archief**: Opent archiefweergave voor die camera met de geconfigureerde terugspoel-offset.
* {ICON:quick_play} **Snel afspelen (minispeler)**: Speelt de laatste 30 minuten rechtstreeks af in de camerategel zonder Live View te verlaten of het volledige archiefvenster te openen.
* {ICON:grid_1x1} **1:1-modus**: geeft de video weer met de oorspronkelijke pixelresolutie zonder uitrekken.
* {ICON:zoom_in} **Inzoomen**: Schakelt interactief zoomen in het selectiekader in. Houd `Shift` ingedrukt terwijl u sleept om een ​​verhouding van 16:9 te vergrendelen. Houd de middelste muisknop ingedrukt en sleep deze om de ingezoomde weergave te verschuiven.
* {ICON:zoom_out} **Zoom resetten**: Sluit de digitale zoom af en herstelt het volledige cameraframe.
* {ICON:ptz} **PTZ-bediening**: Opent de 8-weg D-pad op het scherm, snelheidsselector (`1–7`), optische zoom (`+` / `−`), sleepgreep en sluitknop (`×`) voor PTZ-compatibele Hikvision-camera's.
* {ICON:speaker_unmute} **Audio dempen**: Geeft actieve audio aan; klik om te dempen.
* {ICON:speaker_mute} **Dempen van audio opheffen**: Geeft gedempte audio aan; klik om het dempen op te heffen.

### Afspeelarchiefvenster

**Bovenbalk:**
* {ICON:close} **Sluiten**: Sluit het venster Afspeelarchief.
* {ICON:pin} **Pin Bar**: Vergrendelt de bovenste balk uitgevouwen of maakt automatisch verbergen mogelijk.
* {ICON:fullscreen} **Volledig scherm**: Schakelt over naar volledig scherm.
* {ICON:sidebar} **Zijbalk tonen/verbergen**: Schakelt de zijbalk van de camera- en recorderlijst in of uit.
* {ICON:timeline_show} / {ICON:timeline_hide} **Tijdlijn tonen/verbergen**: Schakelt tussen de onderste tijdlijn en navigatieknoppen.
* {ICON:video_folder} **Videomap**: Opent de systeemmap met gedownloade MP4-clips.
* {ICON:photo_folder} **Snapshotsmap**: Opent de systeemmap met opgeslagen snapshots.
* Rasterknoppen `1x1`, `1x2`, `2x1`, `2x2`: Schakel gelijktijdig afspelen tussen 1, 2 (horizontaal/verticaal) of 4 camera's.

**Onderste balk en tijdlijn:**
* {ICON:prev_day} **Vorige dag**: springt naar de opnamen van de vorige dag.
* {ICON:calendar_select} **Datumkiezer (Kalender)**: Opent een interactieve kalender om een datum te kiezen.
* {ICON:next_day} **Volgende dag**: springt naar de opnamen van de volgende dag.
* {ICON:today} **Vandaag**: springt direct terug naar de opnames van vandaag.
* {ICON:refresh_recordings} **Opnames vernieuwen**: wist de cache en vraagt de recorder opnieuw naar beschikbare segmenten.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Tijdlijnzoom**: Stelt de zichtbare tijdlijn in op 1 uur, 8 uur of 24 uur.
* {ICON:timeline_center} **Tijdlijn centreren**: Centreert de tijdlijnweergave op de huidige afspeelkop.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Afspeelsnelheid**: Schakelt tussen 1x, 2x en 4x snelheid.
* {ICON:download} **Download**: Opent de opname-exporttool om een clip op schijf op te slaan.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Spring terug**: Spoelt 60, 45 of 15 seconden terug.
* {ICON:play} / {ICON:pause} **Afspelen / Pauzeren**: Start of pauzeert het afspelen van archief.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Spring vooruit**: springt 15, 45 of 60 seconden vooruit.

**Andere diagnostische en controlepictogrammen:**
* {ICON:calendar} **Kalender**: Agendagerelateerde acties.
* {ICON:clock} **Tijd**: tijdnavigatie en bereikselectie.
* {ICON:zoom} **Schaal**: Zoomen van weergaven en tijdlijnen.
* {ICON:timeline_toggle} **Tijdlijn wisselen**: zichtbaarheid en vernieuwing van de tijdlijn.
* {ICON:trash} **Verwijderen**: Verwijdert veilig geconfigureerde recorders of lay-outs.
* {ICON:warning} **Waarschuwing**: belangrijke systeemkennisgevingen en bevestigingsdialogen.

---

## 2. Installatie en lancering

Vooraf gebouwde pakketten voor alle ondersteunde platforms worden gepubliceerd op [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Vensters (x64)
* **Installatieprogramma:** Download `KVision-windows-x64-setup.exe` en voer het uit.
* **Draagbaar:** Pak `KVision-windows-x64.zip` uit naar een willekeurige map en voer `kvision.exe` uit.

### Arch Linux / CachyOS / Manjaro (Pacman)
Installeren vanuit het kant-en-klare pakket:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Hiermee worden de applicatie, het `.desktop`-opstartprogramma en de Hikvision SDK-bibliotheken onder `/usr/lib/kvision` geïnstalleerd.

### Debian / Ubuntu (vooraf gebouwd `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux draagbaar (AppImage)
Uitvoerbaar maken en uitvoeren (delta-updates ondersteund via het bijbehorende `.zsync`-bestand):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux Flatpak
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix-vlokken (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Bouwen vanuit de bron (Linux)
Als u liever handmatig bouwt:

1. Installeer build- en runtime-afhankelijkheden. Op Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configureer met CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compileren:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installeren:
   ```bash
   sudo cmake --install build
   ```

### Voortbouwen op Ubuntu / Debian (en derivaten)

#### Optie A: Snel installatiescript (aanbevolen)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Optie B: Handmatig bouwen, stap voor stap
1. Schakel de `universe`-repository in (vereist op Ubuntu 22.04 / 24.04 voor Qt5 multimediapakketten) en installeer afhankelijkheden:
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
2. Configureren en bouwen:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installeren:
   ```bash
   sudo cmake --install build
   ```

### Lancering en nuttige CLI-vlaggen
Start KVision vanuit uw toepassingsmenu of door het volgende uit te voeren:
```bash
kvision
```

Veel voorkomende opstartvlaggen:
* `--full-screen` — start onmiddellijk in de modus Volledig scherm (ook gebruikt bij automatisch starten van inloggen).
* `-c, --config <path>` — gebruik een aangepast `KVision.conf` / `KVision.ini` configuratiebestand.
* `--verbose` — druk gedetailleerde diagnostische logbestanden af naar de console (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — start de geïsoleerde demomodus met virtuele camera's en PTZ-simulatie (raakt niet aan uw echte configuratie).
* `--auxiliary` — interne vlag die wordt gebruikt bij het genereren van aanvullende vensters met meerdere monitoren.

Headless CLI-opdrachten (`kvision version`, `kvision status`, `kvision remote ...`) die worden uitgevoerd zonder een weergaveserver zijn gedocumenteerd in [Sectie 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Probleemoplossing: liveweergave en videostreams (Ubuntu / Debian)

#### Camera's worden gedetecteerd, maar tegels tonen een zwart scherm of uitroepteken
1. **Ontbrekende QtMultimedia-plug-ins op Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Zonder `libqt5multimedia5-plugins` kan Qt Quick `VideoOutput` geen gedecodeerde frames weergeven.

2. **RTSP-transportprotocol (UDP geblokkeerd):**
   De meeste routers (vooral met NAT/port forwarding) en veel Hikvision-recorders blokkeren UDP-pakketten. Open **Recorders**, bewerk de recorder en schakel **RTSP Transport** van `Auto` of `UDP` naar **`TCP`**.

3. **Volledige installatie vereist (`sudo cmake --install build`):**
   Voer KVision niet rechtstreeks vanuit `build/` uit zonder te installeren. `sudo cmake --install build` kopieert de Hikvision SDK-bibliotheken naar `/usr/lib/x86_64-linux-gnu/kvision`, wat nodig is voor het afspelen van archief.

4. **Test de RTSP-stream buiten KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Als `ffplay` goed speelt met `-rtsp_transport tcp` terwijl KVision een zwart scherm toont, installeer dan `libqt5multimedia5-plugins`.

5. **Test lokaal met de ingebouwde NVR-simulator:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Voeg een recorder toe in KVision met behulp van IP `127.0.0.1`, HTTP-poort `17080`, RTSP-poort `17554`, gebruiker `admin`, wachtwoord `12345` en transport `TCP`, klik vervolgens op **Camera's detecteren** en sla op. Als er testkaarten met live klokken verschijnen, werkt KVision correct en ligt het probleem in de netwerk- of fysieke NVR-instellingen.

### Problemen met schermschalen oplossen (KDE Plasma)

Sinds v2.4.4 detecteert en past KVision automatisch fractionele bureaubladschaling toe (125%, 145%, 150%) geconfigureerd in KDE Plasma.

#### Ondersteuning voor inheemse Wayland
Voor optimale schaalbaarheid en prestaties onder Wayland installeert u `qt5-wayland` (Arch / Manjaro / CachyOS) of `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Handmatige schaaloverschrijving
Een specifieke schaalfactor forceren (bijvoorbeeld **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. NVR/DVR-recorders beheren

Een Hikvision-recorder configureren:
1. Open het zijpaneel met opties en selecteer het tabblad **Recorders** (serverpictogram).
2. Voer de verbindingsinstellingen van het apparaat in:
   * **IP-adres**: Netwerkadres van de recorder.
   * **SDK-poort**: Hikvision SDK-poort (standaard `8000`).
   * **HTTP/ISAPI-poort**: HTTP/ISAPI-poort voor cameradetectie en controles van PTZ-mogelijkheden (standaard `80`).
   * **RTSP-poort**: RTSP-videostreamingpoort (standaard `554`).
   * **RTSP-transport**: `TCP`, `UDP` of `Auto` (`TCP` wordt aanbevolen).
   * **Gebruikersnaam**: gebruikersnaam van de recorder (bijvoorbeeld `admin`).
   * **Wachtwoord**: Recorderwachtwoord.
   * **Streamsleutel (BÈTA, optioneel)**: Voor recorders waarop Hikvision *Stream Encryption* is ingeschakeld, voert u de hoofdlettergevoelige verificatiecode in (inclusief een schakelaar voor tonen/verbergen). Maakt AES-128-decodering mogelijk voor liveweergave (via SDK), archiefweergave, miniaturen en on-the-fly gedecodeerde MP4-downloads. Omdat gecodeerde video wordt gedecodeerd op de CPU in plaats van op de GPU, laat u dit veld leeg voor niet-gecodeerde recorders.
   * **PTZ-schakelaar uitschakelen**: Verbergt PTZ-bedieningen voor alle kanalen op deze recorder (handig voor analoge DVR's met vaste camera's).
3. Klik op **Verbinden** (of **Opslaan**).
4. KVision detecteert automatisch actieve camera's (kanalen) en voegt deze toe aan de recorderlijst.
5. **Kleurgecodeerde acties en NVR-indeling herstellen**: De actieknoppen van de recorderkaart zijn kleurgecodeerd voor snel scannen. Als de vooraf ingestelde rasterindeling van een recorder is verwijderd, klikt u op **NVR-indeling herstellen** om deze opnieuw te maken (automatisch uitgeschakeld als er al een indeling bestaat, inclusief verborgen).
6. **Venster cameralijst (`NvrCamerasWindow`)**: Klik op het monitorpictogram op een recorderkaart om de betegelde cameralijst te openen. Vanaf hier kunt u:
   * **Genereer thumbnails**: haalt achtergrondfoto's op uit substreams, zodat u camera's snel kunt herkennen.
   * **Inactieve NVR/DVR-kanalen uitschakelen**: Gebruik schakelaars per kanaal of bulk (*Selecteer/deselecteer alles*, *Toon uitgeschakelde kanalen*). Uitgeschakelde kanalen worden weggelaten uit de zijbalk Archief (waarbij onnodige retentie- en bewegingsquery's worden overgeslagen), Camera Zoeken, het genereren van batchminiaturen, *Alle kanalen toevoegen* en NVR-vooraf ingestelde rastergroottes, terwijl aangepaste namen bij herontdekking behouden blijven.
   * **PTZ per camera uitschakelen**: Snel schakelen om PTZ-bedieningen voor een individueel kanaal te verbergen.
   * **Video-aanpassing per camera (`Fill` / `Fit` / `Stretch`)**: schakelpictogram met één tegel en bulkactie voor geselecteerde camera's.
   * **Camera's toewijzen (Drag & Drop of Click & Assign)**: Sleep een camerategel rechtstreeks naar een kijkvenster, of selecteer een kijkvenster en klik op de groene **+** knop.
   * **Camera's lokaal hernoemen**: klik op het potloodpictogram om een lokale alias toe te wijzen zonder de NVR zelf te wijzigen (klik op **Reset** om de standaardnaam te herstellen).
7. **SDK-inlogstatuspunt**:
   * **Groen (INGELOGD)**: Actieve Hikvision SDK-sessie (nodig voor PTZ, archief afspelen en downloaden).
   * **Rood (NIET INGELOGD)**: Geen actieve SDK-sessie. Niet-gecodeerde RTSP-livestreams werken nog steeds onafhankelijk (gecodeerde `streamKey`-kanalen vereisen SDK).
8. **NVR Health Status Monitoring (`NvrStatusDialog`)**: KVision controleert recorders op de achtergrond op offline-/inlogfouten, CPU-overbelasting (>85%), hardwarefouten, HDD/S.M.A.R.T. fouten, niet-geformatteerde schijven en volledige schijven zonder lusoverschrijving. De status is toegankelijk via de bovenste balk en de WebUI, met demping van waarschuwingen per recorder en handmatig **Check nu**.
9. **Een recorder verwijderen**: Klik op het rode prullenbakpictogram en voltooi de bevestiging in twee stappen (*Bevestig NVR-verwijdering* -> *Waarschuwing!*). KVision logt uit, verwijdert de recorder uit de configuratie en ruimt de automatisch gegenereerde, vooraf ingestelde rasters op.

---

## 4. Liveweergave en Viewport-overlays

Het hoofdvenster geeft live videostreams weer:
* **Cameraraster**: Geeft tegelijkertijd RTSP-streams of directe Hikvision SDK-streams weer.
* **Streamkwaliteitselectie**: klik met de rechtermuisknop op een tegel om **Hoofdstream** (hoogste kwaliteit) of **Substream** (lagere bandbreedte en belasting) te kiezen. U kunt ook alle *Auto* camera's globaal schakelen in *Instellingen → Decodering & Kwaliteit*.
* **Videopasvorm en beeldverhouding (`Stretch` / `Fit` / `Fill`)**: bepaal hoe camerafeeds hun tegels op drie niveaus vullen:
  * **Globaal** in *Instellingen → Gebruikersinterface* en *Indelings- en rasterhulpmiddelen*.
  * **Per camera** in *Recordercamera's*.
  * **Per viewport** via het met de rechtermuisknop klikbare submenu **Aspect Ratio**, *Viewport-instellingen* of *Layout- en rasterhulpmiddelen* (met een knop **Reset viewports** om handmatige viewport-overschrijvingen te wissen zonder de camera-instellingen op recorderniveau te beïnvloeden).
* **Camera zoeken (`Ctrl+F` / `Ctrl+S`)**: Zoek in alle recorders en lay-outs op naam of IP. Als u op een resultaat klikt, springt u naar de weergave ervan en wordt de tegel gemarkeerd; u kunt een resultaat ook rechtstreeks naar een weergavevenster slepen.
* **Snelle omschakeling naar volledig scherm (dubbelklikken)**: Dubbelklik op een camerategel om deze te maximaliseren naar volledig scherm; dubbelklik nogmaals om het raster te herstellen.
* **Bovenbalk automatisch verbergen**: de bovenste balk vastzetten of automatisch verbergen (configureerbare triggerhoogte in px, vertraging in ms verbergen en achtergrondtransparantie in *Instellingen → Gebruikersinterface*).
* **Multi-monitor en hulpvensters**: Open onafhankelijke hulpvensters via `Ctrl+N` of **Nieuw venster** (limiet `0–3`). KVision onthoudt de doelmonitor van elk venster (gekoppeld aan serienummer, uitvoernaam, model of index - inclusief Linux Wayland / KDE KWin / GNOME), normale afmetingen, positie, status (`windowed`/`maximized`/`fullscreen`), lijst met geopende hulpvensters en de laatst geladen lay-out van elk hulpvenster na opnieuw opstarten. Als u op **Reset vensterposities naar standaard** klikt, worden het hoofdvenster en alle geopende hulpvensters tegelijkertijd teruggezet naar de primaire monitor zonder livestreams te onderbreken.

### Viewport-besturingsoverlays
In de rechterbenedenhoek van elke camerategel (altijd zichtbaar of bij zweven, afhankelijk van de UI-instellingen) bevindt zich een **uniforme gesegmenteerde actiebalk** (met aanpasbare achtergrondtransparantie) met maximaal zes bedieningselementen. In de linkerbovenhoek kunnen ook de verbindingsstatus en een **GPU/CPU-decoderingsbadge** worden weergegeven (met optioneel stuurprogramma en geschatte VRAM-details).

1. **Camerapictogram (momentopname)**: legt een JPEG-frame met eigen resolutie (kwaliteit 98) rechtstreeks vanaf de decoder vast en knippert oranje (`#ff7a00`) gedurende 1 seconde.
2. **Afspeelpictogram (archief)**: Opent `PlaybackWindow` voor die camera, beginnend bij de geconfigureerde terugspoelcompensatie (*Instellingen → Afspelen*).
3. **Gebogen pijlpictogram (snel afspelen / minispeler)**: Speelt de laatste 30 minuten rechtstreeks in de camerategel af zonder Live View te verlaten.
   * **Besturing**: Afspelen/pauzeren, tijdstempel en relatieve offset (bijv. `-12:34`), interactieve tijdlijnschuifregelaar met blauwgroen opnamesegmenten, snelheidsschakelaar (`1x`, `2x`, `4x`) en sluitknop (`✕`).
   * **Zoomen en pannen**: volledige interactieve selectiekaderzoom en middelklik-pannen werken in de minispeler.
4. **1:1-pictogram (native schaal)**: Geeft video pixel voor pixel weer in de oorspronkelijke resolutie zonder uitrekken (gemarkeerd in helder groenblauw indien actief).
5. **Vergrootglaspictogram (interactief zoomen)**: Sleep een rechthoek om digitaal in te zoomen op een gebied:
   * **Proportionele zoom**: Houd **Shift** ingedrukt tijdens het slepen om een beeldverhouding van 16:9 te vergrendelen.
   * **Pan Zoom**: Houd de **middelste muisknop** ingedrukt en sleep om rond de ingezoomde afbeelding te pannen (Live, Archief en Minispeler).
   * **Reset**: klik op het rood omrande min-vergrootglas om terug te keren naar het volledige frame.
6. **Pictogram met vier pijlen (PTZ-bediening)**: wordt alleen weergegeven op kanalen die geschikt zijn voor PTZ (automatisch onderzocht via ISAPI `PTZCtrlProxy` / `PTZCtrl`; blijft zichtbaar als de mogelijkheden niet kunnen worden bepaald). Per recorder of per camera uit te zetten. Klik om het PTZ-pad op het scherm te schakelen:
   * **8-weg D-pad**: ingedrukt houden om diagonaal te pannen/kantelen/bewegen; loslaten om te stoppen.
   * **Snelheidskeuzeschakelaar (midden)**: `1–7` (standaard `4`). Klik met de linkermuisknop sneller, klik met de rechtermuisknop langzamer.
   * **+ / −**: Optische zoom in/uit terwijl ingedrukt.
   * **Sleephandvat en knop Sluiten**: Sleep de hoekhandgreep om de pad te verplaatsen (dubbelklik om te resetten). Klik op de ronde sluitknop (`×`) in de rechterbovenhoek om de beweging te stoppen, de pad te verbergen en de toetsenbordfocus terug te brengen naar de viewport.
   * **Toetsenbord**: Pijltoetsen pannen/kantelen terwijl ze worden vastgehouden in volledig scherm, 1x1-indeling, of wanneer het PTZ-pad open is (`Esc` sluit het pad in rasterweergave). De beweging stopt automatisch bij focusverlies, bronwisseling of het verlaten van het volledige scherm.

---

## 5. Schermindelingen, voorinstellingen en werkbalk

Beheer opgeslagen lay-outs op het tabblad **Voorinstellingen** (sterpictogram):
* **Maak nieuwe voorinstellingen**: voeg aangepaste lay-outs toe met elk aantal kolommen/rijen (bijvoorbeeld 2x2, 3x3, 4x4).
* **Aangepaste badgekleur en decoderingsmodus**: Wijs een aangepaste badgekleur toe en overschrijf **Videodecodering (`Default` / `GPU` / `CPU`)** per lay-out.
* **Camera's toewijzen en wisselen**: Sleep camera's van *Recordercamera's* of *Camera zoeken* naar een weergavevenster (of selecteer een tegel en klik op **+**). Sleep het ene zichtvenster naar het andere om ze te verwisselen, of klik met de rechtermuisknop op **Weergavevensters verwisselen**.

### Bedieningselementen bovenste werkbalk
1. **Venster sluiten (rood ✕)**: vraagt om bevestiging voor afsluiten.
2. **Pin Bar**: Vergrendelt de bovenste balk zichtbaar of schakelt automatisch verbergen in.
3. **Volledig scherm**: Schakelt over naar volledig scherm.
4. **Minimaliseren**: Minimaliseert het venster en herstelt de vorige staat.
5. **OPTIES**: Opent het linkerzijpaneel (recorders, lay-outs, groepen, instellingen, import/export, changelog, over).
6. **NIEUW VENSTER**: Opent een extra venster met meerdere monitoren.
7. **ZOEKEN**: Opent camera zoeken (`Ctrl+F` / `Ctrl+S`).
8. **NVR STATUS**: Groene of pulserende rode gezondheidsindicator opent `NvrStatusDialog`.
9. **ARCHIEF**: Opent het venster Afspeelarchief.
10. **HANDLEIDING**: Opent dit documentatievenster.
11. **STATS**: Schakelt naar het linkerpaneel Systeemstatistieken.
12. **Vergrendelraster (hangslot)**: Vergrendelt rasterafmetingen tegen onbedoelde wijzigingen.
13. **Rastergrootteknoppen (1x1 tot 9x9)**: Schakelt tussen 1 en 81 gelijktijdige tegels.
14. **Meer opties (Hamburgermenu)**: Opent `Layout & Grid Tools`.
15. **Vooraf ingestelde / weergave- en groepknoppen**: dynamisch weergegeven lay-out en groepsknoppen.

### Hulpmiddelen voor lay-out en raster (`ToolsWindow`)
De vernieuwde `ToolsWindow` toont de actieve weergavekop, ondersteunt volledig scherm voor hulpvensters en sluit met `Esc`:
1. **Gereedschapspaneel ontgrendelen**: Veiligheidsschakelaar voorkomt onbedoelde bewerkingen.
2. **Aangepaste rasterverdeling (`F2` / Vasthouden)**: Houd een knop voor de rastergrootte ingedrukt of selecteer deze en druk op **`F2`** om deze opnieuw te programmeren met een aangepaste asymmetrische splitsing (bijv. `2x3`, `1x4`).
3. **Geometrieverhouding**: Forceer **16:9** of **4:3** rastergeometrie.
4. **Video Fit & Reset-viewports**: Geïntegreerde `Stretch` / `Fit` / `Fill`-selector en **Reset viewports**-knop.
5. **Decodeermodus per lay-out**: Schakel de actieve lay-out tussen *Standaard*, *GPU* en *CPU*.
6. **Rastervergrendeling en celbewerkingen**: gesynchroniseerde rastervergrendelingsschakelaar, **Gemarkeerde cellen samenvoegen** en **Geselecteerde cel splitsen**.

### Lay-outgroepen, opvouwbare dockboxen en volgorde via slepen en neerzetten
De opnieuw ontworpen editor voor **Lay-outgroepen** heeft een lay-out met twee kolommen met een **live voorbeeld in de bovenste balk**, volgorde via slepen en neerzetten, scheidingstekens en duidelijke **Verborgen / Alleen groeperen / Op balk**-schakelaars.

#### Groepen maken, hernoemen en verwijderen
1. Open Opties (**{ICON:options}**) en selecteer **Lay-outgroepen** (onder **Voorinstellingen**).
2. Typ een naam in **Nieuwe groepsnaam...** en klik op **Groep maken** (of druk op **Enter**).
3. Klik op het groepsnaamveld om de naam ervan te wijzigen en bevestig met **Enter**.
4. Het prullenbakpictogram verwijdert alleen de groep (lay-outs blijven intact). **Groep oplossen** verwijdert alle groepen in één keer.

#### Lay-outs toewijzen & "Ook weergeven als niet-gegroepeerd"
* Elke lay-out (**Aangepast**, **NVR-weergave** of **NVR-raster**) kan tot een of meer groepen behoren.
* Als u **Ook weergeven als niet-gegroepeerd** inschakelt, blijft er naast het groepslidmaatschap een onafhankelijke knop voor die lay-out op de bovenste balk staan.

#### Samengevouwen knop versus uitgevouwen vak
* **Samengevouwen**: komt overeen met de hoogte van een standaardweergaveknop, waarbij de groepsnaam in hoofdletters wordt weergegeven (plus de naam van de actieve weergave eronder als een ledenweergave actief is).
* **Uitgevouwen**: animaties verlopen vloeiend naar een container met rand, met een punaisepictogram, een samenvouwpijl (`▾`) en knoppen voor alle toegewezen weergaven.

#### Vastzetten en "Standaard samengevouwen" ({ICON:pin})
* **Verticaal vastgezet (uit)**: blijft uitgevouwen totdat het handmatig wordt samengevouwen.
* **Standaard samengevouwen (aan)**: wordt automatisch samengevouwen wanneer u buiten klikt, van de bovenste balk afgaat, de bovenste balk verbergt of een andere automatisch samenvouwende groep uitvouwt.

#### Ordening via slepen en neerzetten en scheidingstekens voor regeleinden (`↵`)
* Sleep tegels horizontaal in **Bovenste balkvolgorde** om niet-gegroepeerde weergaven, groepen en scheidingstekens te rangschikken.
* Klik op **Scheidingsteken toevoegen** om een `↵ New line`-markering in te voegen (splitst rijen wanneer aangrenzende groepen worden uitgevouwen).
* Alle wijzigingen worden live gesynchroniseerd tussen hoofd- en hulpvensters zonder videostreams te onderbreken.

---

## 6. Paneel Systeemstatistieken (Systeemstatistieken)

Schuift uit vanaf de linkerrand van Live View om de computerstatus en applicatiebelasting te controleren:
* **Dual-Line-diagrammen (totaal systeem vs. KVision)**:
  * **CPU**: Algeheel CPU-gebruik van het systeem naast KVision's eigen proces-CPU-gebruik.
  * **GPU / VRAM**: kernbelasting van grafische kaart en VRAM-gebruik (totaal systeem vs. KVision), plus actieve GPU-slots. Ondersteunt speciale GPU's (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) en **geïntegreerde GPU's** (Intel `i915`/`xe`, AMD APU, Windows gedeeld GPU-geheugen).
  * **RAM**: geheugengebruik van `kvision` en onderliggende processen.
  * **Netwerk**: werkelijke inkomende bitsnelheid voor alle actieve live-, archief- en downloadsessies.
* **Multithreaded (`StatsWorker`)**: de gegevensverzameling wordt uitgevoerd via een speciale thread om te voorkomen dat videoframes wegvallen.
* **Pin wisselen**: Klik op **Openhouden** (pinpictogram) om het paneel uitgevouwen te vergrendelen.

---

## 7. Archiefspeler afspelen

Open via het afspeel-/archiefpictogram op elke camera of recorder om gesynchroniseerde Hikvision-opnamen via meerdere kanalen te bekijken.

### Tijdlijn en bediening:
* **Configureerbare terugspoel-offset**: bij het openen van archiefweergave vanuit Live View springt u terug met de offset die is geconfigureerd in *Instellingen → Afspelen* (`playbackOffsetSeconds`).
* **Configureerbare standaard tijdlijnduur**: stel de standaard zichtbare tijdlijnduur in (`playbackTimelineHours`) in *Instellingen → Afspelen*.
* **Grote rasters in archief pauzeren**: schakel `pauseLargeGridsOnArchive` in (met een cameradrempel) om zware live rasters te pauzeren terwijl u archiefbeelden bekijkt.
* **Navigatie en zoom**: Sleep de tijdlijn naar links/rechts met de muis en zoom soepel in met het scrollwiel.
* **Snelle zoomsnelkoppelingen**: ronde knoppen **1h**, **8h** en **24h** plus het pictogram **Midden (draadkruis)**.
* **Datumnavigatie**: **<** (previous day), **>** (volgende dag), **Kalender**, **Vernieuwen** (wist cache en nieuwe zoekopdrachten) en **Vandaag**.
* **Snelheids- en videorecordsprongen**: **1x**, **2x**, **4x** afspeelsnelheden en **15**, **45**, **60** seconden springknoppen.
* **Beschikbaarheidsbalken en automatisch volgen**: Gekleurde balken tonen opgenomen segmenten op schijf. De rode afspeelkop wordt continu gevolgd en wordt automatisch gecentreerd wanneer de weergave wordt verlaten (gepauzeerd tijdens handmatig slepen).

### Camerazijbalk archiveren
Geeft een overzicht van alle actieve (niet-uitgeschakelde) kanalen op geconfigureerde recorders:
* **Toevoegen en wisselen (slepen en neerzetten of klikken)**: klik op een kanaal (of de **+**-knop ervan) of sleep het naar een spelersslot zonder actieve spelers te onderbreken. Sleep spelers tussen slots om ze te wisselen.
* **Contextmenu**: Klik met de rechtermuisknop op een slot om de hoofd-/substream te wisselen of de speler te sluiten.

---

## 8. Opnames downloaden (Downloader)

Exporteer geselecteerde opnamebereiken rechtstreeks naar MP4 vanuit het venster Afspeelarchief:
1. Klik op het downloadpictogram (pijl omlaag) voor de camera.
2. Selecteer het begin- en eindtijdbereik.
3. Kies het bestemmingspad.
4. Klik op **Downloaden**.

### Geavanceerde downloadfuncties:
* **Sequentieel segment downloaden (delen van 1 GB)**: Splitst automatisch grote bereiken in segmenten van ~1 GB en downloadt/remuxeert deze opeenvolgend via tijdelijke `.pspart`-bestanden in `.mp4`.
* **On-the-fly decryptie (Stream Encryption BETA)**: Recorders met een geconfigureerde `streamKey` decoderen automatisch en voeren afspeelbare `.mp4` bestanden uit.
* **Aangepaste tijdelijke downloadmap (`Default` / `Custom`)**: Kies een speciale map voor tijdelijke `.pspart`-bestanden in *Instellingen → Opslaan* — ideaal voor USB-drives, NAS-shares of in de cloud gesynchroniseerde mappen.
* **Algemene voortgangsvisualisatie**: geeft zowel de voortgang van het huidige onderdeel als het algehele percentage voor alle segmenten weer.
* **Filename IP Cleaning**: Verwijdert automatisch de IP-adressen van de recorder van video- en snapshotbestandsnamen (bijv. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Geavanceerde instellingen en aanpassingen in het optievenster

De zijbalk Opties is georganiseerd in duidelijke hoofdtabbladen en subtabbladen (*Viewport Details* en *Layout & Grid Tools* openen contextueel via rechtsklikken of via het hamburgermenu):

### 1. Recorders (serverpictogram)
Volledige Hikvision NVR/DVR-verbindingsmanager inclusief SDK/HTTP/RTSP-poorten, Stream Key, PTZ-schakelaar, lay-outherstel en camerabeheer met inactieve kanaalwisseling (zie sectie 3).

### 2. Voorinstellingen / weergaven (sterpictogram)
Maak opgeslagen rasterlay-outs, herschik ze via **slepen en neerzetten**, schakel de zichtbaarheid van de bovenste balk in, kies een **badgekleur** en overschrijf **Videodecodering (`Default` / `GPU` / `CPU`)** per lay-out.

#### 2a. Lay-outgroepen (onder Voorinstellingen)
Editor met twee kolommen en live voorbeeld in de bovenste balk: inklapbare ingekaderde groepen, **Standaard samengevouwen** / standaardinstellingen voor vastzetten, **Regeleinde** (`↵`) scheidingstekens, *Verborgen / Alleen groep / Op balk* schakelt, en volgorde slepen en neerzetten (zie sectie 5).

### 3. Instellingen (tandwielpictogram)
* **Algemeen**:
  * **Sta het uitvoeren van meerdere applicatie-instanties toe** (standaard met één exemplaar).
  * **Extra vensterlimiet** (`0–3`).
  * **Onthoud vensterposities, monitoren en geopende vensters na opnieuw opstarten** (`rememberWindowPlacement`).
  * **Onthoud de geladen weergave in hulpvensters na opnieuw opstarten** (`rememberAuxiliaryLayouts`).
  * **Vensterposities opnieuw instellen op standaard** — verplaatst het hoofdvenster en alle geopende hulpvensters terug naar de primaire monitor zonder livestreams te onderbreken.
  * **Genereer volledige diagnostische logbestanden** (`kvision_diagnostic.log`) — ook live schakelbaar zonder opnieuw opstarten vanaf de WebUI.
  * **Automatisch controleren op updates** (elke 12 uur), **Pulserende updategloed dempen** en **Aangepast updatekanaal** (`updateChannel`).
* **Camerastation**:
  * **Voorkom dat de computer in slaap valt terwijl KVision open is** (standaard ingeschakeld).
  * **Voorkom leeglopen van het scherm en screensaver terwijl KVision open is** (standaard ingeschakeld; onder Linux worden D-Bus-remmers automatisch opnieuw opgehaald als desktopservices te laat starten of opnieuw opstarten).
  * **Start KVision op volledig scherm wanneer ik inlog** (Linux XDG automatisch starten buiten Flatpak; Windows `HKCU\...\Run` registersleutel; standaard uitgeschakeld).
* **Audio**:
  * **Audio volledig uitschakelen**.
  * **Het maximaliseren van de camera naar volledig scherm heft het dempen niet op**.
* **NVR-statusbewaking (`NvrMonitoring`)**:
  * Individuele schakelaars voor offline/inlogfouten, CPU-overbelasting (>85%), hardwarefouten van de recorder, HDD-fouten, niet-geformatteerde schijven en volledige schijven zonder lusoverschrijving.
* **Afspelen**:
  * Standaard terugspoel-offset (`playbackOffsetSeconds`), standaard tijdlijnbereik (`playbackTimelineHours`) en **Pauzeer liveweergave op grote rasters wanneer archief geopend is** (`pauseLargeGridsOnArchive` + drempel).
* **Opslaan**:
  * Standaardpad voor snapshots, standaardopnamepad en **Tijdelijke downloadmap (`Default` / `Custom`)** voor `.pspart`-bestanden.
* **Systeemmediaconfiguratie (FFmpeg)**:
  * Algemene standaard FFmpeg-opties voor nieuwe camera's (aanbevolen: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) en de knop **Alle camera's bijwerken**.
  * > [!TIP]
  * > Wijzig bij oudere configuraties `-analyzeduration 0` in `-analyzeduration 100000` (0,1s), zodat camera's zonder audiotracks niet blijven hangen vanwege de time-out van 5 seconden van FFmpeg.
  * `-fflags nobuffer` verlaagt de latentie, maar kan haperen bij onstabiele verbindingen; `-flags low_delay` versnelt het renderen, maar kan B-framestreams bij snelle beweging uitsmeren.
  * Vink **"Algemene FFmpeg-instellingen negeren"** aan in een afzonderlijk dialoogvenster Viewport-instellingen om die tegel uit te sluiten van bulkupdates.
* **Taal**: Systeemstandaard plus **22 extra talen** (totaal 23 landinstellingen).

#### 3a. Gebruikersinterface (onder Instellingen)
* **Contextmenu-instellingen (9 schakelaars)**: Rechtsklikmenu inschakelen, Verwisselen van kijkvensters toestaan, Inschakelen *Camera verwijderen*, Inschakelen *Hernoemen*, Wijzigen van kijkvensterinstellingen toestaan, Schakel *Streamselectie* in, Sta wijzigen van de beeldvensterverhouding toe (*Video passend*), Schakel het samenvoegen en splitsen van kijkvensters in en Schakel *Camera toevoegen* in.
* **Video Fit**: Algemene `Stretch` / `Fit` / `Fill` modus en **Reset viewports** knop.
* **Viewport-overlays**: Kanaalstatus (linksboven), camera-info (linksonder), **decoderingsdetails in badge**, besturingspictogrammen alleen bij aanwijzen, alleen informatievelden bij aanwijzen, **tekengrootte van viewport-badge (`viewportBadgeFontSize`)** en **achtergrondtransparantie van actie- en volumebalk (`0%–100%`)**.
* **Bovenbalk- en venstergedrag**: toon standaard de bovenste balk, **Hover triggerhoogte (px)**, **verberg vertraging (ms)**, **achtergrondtransparantie bovenbalk (`0%–100%`)**, verberg de muiscursor op volledig scherm en **schakel de zoomanimatie van de viewport uit**.

#### 3b. Decodering en kwaliteit (onder Instellingen)
Hardwareversnelling is **strikt opt-in** — KVision gebruikt standaard CPU-decodering:
* **Videodecodering (GPU / CPU)**:
  * Globale modus: `CPU` (standaard) of `Auto (GPU)`.
  * Automatische layout cameradrempel (`maxGpuStreams`) en gedeelde gelijktijdige **GPU-slotlimiet (`1–64`, `maxGpuSlots`)** in alle vensters (live veranderingen worden soepel opnieuw in balans gebracht na 300 ms).
  * **Volledige schermprioriteit** en automatische **VRAM/RAM-beveiliging** (NVML, Linux DRM sysfs, Windows DXGI) met een driver-stroomonderbreker van 30 seconden en `VRAM limit` statusindicator.
  * **Sta GPU-decodering toe in hulpvensters** en **Toon decoderingsdetails in viewport-badge**.
  * Overschrijvingen per lay-out (*Standaard / GPU / CPU*).
* **Prestatieprofiel (zwakke hardware)** (onafhankelijk van CPU/GPU-decodering):
  * **Normaal (volledig)**: oorspronkelijke resolutie, vloeiende schaling, onbeperkte FPS (standaard).
  * **Eco (Smooth)**: configureerbare raster-FPS-limiet (`5 / 8 / 10 / 12 / 15`), B-frame overslaan, slim terugschalen van streams breder dan `960 px` naar `640 px` (waarbij reguliere substreams onaangeroerd blijven) en uitgeschakelde rasterafvlakking.
  * **Ultra-Eco (Keyframes)**: Keyframes alleen op rasters met meer dan 4 camera's.
  * Volledige native kwaliteit en FPS worden automatisch hersteld op volledig scherm, 1:1-modus en snel afspelen.
* **Pauzeer videodecodering en -weergave wanneer het venster is geminimaliseerd**: pauzeer per venster in Windows, X11 en Wayland/KWin terwijl de RTSP-verbindingen actief blijven.
* **Algemene camerastream**: schakel alle *Auto* camera's globaal tussen `Auto`, `Main stream` en `Sub-stream` (handmatig vastgezette camera's behouden hun keuze).

#### 3c. Afstandsbediening — LAN WebUI (onder Instellingen)
Ingebouwd webconfiguratiescherm voor het lokale netwerk (**standaard uitgeschakeld**):
* **Protocol en beveiliging**: standaard ingesteld op **HTTPS (TLS 1.2+)** met een automatisch gegenereerd, zelfondertekend certificaat (of aangepast `.crt`/`.key`), HTTP Digest-authenticatie, configureerbare werkstationnaam en poort (standaard `8787`).
* **WebUI-mogelijkheden**:
  * Bediening per venster voor het hoofd- en elk hulpvenster (indelingsschakelaar, volledig scherm, hulpvensters openen/sluiten, **Identificeer monitoren**-overlay van 3 seconden, persistentieschakelaars voor plaatsing/weergave, vensterposities opnieuw instellen).
  * **Live Grid Preview**: Ondersteunt maximaal `9×9` (81 camera's), on-demand snapshots met behoud van de beeldverhouding en `Video fit`, en een schakelaar **Badges verbergen**.
  * Externe GPU/CPU, slotlimieten, prestatieprofiel, badge-lettergrootte, overlay en contextmenubediening.
  * Realtime tweeregelige statistiekengrafieken (CPU/GPU/VRAM/RAM/netwerk).
  * **NVR-status modaal** (foutdetails, mute per recorder, *Controleer nu*).
  * **Backup Manager (`ConfigBackup`) & Export/Import**: Ontdekt `backups/` en `KVision.conf.bak`, maakt nieuwe back-ups (`0600`), ondersteunt lokaal herstel en import aan de hostzijde met een **verplichte veiligheidsback-up** en **dubbele bevestiging**. Downloads vereisen **HTTPS** en bieden **geen wachtwoorden** (redactie van WebUI-wachtwoorden/-hashes, NVR-wachtwoorden, `streamKey` en RTSP-URL-referenties) of **volledig** (na een beveiligingswaarschuwing).
  * Live **Diagnostische logboekregistratie** en logdownload, alleen-lezen **Auditlogviewer**, updatecontrole en opnieuw opstarten op afstand.
* **IP-toegangsbeheer (alleen desktop/CLI, standaard weigeren)**: staat standaard particuliere LAN-netwerken (RFC 1918) en localhost toe. Ondersteunt individuele IP's, CIDR-subnetten en IPv4-bereiken (blokkeerlijst heeft altijd voorrang op de toelatingslijst), een live IP-tester, openbare/wildcard-waarschuwingen en onlangs geblokkeerde IP's met één klik *+ Toestaan*.
* **30 dagen auditlogboek (`remote_audit.jsonl`)**: Aanhoudend logboek van logins, lockouts, geblokkeerde IP's, servergebeurtenissen en WebUI-acties, alleen voor de eigenaar, met categoriefiltering (*Alles / Logins / Acties / Geblokkeerd*) en zoeken. Retentie (standaard `30` dagen, bereik `1–3650`) kan opzettelijk alleen worden bewerkt via `KVision.conf` of CLI.

### 4. Importeren / exporteren (back-uppictogram)
Breng volledige configuraties (`KVision.conf` / `KVision.ini`) over tussen Linux en Windows met automatische padopschoning, opschoning van incompatibele map-/TLS-certificaatpaden, een veiligheidsback-up vóór import en actieve configuratiebestandspadinformatie.

### 5. Changelog (document-/klokpictogram)
Interactieve releasegeschiedenis van KVision-versies, nieuwe functies en bugfixes.

### 6. Over (infopictogram)
Versie-informatie, auteurscredits, originele `cctv-viewer`-credits, GitHub/support-links en links naar nuttige repository-scripts onder `tools/`.

---

## 10. Sneltoetsen en muisbediening

### Sneltoetsen:
| Toets / snelkoppeling | Actie |
|---|---|
| **F** / **F11** | Schakel de modus Volledig scherm in. |
| **M** | Audio dempen/hervatten (actieve camera met audio). |
| **Ruimte** | Afspelen/pauzeren in het venster Afspeelarchief. |
| **Alt + 1** tot **Alt + 9** | Schakel over naar preset/lay-outindex 1 tot en met 9. |
| **Alt + Pijl-links** | Schakel over naar de vorige preset/lay-out. |
| **Alt + Pijl-rechts** | Ga naar de volgende preset/lay-out. |
| **Pijltoetsen (omhoog/omlaag/links/rechts)** | Navigeer door actieve selectie tussen camerazichtvensters. |
| **Shift + pijltjestoetsen** | Selecteer meerdere aangrenzende vensters (bijvoorbeeld voor het samenvoegen van cellen). |
| **Ctrl + F** / **Ctrl + S** | Camera zoeken openen/wisselen. |
| **Ctrl + N** | Open een nieuw hulpvenster. |
| **Ctrl + Q** | Sluit KVision af (met bevestigingsvraag). |
| **F2** | Bewerk de aangepaste rasterindeling in *Layout- en rasterhulpmiddelen*. |
| **+** / **-** | Optische zoom in/uit (PTZ-compatibele Hikvision-camera's). |
| **Pijltoetsen** (volledig scherm / 1x1 / PTZ-pad open) | Pan/tilt PTZ-compatibele Hikvision-camera's terwijl deze worden vastgehouden; loslaten om te stoppen. |
| **Shift** (selectiekader slepen) | Vergrendel de beeldverhouding van 16:9 tijdens interactieve zoom. |
| **Esc** | Verlaat het volledige scherm / sluit actieve dialogen, sluit het PTZ-pad, *Opties/Instellingen*, *Recordercamera's* of *Lay-out- en rasterhulpmiddelen*. |

### Muisinteractie:
* **Linkermuisknop**:
  * **Dubbelklik** op een camerategel om deze te maximaliseren tot volledig scherm; dubbelklik nogmaals om het raster te herstellen.
  * Versleep de tijdlijn in het afspeelarchief voor soepele navigatie.
* **Middelmuisknop (wielklikken en slepen)**:
  * Digitaal ingezoomde video verschuiven (Live, Archief en Minispeler).
* **Rechtsmuisknop (Contextmenu)**:
  * Opent snelle acties voor de tegel waarop is geklikt (verwijderen, hernoemen, camera toevoegen, hoofd-/substreamselectie, beeldverhouding, samenvoegen/splitsen, viewport-instellingen).
* **Muisscrollwiel**:
  * Zoom in op de tijdlijn in het afspeelarchief.

---

## 11. Momentopnamen maken en padconfiguratie

Maak snapshots van hoge kwaliteit vanuit elke viewport in Live View of Playback Archive.

### Momentopnamen maken:
1. Klik op de overlay van het camerapictogram in de rechterbenedenhoek van een weergavevenster.
2. Het frame wordt opgeslagen als JPEG (kwaliteit 98 – vrijwel verliesvrij).
3. Het camerapictogram knippert gedurende 1 seconde oranje (`#ff7a00`) ter bevestiging.
4. **Volledige resolutie**: archiefmomentopnamen worden vastgelegd met de volledige native decoderresolutie van de stream, ongeacht de tegelgrootte of schermschaal.

### Padconfiguraties opslaan:
1. Ga naar **Instellingen** (tandwielpictogram).
2. Configureer onder **Opslaan**:
   * **Standaardpad voor snapshots**: map voor snapshots (standaard de map OS Pictures, bijvoorbeeld `Pictures/CCTV`).
   * **Standaard opnamepad**: map voor gedownloade MP4-clips (standaard de map OS Videos, bijvoorbeeld `Videos/CCTV`).
   * **Tijdelijke downloadmap (`Default` / `Custom`)**: map voor tijdelijke `.pspart`-bestanden die zijn gemaakt tijdens MP4-exports.
3. Als u op `...` klikt, wordt de systeemeigen mapkiezer van het besturingssysteem geopend.
4. **Browserknopgedrag**: wordt geopend op het geconfigureerde pad als dit bestaat; anders valt u terug naar uw thuismap.

### Instellingen gebruikersinterface (UI):
1. Ga naar **Instellingen → Gebruikersinterface**.
2. Pas tegeloverlays en leesbaarheid aan:
   * **Toon kanaalstatus in de linkerbovenhoek** (standaard ingeschakeld).
   * **Toon camera-informatie in de linkerbenedenhoek** (standaard ingeschakeld).
   * **Toon decoderingsdetails in viewport-badge** (standaard uitgeschakeld) — toont GPU/CPU-stuurprogramma en geschatte VRAM.
   * **Besturingspictogrammen alleen weergeven als u zweeft** (standaard ingeschakeld).
   * **Infovelden alleen weergeven als u erover zweeft** (standaard uitgeschakeld).
   * **Lettergrootte van Viewport-badge** en **Actie- en volumebalkachtergrondtransparantie** (`0%–100%`).

---

## 12. Headless CLI-afstandsbediening en versie-inspectie (SSH / console)

KVision bevat een headless consolemodus die **zonder een desktopweergaveserver (`DISPLAY` / Wayland)** draait, waardoor het ideaal is voor het beheren van een camerawerkstation via SSH. Het communiceert met de actieve desktopinstantie via een door de gebruiker gedefinieerde lokale IPC-socket (`kvision-ctl-<hash>`) - op Linux is `libPlayCtrl.so` lui geladen, dus stdout- en `--json`-uitvoer bevatten geen `XOpenDisplay`-ruis.

### Basiscommando's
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

### Algemene opties

* `-c, --config <path>` — target een aangepast `KVision.conf`/`KVision.ini`-bestand.
* `--demo` — richt zich op een geïsoleerde `--demo`-modusinstantie.
* `--json` — voert machineleesbare JSON uit (werkt netjes met `jq`).
* `--require-running` — sluit af met een fout als er geen overeenkomende KVision-instantie actief is.
* `-u, --user <name>` — HTTP Digest-gebruikersnaam.
* `--password-prompt` / `--password-stdin` — voer het wachtwoord veilig in zonder het in de shell-geschiedenis of `ps` achter te laten (min. 8 tekens).
* `-p, --port <1024-65535>` — WebUI-luisterpoort (standaard `8787`).
* `--https` / `--http` — serveren via TLS 1.2+ (standaard) of gewone HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — gebruik aangepaste PEM-certificaat/sleutelbestanden of genereer het automatisch zelfondertekende certificaat opnieuw.
* `--station-name <name>` — aangepaste werkstationnaam weergegeven in de WebUI-header.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — schakel RFC 1918 LAN en localhost-toegang in.
* `--allow-ip <rules>` / `--block-ip <rules>` — Toelatingslijst en blokkeerlijst voor IP/CIDR/IPv4-bereik (de blokkeerlijst heeft altijd voorrang op de toelatingslijst).
* `--audit-retention <days>` — Bewaartermijn auditlogboek (`1–3650` dagen).

### Offline terugval- en beveiligingsopmerkingen

* **Als KVision niet actief is**, valideert `kvision remote enable|config|disable` alle invoer en slaat deze offline op in `KVision.conf` (inclusief de Digest `passwordHash`), zodat ze automatisch van toepassing zijn bij de volgende keer opstarten. Geef `--require-running` door in automatiseringsscripts om een ​​live exemplaar te vereisen.
* **Als KVision actief is**, zijn updates onmiddellijk van toepassing en worden ze live gesynchroniseerd met *Instellingen → Afstandsbediening* als het venster Instellingen geopend is.
* **Gebruikerseigendom**: De lokale IPC-socket is beperkt tot dezelfde OS-gebruiker die KVision op het bureaublad draait. Als u verbinding maakt via SSH als `root`, voert u `sudo -u <desktop-user> kvision remote ...` uit.
* Werkt op dezelfde manier met verpakte binaire bestanden en `.AppImage`-bestanden (gebruik het volledige pad naar `.AppImage` als dit niet in `$PATH` staat).
