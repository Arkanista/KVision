# Brugermanual til KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Support KVision:** Hvis du finder denne software nyttig og nyder at bruge den, kan du støtte udviklingen af den ved at [købe mig en kop kaffe](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Denne brugsanvisning er blevet automatisk oversat og formateret med hjælp fra kunstig intelligens (AI).

**KVision** er en avanceret VMS (Video Management System) klasse desktopapplikation designet til samtidig visning af live videostreams (RTSP/ONVIF) og integration med Hikvision NVR/DVR-optagere (både i Live-tilstand og Afspilningsarkivtilstand).

Programmet er optimeret til stabilitet, jævn drift (60 FPS) og minimalt systemressourceforbrug.

---

## Indholdsfortegnelse
1. [Beskrivelse af knaphandlinger](#1-description-of-button-actions)
2. [Installation og lancering](#2-installation-and-launching)
3. [Administration af NVR/DVR-optagere](#3-managing-nvrdvr-recorders)
4. [Live View og Viewport Overlays](#4-live-view-and-viewport-overlays)
5. [Skærmlayouts, forudindstillinger og værktøjslinje](#5-screen-layouts-presets-and-toolbar)
6. [Systemstatistikpanel (Systemstatistik)](#6-system-statistics-panel-system-stats)
7. [Afspilningsarkivafspiller](#7-playback-archive-player)
8. [Downloading af optagelser (Downloader)](#8-downloading-recordings-downloader)
9. [Avancerede indstillinger og tilpasning i vinduet Indstillinger](#9-advanced-settings-and-customization-in-options-window)
10. [Tastaturgenveje og musekontroller](#10-keyboard-shortcuts-and-mouse-controls)
11. [Optagelse af snapshots og stikonfiguration](#11-taking-snapshots-and-path-configuration)
12. [Hovedløs CLI-fjernbetjening og versionsinspektion (SSH / konsol)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Beskrivelse af knaphandlinger

Dette afsnit beskriver betydningen af alle ikoner og knapper, der bruges i applikationen.

### Øverste værktøjslinje
* {ICON:quit} **Luk vinduet**: Beder om bekræftelse og afslutter programmet rent.
* {ICON:pin} **Pin Bar**: Låser den øverste bjælke udvidet eller tillader den automatisk at skjule, når markøren forlader.
* {ICON:fullscreen} **Fuld skærm**: Skifter fuldskærmstilstand til det aktive vindue.
* {ICON:minimize} **Minimer**: Minimerer vinduet til systemets proceslinje.
* {ICON:options} **Valgmuligheder**: Åbner eller lukker sidepanelet med optagere, layouts, indstillinger og værktøjer.
* {ICON:new_window} **Nyt vindue**: Åbner et uafhængigt hjælpevindue til kameravisning med flere skærme.
* {ICON:search} **Kamerasøgning (`Ctrl+F` / `Ctrl+S`)**: Åbner hurtig kamerasøgning efter navn eller IP på tværs af alle optagere og layouts.
* {ICON:nvr_status} **NVR-sundhedsstatus**: Grøn (OK) eller pulserende rød (fejl) overvågningsindikator — klik for at åbne `NvrStatusDialog`.
* {ICON:archive} **Arkiv**: Åbner vinduet Afspilningsarkiv.
* {ICON:instructions} **Manual**: Åbner dette brugervejledningsvindue.
* {ICON:stats} **Statistik**: Skifter venstre systemovervågningspanel (CPU, RAM, GPU, VRAM, netværk).
* {ICON:lock} **Lås gitter**: Forhindrer utilsigtet redigering eller ændring af størrelsen på kameragitteret.
* {ICON:hamburger} **Flere muligheder**: Åbner avancerede layout- og gitterværktøjer (formatforhold, afkodning, asymmetrisk cellesammenfletning).

### Viewport-overlejringer (kameraer)
* {ICON:snapshot} **Snapshot**: Optager en JPEG-ramme i fuld opløsning direkte fra dekoderen.
* {ICON:play} **Camera Archive**: Åbner arkivafspilning for det kamera med den konfigurerede tilbagespolingsforskydning.
* {ICON:quick_play} **Hurtig afspilning (miniafspiller)**: Afspiller de sidste 30 minutter direkte inde i kamerafeltet uden at forlade Live View eller åbne hele arkivvinduet.
* {ICON:grid_1x1} **1:1-tilstand**: Viser videoen med dens oprindelige pixelopløsning uden at strække sig.
* {ICON:zoom_in} **Zoom ind**: Aktiverer interaktiv markeringszoom. Hold `Shift` nede, mens du trækker for at låse et 16:9-forhold. Hold og træk den midterste museknap for at panorere den zoomede visning.
* {ICON:zoom_out} **Nulstil zoom**: Afslutter digital zoom og gendanner hele kameraets ramme.
* {ICON:ptz} **PTZ-kontrol**: Åbner 8-vejs D-pad på skærmen, hastighedsvælger (`1–7`), optisk zoom (`+` / `−`), trækhåndtag og lukkeknap (`×`) for PTZ-kompatible Hikvision-kameraer.
* {ICON:speaker_unmute} **Slå lyd fra**: Indikerer aktiv lyd; klik for at slå lyden fra.
* {ICON:speaker_mute} **Slå lyd til**: Indikerer dæmpet lyd; klik for at slå lyden til.

### Afspilningsarkivvindue

**Top Bar:**
* {ICON:close} **Luk**: Lukker vinduet Afspilningsarkiv.
* {ICON:pin} **Pin Bar**: Låser den øverste bjælke udvidet eller tillader automatisk skjul.
* {ICON:fullscreen} **Fuld skærm**: Skifter fuldskærmstilstand.
* {ICON:sidebar} **Vis/skjul sidebjælke**: Skifter kamera- og optagerlistens sidebjælke.
* {ICON:timeline_show} / {ICON:timeline_hide} **Vis/skjul tidslinje**: Skifter den nederste tidslinje og navigationskontrollerne.
* {ICON:video_folder} **Videomappe**: Åbner systemmappen, der indeholder downloadede MP4-klip.
* {ICON:photo_folder} **Snapshots-mappe**: Åbner systemmappen, der indeholder gemte snapshots.
* Gitterknapper `1x1`, `1x2`, `2x1`, `2x2`: Skifter samtidig afspilning mellem 1, 2 (vandret/lodret) eller 4 kameraer.

**Nederste bjælke og tidslinje:**
* {ICON:prev_day} **Forrige dag**: Springer til den foregående dags optagelser.
* {ICON:calendar_select} **Datovælger (kalender)**: Åbner en interaktiv kalender for at vælge en dato.
* {ICON:next_day} **Næste dag**: Springer til næste dags optagelser.
* {ICON:today} **I dag**: Springer direkte tilbage til dagens optagelser.
* {ICON:refresh_recordings} **Opdater optagelser**: Rydder cache og forespørger igen optageren for tilgængelige segmenter.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Tidslinjezoom**: Indstiller den synlige tidslinje til 1 time, 8 timer eller 24 timer.
* {ICON:timeline_center} **Center tidslinje**: Centrerer tidslinjevisningen på det aktuelle afspilningshoved.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Afspilningshastighed**: Skifter mellem 1x, 2x og 4x hastighed.
* {ICON:download} **Download**: Åbner optagelseseksportværktøjet for at gemme et klip på disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Gå tilbage**: Spoler tilbage med 60, 45 eller 15 sekunder.
* {ICON:play} / {ICON:pause} **Afspil / Pause**: Starter eller pauser arkivafspilning.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Hop frem**: Springer fremad med 15, 45 eller 60 sekunder.

**Andre diagnose- og kontrolikoner:**
* {ICON:calendar} **Kalender**: Kalender-relaterede handlinger.
* {ICON:clock} **Tid**: Tidsnavigation og områdevalg.
* {ICON:zoom} **Skala**: Zoom af visninger og tidslinjer.
* {ICON:timeline_toggle} **Tidslinjeskift**: Tidslinjesynlighed og opdatering.
* {ICON:trash} **Slet**: Fjerner sikkert konfigurerede optagere eller layouts.
* {ICON:warning} **Advarsel**: Vigtige systemmeddelelser og bekræftelsesdialoger.

---

## 2. Installation og lancering

Forudbyggede pakker til alle understøttede platforme udgives på [GitHub-udgivelser](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installationsprogram:** Download og kør `KVision-windows-x64-setup.exe`.
* **Bærbar:** Udpak `KVision-windows-x64.zip` til en hvilken som helst mappe og kør `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Sådan installeres fra den forudbyggede pakke:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Dette installerer applikationen, `.desktop`-starteren og Hikvision SDK-bibliotekerne under `/usr/lib/kvision`.

### Debian / Ubuntu (forudbygget `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Gør eksekverbar og kør (delta-opdateringer understøttes via den medfølgende `.zsync`-fil):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux Flatpak
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Bygning fra kilde (Linux)
Hvis du foretrækker at bygge manuelt:

1. Installer build- og runtime-afhængigheder. På Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurer med CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Udarbejde:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installere:
   ```bash
   sudo cmake --install build
   ```

### Bygger på Ubuntu / Debian (og derivater)

#### Mulighed A: Quick Installer Script (anbefalet)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Mulighed B: Manuel konstruktion trin-for-trin
1. Aktiver `universe`-lageret (påkrævet på Ubuntu 22.04 / 24.04 til Qt5 multimediepakker) og installer afhængigheder:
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
2. Konfigurer og byg:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installere:
   ```bash
   sudo cmake --install build
   ```

### Lancering og nyttige CLI-flag
Start KVision fra din programmenu eller ved at køre:
```bash
kvision
```

Almindelige opstartsflag:
* `--full-screen` — start med det samme i fuldskærmstilstand (bruges også ved autostart af login).
* `-c, --config <path>` — brug en brugerdefineret `KVision.conf` / `KVision.ini` konfigurationsfil.
* `--verbose` — udskriv detaljerede diagnostiske logfiler til konsollen (`[PTZ]`, GPU, WebUI osv.).
* `--demo` — start isoleret demotilstand med virtuelle kameraer og PTZ-simulering (rører ikke din rigtige konfiguration).
* `--auxiliary` — internt flag, der bruges til at skabe ekstra multi-monitor vinduer.

Hovedløse CLI-kommandoer (`kvision version`, `kvision status`, `kvision remote ...`), der kører uden en skærmserver, er dokumenteret i [Afsnit 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Fejlfinding: Live View og videostreams (Ubuntu / Debian)

#### Kameraer registreres, men fliser viser en sort skærm eller et udråbstegn
1. **Manglende QtMultimedia plugins på Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Uden `libqt5multimedia5-plugins` kan Qt Quick `VideoOutput` ikke gengive dekodede frames.

2. **RTSP-transportprotokol (UDP blokeret):**
   De fleste routere (især med NAT/port forwarding) og mange Hikvision-optagere blokerer UDP-pakker. Åbn **Optagere**, rediger optageren, og skift **RTSP Transport** fra `Auto` eller `UDP` til **`TCP`**.

3. **Fuld installation påkrævet (`sudo cmake --install build`):**
   Kør ikke KVision direkte fra `build/` uden at installere. `sudo cmake --install build` kopierer Hikvision SDK-bibliotekerne til `/usr/lib/x86_64-linux-gnu/kvision`, som er påkrævet for arkivafspilning.

4. **Test RTSP-strømmen uden for KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Hvis `ffplay` spiller korrekt med `-rtsp_transport tcp`, mens KVision viser en sort skærm, skal du installere `libqt5multimedia5-plugins`.

5. **Test lokalt med den indbyggede NVR-simulator:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Tilføj en optager i KVision ved hjælp af IP `127.0.0.1`, HTTP-port `17080`, RTSP-port `17554`, bruger `admin`, adgangskode `12345`, og transporter `TCP`, og klik derefter på **Find kameraer** og gem. Hvis testdiagrammer med levende ure vises, fungerer KVision korrekt, og problemet ligger i netværket eller fysiske NVR-indstillinger.

### Fejlfinding af skærmskalering (KDE Plasma)

Siden v2.4.4 detekterer og anvender KVision automatisk brøkskalering af skrivebordet (125 %, 145 %, 150 %) konfigureret i KDE Plasma.

#### Native Wayland Support
For optimal skalering og ydeevne under Wayland skal du installere `qt5-wayland` (Arch / Manjaro / CachyOS) eller `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuel tilsidesættelse af skalering
For at fremtvinge en specifik skaleringsfaktor (f.eks. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Håndtering af NVR/DVR-optagere

Sådan konfigurerer du en Hikvision-optager:
1. Åbn sideindstillingspanelet, og vælg fanen **Optagere** (serverikon).
2. Indtast enhedsforbindelsesindstillingerne:
   * **IP-adresse**: Optagerens netværksadresse.
   * **SDK-port**: Hikvision SDK-port (standard `8000`).
   * **HTTP/ISAPI-port**: HTTP/ISAPI-port til kameragenkendelse og kontrol af PTZ-kapacitet (standard `80`).
   * **RTSP-port**: RTSP-videostreamingport (standard `554`).
   * **RTSP Transport**: `TCP`, `UDP`, eller `Auto` (`TCP` anbefales).
   * **Brugernavn**: Optagerbrugernavn (f.eks. `admin`).
   * **Adgangskode**: Optageradgangskode.
   * **Stream Key (BETA, valgfri)**: For optagere med Hikvision *Stream Encryption* aktiveret, skal du indtaste den versalfølsomme bekræftelseskode (inkluderer en vis/skjul-skift). Aktiverer AES-128-dekryptering til live-visning (via SDK), arkivafspilning, miniaturebilleder og dekrypterede MP4-downloads. Fordi krypteret video afkodes på CPU'en i stedet for GPU'en, skal du lade dette felt stå tomt for ukrypterede optagere.
   * **Deaktiver PTZ-skift**: Skjuler PTZ-kontroller for alle kanaler på denne optager (nyttigt til analoge DVR'er med faste kameraer).
3. Klik på **Opret forbindelse** (eller **Gem**).
4. KVision registrerer automatisk aktive kameraer (kanaler) og føjer dem til optagerlisten.
5. **Farvekodede handlinger & Gendan NVR-layout**: Optagerkortets handlingsknapper er farvekodede til hurtig scanning. Hvis en optagers forudindstillede gitterlayout blev slettet, skal du klikke på **Gendan NVR-layout** for at genskabe det (automatisk deaktiveret, når et layout allerede eksisterer, inklusive skjulte).
6. **Kameralistevindue (`NvrCamerasWindow`)**: Klik på skærmikonet på et optagerkort for at åbne kameralisten med fliser. Herfra kan du:
   * **Generer thumbnails**: Henter baggrundsbilleder fra understrømme, så du hurtigt kan genkende kameraer.
   * **Deaktiver inaktive NVR/DVR-kanaler**: Brug pr. kanal eller bulk-skift (*Vælg/fravælg alle*, *Vis deaktiverede kanaler*). Deaktiverede kanaler udelades fra Arkiv-sidebjælken (springer unødvendige tilbageholdelses- og bevægelsesforespørgsler over), kamerasøgning, batch-miniaturegenerering, *Tilføj alle kanaler* og NVR-forudindstillede gitterstørrelser, mens brugerdefinerede navne bevares på tværs af genopdagelse.
   * **Deaktiver PTZ pr. kamera**: Hurtig skift for at skjule PTZ-kontroller for en individuel kanal.
   * **Videotilpasning pr. kamera (`Fill` / `Fit` / `Stretch`)**: Skift-ikon med enkelt flise og massehandling for udvalgte kameraer.
   * **Tildel kameraer (Træk & slip eller Klik & Tildel)**: Træk en hvilken som helst kameraflise direkte ind i en visningsport, eller vælg en visningsport og klik på den grønne **+** knap.
   * **Omdøb kameraer lokalt**: Klik på blyantikonet for at tildele et lokalt alias uden at ændre selve NVR'en (klik på **Nulstil** for at gendanne standardnavnet).
7. **SDK Login Status Dot**:
   * **Grøn (LOGGET IND)**: Aktiv Hikvision SDK-session (nødvendig til PTZ, arkivafspilning og downloads).
   * **Rød (IKKE LOGGET IND)**: Ingen aktiv SDK-session. Ukrypterede RTSP-livestreams fungerer stadig uafhængigt (krypterede `streamKey`-kanaler kræver SDK).
8. **NVR-sundhedsstatusovervågning (`NvrStatusDialog`)**: KVision undersøger optagere i baggrunden for offline-/loginfejl, CPU-overbelastning (>85%), hardwarefejl, HDD/S.M.A.R.T. fejl, uformaterede drev og fulde drev uden loop overskrivning. Status er tilgængelig fra den øverste bjælke og WebUI, med dæmpning af alarmer pr. optager og manuel **Tjek nu**.
9. **Fjernelse af en optager**: Klik på det røde papirkurvsikon og fuldfør totrinsbekræftelsen (*Bekræft NVR-sletning* -> *Advarsel!*). KVision logger ud, fjerner optageren fra konfigurationen og rydder op i dens autogenererede forudindstillede gitter.

---

## 4. Live View og Viewport Overlays

Hovedvinduet gengiver live videostreams:
* **Camera Grid**: Viser RTSP-streams eller direkte Hikvision SDK-streams samtidigt.
* **Valg af streamkvalitet**: Højreklik på en flise for at vælge **Main Stream** (højeste kvalitet) eller **Sub Stream** (lavere båndbredde og belastning). Du kan også skifte alle *Auto* kameraer globalt i *Indstillinger → Afkodning og kvalitet*.
* **Video Fit & Aspect Ratio (`Stretch` / `Fit` / `Fill`)**: Styr, hvordan kamerafeeds fylder deres fliser på tre niveauer:
  * **Globalt** i *Indstillinger → Brugergrænseflade* og *Layout & Grid Tools*.
  * **Pr. kamera** i *Optagerkameraer*.
  * **Pr. viewport** via højreklik på **Aspect Ratio**-undermenuen, *Viewport Settings* eller *Layout & Grid Tools* (med en **Nulstil viewports**-knap for at rydde manuelle viewport-tilsidesættelser uden at påvirke kameraindstillingerne på optagerniveau).
* **Kamerasøgning (`Ctrl+F` / `Ctrl+S`)**: Søg på tværs af alle optagere og layouts efter navn eller IP. Hvis du klikker på et resultat, springes til dets visning og fremhæver flisen; du kan også trække et resultat direkte til en hvilken som helst visningsport.
* **Hurtig skift af fuld skærm (dobbeltklik)**: Dobbeltklik på et kamerafelt for at maksimere det til fuld skærm; dobbeltklik igen for at gendanne gitteret.
* **Top bjælke automatisk skjul**: Fastgør eller skjul automatisk den øverste bjælke (konfigurerbar triggerhøjde i px, skjul forsinkelse i ms og baggrundsgennemsigtighed i *Indstillinger → Brugergrænseflade*).
* **Multi-monitor og hjælpevinduer**: Åbn uafhængige hjælpevinduer via `Ctrl+N` eller **Nyt vindue** (grænse `0–3`). KVision husker hvert vindues målmonitor (matchet med serienummer, outputnavn, model eller indeks - inklusive Linux Wayland / KDE KWin / GNOME), normale dimensioner, position, tilstand (`windowed`/`maximized`/`fullscreen`), liste over åbne hjælpevinduer og hvert hjælpevindues sidste genstartsindlæste layout. Ved at klikke på **Nulstil vinduespositioner til standard** flyttes hovedvinduet og alle åbne hjælpevinduer tilbage til den primære skærm samtidigt uden at afbryde livestreams.

### Viewport Control Overlays
I nederste højre hjørne af hver kameraflise (altid synlig eller ved at holde musen, afhængigt af UI-indstillingerne) sidder en **forenet segmenteret handlingslinje** (med justerbar baggrundsgennemsigtighed) med op til seks kontroller. Det øverste venstre hjørne kan også vise forbindelsesstatus og et **GPU/CPU-dekodningsmærke** (med valgfri driver og estimerede VRAM-detaljer).

1. **Kameraikon (snapshot)**: Optager en naturlig opløsning JPEG-ramme (kvalitet 98) direkte fra dekoderen og blinker orange (`#ff7a00`) i 1 sekund.
2. **Afspilningsikon (arkiv)**: Åbner `PlaybackWindow` for det kamera, der starter ved den konfigurerede tilbagespolingsforskydning (*Indstillinger → Afspilning*).
3. **Krumt pilikon (hurtig afspilning/miniafspiller)**: Afspiller de sidste 30 minutter direkte inde i kamerafeltet uden at forlade Live View.
   * **Kontrol**: Afspil/pause, tidsstempel og relativ offset (f.eks. `-12:34`), interaktiv tidslinjeskyder med blågrønne optagelsessegmenter, hastighedsskift (`1x`, `2x`, `4x`) og lukkeknap (`✕`).
   * **Zoom og panorering**: Fuld interaktiv markeringszoom og panorering med midterklik fungerer inde i miniafspilleren.
4. **1:1-ikon (Native Scale)**: Viser video pixel-for-pixel i dens oprindelige opløsning uden at strække sig (fremhævet i lys blågrøn, når aktiv).
5. **Forstørrelsesikon (interaktiv zoom)**: Træk et rektangel for at zoome digitalt ind i et område:
   * **Proportional zoom**: Hold **Shift** nede, mens du trækker for at låse et billedformat på 16:9.
   * **Panér zoom**: Hold **midterste museknap** nede, og træk for at panorere rundt i det zoomede billede (Live, Arkiv og Mini-afspiller).
   * **Nulstil**: Klik på minusforstørrelsen med røde kanter for at vende tilbage til hele billedet.
6. **Fire-pile-ikon (PTZ-kontrol)**: Vises kun på PTZ-kompatible kanaler (auto-probed via ISAPI `PTZCtrlProxy` / `PTZCtrl`; forbliver synligt, hvis kapaciteter ikke kan bestemmes). Kan deaktiveres pr. optager eller pr. kamera. Klik for at skifte PTZ-puden på skærmen:
   * **8-vejs D-pad**: Tryk og hold nede for at panorere/vippe/flytte diagonalt; slip for at stoppe.
   * **Hastighedsvælger (i midten)**: `1–7` (standard `4`). Venstre-klik hurtigere, højre-klik langsommere.
   * **+ / −**: Optisk zoom ind/ud, mens den holdes nede.
   * **Trækhåndtag & Luk-knap**: Træk hjørnehåndtaget for at flytte puden (dobbeltklik for at nulstille). Klik på den cirkulære luk-knap (`×`) i øverste højre hjørne for at stoppe bevægelsen, skjule tastaturet og returnere tastaturfokus til visningsporten.
   * **Tastatur**: Piletasterne panorerer/vipper, mens de holdes i fuld skærm, 1x1-layout, eller når PTZ-puden er åben (`Esc` lukker tastaturet i gittervisning). Bevægelse stopper automatisk ved tab af fokus, kildeskift eller forladelse af fuld skærm.

---

## 5. Skærmlayouts, forudindstillinger og værktøjslinje

Administrer gemte layouts på fanen **Forudindstillinger** (stjerneikon):
* **Opret nye forudindstillinger**: Tilføj tilpassede layouts med et hvilket som helst kolonne-/rækkeantal (f.eks. 2x2, 3x3, 4x4).
* **Brugerdefineret badgefarve og afkodningstilstand**: Tildel en brugerdefineret badgefarve og tilsidesæt **Videoafkodning (`Default` / `GPU` / `CPU`)** pr. layout.
* **Tildel og skift kameraer**: Træk kameraer fra *Optagerkameraer* eller *Kamerasøgning* til en hvilken som helst visningsport (eller vælg en flise og klik på **+**). Træk et visningsområde til et andet for at bytte dem, eller brug højreklik på **Skift visningsport**.

### Øverste kontrolelementer på værktøjslinjen
1. **Luk vinduet (rødt ✕)**: Beder om afslutningsbekræftelse.
2. **Pin Bar**: Låser den øverste bjælke synlig eller aktiverer automatisk skjul.
3. **Fuld skærm**: Skifter fuldskærmstilstand.
4. **Minimer**: Minimerer vinduet og gendanner dets tidligere tilstand.
5. **MULIGHEDER**: Åbner venstre sidepanel (optagere, layout, grupper, indstillinger, import/eksport, ændringslog, om).
6. **NYT VINDU**: Åbner et ekstra vindue med flere skærme.
7. **SØG**: Åbner kamerasøgning (`Ctrl+F` / `Ctrl+S`).
8. **NVR STATUS**: Grøn eller pulserende rød sundhedsindikator åbning `NvrStatusDialog`.
9. **ARKIV**: Åbner vinduet Afspilningsarkiv.
10. **MANUAL**: Åbner dette dokumentationsvindue.
11. **STATS**: Skifter venstre systemstatistik-panel.
12. **Låsegitter (hængelås)**: Låser gitterdimensioner mod utilsigtede ændringer.
13. **Gitterstørrelsesknapper (1x1 til 9x9)**: Skifter mellem 1 og 81 samtidige fliser.
14. **Flere muligheder (Hamburgermenu)**: Åbner `Layout & Grid Tools`.
15. **Forudindstillede / Vis & Gruppeknapper**: Dynamisk gengivet layout og gruppeknapper.

### Layout- og gitterværktøjer (`ToolsWindow`)
Den opdaterede `ToolsWindow` viser den aktive visningsoverskrift, understøtter fuld skærm for hjælpevinduer og lukker med `Esc`:
1. **Lås værktøjsrude op**: Sikkerhedskontakt forhindrer utilsigtede redigeringer.
2. **Custom Grid Division (`F2` / Hold)**: Tryk og hold en gitterstørrelsesknap nede, eller vælg den og tryk på **`F2`** for at omprogrammere den med en brugerdefineret asymmetrisk opdeling (f.eks. `2x3`, `1x4`).
3. **Geometriforhold**: Kraft **16:9** eller **4:3** gittergeometri.
4. **Video Fit & Reset viewports**: Integreret `Stretch` / `Fit` / `Fill` vælger og **Nulstil viewports** knap.
5. **Pr-layout afkodningstilstand**: Skift det aktive layout mellem *Standard*, *GPU* og *CPU*.
6. **Gitterlås- og celleoperationer**: Synkroniseret gitterlås-skift, **Flet fremhævede celler** og **Opdel valgt celle**.

### Layoutgrupper, sammenklappelige dockbokse og træk-og-slip-bestilling
Det nydesignede **Layout Groups**-editor har et layout med to kolonner med et **live-eksempel på øverste bjælke**, træk-og-slip-rækkefølge, separatorer og klare **Skjult/Kun gruppe/På bjælke**.

#### Oprettelse, omdøbning og sletning af grupper
1. Åbn Indstillinger (**{ICON:options}**), og vælg **Layoutgrupper** (under **Forudindstillinger**).
2. Indtast et navn i **Nyt gruppenavn...** og klik på **Opret gruppe** (eller tryk på **Enter**).
3. Klik på gruppenavnsfeltet for at omdøbe det og bekræft med **Enter**.
4. Papirkurvsikonet sletter kun gruppen (layouts forbliver intakte). **Opløs gruppe** fjerner alle grupper på én gang.

#### Tildeling af layout og "Vis også som ugrupperet"
* Ethvert layout (**Custom**, **NVR View** eller **NVR Grid**) kan tilhøre en eller flere grupper.
* Aktivering af **Vis også som ugrupperet** beholder en uafhængig knap for det pågældende layout på den øverste bjælke ud over dets gruppemedlemskab.

#### Sammenklappet knap vs. udvidet boks
* **Skjulet**: Matcher højden på en standardvisningsknap, der viser gruppenavnet med store bogstaver (plus navnet på den aktive visning nedenunder, når en medlemsvisning er aktiv).
* **Udvidet**: Animerer gnidningsløst til en beholder med kanter med et pin-ikon, sammenfoldningspil (`▾`) og knapper til alle tildelte visninger.

#### Fastgørelse og "Skjulet som standard" ({ICON:pin})
* **Fastnet lodret (fra)**: Forbliver udvidet, indtil den klappes sammen manuelt.
* **Skjulet som standard (til)**: Skjuler automatisk, når du klikker udenfor, flytter fra den øverste bjælke, skjuler den øverste bjælke eller udvider en anden automatisk sammenklappende gruppe.

#### Træk-og-slip bestilling og linjeskift-separatorer (`↵`)
* Træk fliser vandret i **Øverste bjælkerækkefølge** for at arrangere ugrupperede visninger, grupper og separatorer.
* Klik på **Tilføj separator** for at indsætte en `↵ New line`-markør (opdeler rækker, når tilstødende grupper udvides).
* Alle ændringer synkroniseres live mellem hoved- og hjælpevinduer uden at afbryde videostreams.

---

## 6. Systemstatistikpanel (Systemstatistik)

Glider ud fra venstre kant af Live View for at overvåge computerens tilstand og applikationsbelastning:
* **Dual-line diagrammer (totalt system vs. KVision)**:
  * **CPU**: Samlet system-CPU-brug sammen med KVisions egen proces-CPU-brug.
  * **GPU/VRAM**: Grafikkortkernebelastning og VRAM-brug (samlet system vs. KVision), plus aktive GPU-slots. Understøtter dedikerede GPU'er (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) og **integrerede GPU'er** (Intel `i915`/`xe`, AMD APU, Windows delt GPU-hukommelse).
  * **RAM**: Hukommelsesbrug af `kvision` og underordnede processer.
  * **Netværk**: Faktisk indgående bitrate på tværs af alle aktive live-, arkiv- og downloadsessioner.
* **Multithreaded (`StatsWorker`)**: Dataindsamling kører på en dedikeret tråd for at undgå, at videoframe falder.
* **Fastgør til/fra**: Klik på **Hold åben** (stiftikon) for at låse panelet udvidet.

---

## 7. Afspilningsarkivafspiller

Åbn via afspil/arkiv-ikonet på ethvert kamera eller optager for at gennemgå synkroniserede Hikvision-optagelser på tværs af flere kanaler.

### Tidslinje og kontroller:
* **Konfigurerbar tilbagespolingsforskydning**: Åbning af arkivafspilning fra Live View hopper tilbage med den offset, der er konfigureret i *Indstillinger → Afspilning* (`playbackOffsetSeconds`).
* **Konfigurerbart standardtidslinjespænd**: Indstil standardvarigheden for den synlige tidslinje (`playbackTimelineHours`) i *Indstillinger → Afspilning*.
* **Sæt store tavler på pause på arkiv**: Aktiver `pauseLargeGridsOnArchive` (med en kameratærskel) for at sætte tunge live-gitter på pause, mens du gennemgår arkivoptagelser.
* **Navigation og zoom**: Træk tidslinjen til venstre/højre med musen og zoom jævnt med rullehjulet.
* **Genveje til hurtig zoom**: Runde knapper **1t**, **8t** og **24t** plus ikonet **Center (trådkors)**.
* **Datonavigation**: **<** (previous day), **>** (næste dag), **Kalender**, **Opdater** (rydder cache og genforespørgsler) og **I dag**.
* **Hastighed & VCR-hop**: **1x**, **2x**, **4x** afspilningshastigheder og **15**, **45**, **60** sekunders springknapper.
* **Tilgængelighedsbjælker & Auto-Follow**: Farvede bjælker viser optagede segmenter på disken. Det røde afspilningshoved spores kontinuerligt og centreres automatisk, når visningen forlades (pause mens du trækker manuelt).

### Arkiv kamera sidebjælke
Viser alle aktive (ikke-deaktiverede) kanaler på tværs af konfigurerede optagere:
* **Tilføj og skift (træk og slip eller klik)**: Klik på en kanal (eller dens **+**-knap) eller træk den til en hvilken som helst spillerplads uden at afbryde kørende spillere. Træk spillere mellem slots for at bytte dem.
* **Kontekstmenu**: Højreklik på et slot for at skifte hoved-/understream eller lukke afspilleren.

---

## 8. Download af optagelser (Downloader)

Eksporter valgte optagelsesområder direkte til MP4 fra vinduet Afspilningsarkiv:
1. Klik på download-ikonet (pil ned) for kameraet.
2. Vælg start- og sluttidsintervallet.
3. Vælg destinationsstien.
4. Klik på **Download**.

### Avancerede downloadfunktioner:
* **Sekventiel segmentdownload (1 GB dele)**: Opdeler automatisk lange områder i ~1 GB-segmenter og downloader/genopretter dem sekventielt via midlertidige `.pspart`-filer til `.mp4`.
* **On-the-fly dekryptering (Stream Encryption BETA)**: Optagere med en konfigureret `streamKey` dekrypterer automatisk og udsender afspilbare `.mp4` filer.
* **Tilpasset midlertidig downloadmappe (`Default` / `Custom`)**: Vælg en dedikeret mappe til midlertidige `.pspart`-filer i *Indstillinger → Gem* — ideel til USB-drev, NAS-shares eller sky-synkroniserede mapper.
* **Visualisering af overordnet fremskridt**: Viser både den aktuelle delfremskridt og den samlede procentdel på tværs af alle segmenter.
* **Filnavn IP-rensning**: Fjerner automatisk optagerens IP-adresser fra video- og snapshot-filnavne (f.eks. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Avancerede indstillinger og tilpasning i vinduet Indstillinger

Indstillinger-sidebjælken er organiseret i klare hovedfaner og underfaner (*Viewport Details* og *Layout & Grid Tools* åbnes kontekstuelt via højreklik eller hamburgermenuen):

### 1. Optagere (serverikon)
Fuld Hikvision NVR/DVR-forbindelsesadministrator inklusive SDK/HTTP/RTSP-porte, Stream Key, PTZ-skift, layoutgendannelse og kamerastyring med inaktiv kanalskiftning (se afsnit 3).

### 2. Forudindstillinger/visninger (stjerneikon)
Opret gemte gitterlayouts, omarranger via **træk-og-slip**, skift topbjælkesynlighed, vælg en **badgefarve**, og tilsidesæt **Videoafkodning (`Default` / `GPU` / `CPU`)** pr. layout.

#### 2a. Layoutgrupper (under forudindstillinger)
To-kolonne editor med live-forhåndsvisning på øverste bjælke: sammenklappelige indrammede grupper, **Skjulet som standard** / pin-standarder, **Linjeskift** (`↵`) separatorer, *Skjult / Kun gruppe / På bjælke* skifter og træk-og-slip-rækkefølge (se afsnit 5).

### 3. Indstillinger (tandhjulsikon)
* **Generelt**:
  * **Tillad at køre flere applikationsforekomster** (enkeltforekomsttilstand som standard).
  * **Grænse for ekstra vindue** (`0–3`).
  * **Husk vinduespositioner, skærme og åbne vinduer efter genstart** (`rememberWindowPlacement`).
  * **Husk indlæst visning i hjælpevinduer efter genstart** (`rememberAuxiliaryLayouts`).
  * **Nulstil vinduespositioner til standard** — flytter hovedvinduet og alle åbne hjælpevinduer tilbage til den primære skærm uden at afbryde livestreams.
  * **Generer fulde diagnostiske logfiler** (`kvision_diagnostic.log`) – kan også slås live uden genstart fra WebUI.
  * **Tjek automatisk for opdateringer** (hver 12. time), **Slå pulserende opdateringslys fra** og **Tilpasset opdateringskanal** (`updateChannel`).
* **Camera Station**:
  * **Forhindr computerens dvale, mens KVision er åben** (aktiveret som standard).
  * **Forebyg skærmblankning og pauseskærm, mens KVision er åben** (aktiveret som standard; på Linux, genindhenter automatisk D-Bus-hæmmere, hvis desktop-tjenester starter sent eller genstarter).
  * **Start KVision i fuld skærm, når jeg logger på** (Linux XDG autostart uden for Flatpak; Windows `HKCU\...\Run` registreringsdatabasenøgle; deaktiveret som standard).
* **Lyd**:
  * **Deaktiver lyd helt**.
  * **Maksimering af kameraet til fuld skærm slår ikke lyden til**.
* **NVR-statusovervågning (`NvrMonitoring`)**:
  * Individuelle skift til offline-/loginfejl, CPU-overbelastning (>85%), optagerhardwarefejl, HDD-fejl, uformaterede drev og fulde drev uden loop-overskrivning.
* **Afspilning**:
  * Standard tilbagespolingsforskydning (`playbackOffsetSeconds`), standardtidslinjespænd (`playbackTimelineHours`) og **Sæt livevisning på pause på store gitter, når Arkiv er åbent** (`pauseLargeGridsOnArchive` + tærskel).
* **Gemmer**:
  * Standard snapshotsti, standardoptagelsessti og **Midlertidig downloadmappe (`Default` / `Custom`)** for `.pspart` filer.
* **System Media Configuration (FFmpeg)**:
  * Globale standardindstillinger for FFmpeg for nye kameraer (anbefalet: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) og knappen **Opdater alle kameraer**.
  * > [!TIP]
  * > På ældre konfigurationer skal du ændre `-analyzeduration 0` til `-analyzeduration 100000` (0.1s), så kameraer uden lydspor ikke går i stå under FFmpegs 5-sekunders timeout.
  * `-fflags nobuffer` sænker latensen, men kan stamme på ustabile links; `-flags low_delay` fremskynder gengivelsen, men kan udtvære B-frame-streams under hurtig bevægelse.
  * Marker **"Ignorer globale FFmpeg-indstillinger"** i en individuel Viewport-indstillinger-dialog for at udelukke denne flise fra masseopdateringer.
* **Sprog**: Systemstandard plus **22 yderligere sprog** (23 lokaliteter i alt).

#### 3a. Brugergrænseflade (under Indstillinger)
* **Kontekstmenuindstillinger (9 skifter)**: Aktiver højrekliksmenu, Tillad skift af visningsporte, Aktiver *Fjern kamera*, Aktiver *Omdøb*, Tillad ændring af visningsportindstillinger, Aktiver *Strømvalg*, Tillad ændring af visningsportsformatforhold (*Videotilpasning*), Aktiver fletning og opdeling af visningsporte* og Aktiver *Tilføj kamera*.
* **Video Fit**: Global `Stretch` / `Fit` / `Fill`-tilstand og **Nulstil visningsporte**-knap.
* **Viewport Overlays**: Kanalstatus (øverst til venstre), kameraoplysninger (nederst til venstre), **dekodningsdetaljer i badge**, kontrolikoner kun ved svævning, infofelter kun ved svævning, **viewport-badgeskriftstørrelse (`viewportBadgeFontSize`)** og **handlings- og lydstyrkebjælkens baggrundsgennemsigtighed (`0%–100%`)**.
* **Den øverste bjælke og vinduesadfærd**: Vis den øverste bjælke som standard, **svæveudløserhøjde (px)**, **skjul forsinkelse (ms)**, **gennemsigtighed i den øverste bjælke i baggrunden (`0%–100%`)**, skjul musemarkøren i fuld skærm og **deaktiver viewport-zoomanimation**.

#### 3b. Afkodning og kvalitet (under Indstillinger)
Hardwareacceleration er **strengt opt-in** — KVision er standard til CPU-afkodning:
* **Videoafkodning (GPU/CPU)**:
  * Global tilstand: `CPU` (standard) eller `Auto (GPU)`.
  * Automatisk layout-kameratærskel (`maxGpuStreams`) og delt samtidig **GPU-slotgrænse (`1–64`, `maxGpuSlots`)** på tværs af alle vinduer (live ændringer afbalancerer jævnt efter 300 ms).
  * **Fuldskærmsprioritet** og automatisk **VRAM/RAM-sikkerhedsvagt** (NVML, Linux DRM sysfs, Windows DXGI) med en 30-sekunders driverafbryder og `VRAM limit` statusindikator.
  * **Tillad GPU-afkodning i ekstravinduer** og **Vis afkodningsdetaljer i viewport-badge**.
  * Per-layout tilsidesættelser (*Standard / GPU / CPU*).
* **Ydeevneprofil (svag hardware)** (uafhængig af CPU/GPU-afkodning):
  * **Normal (fuld)**: Indbygget opløsning, jævn skalering, ubegrænset FPS (standard).
  * **Øko (Smooth)**: Konfigurerbar gitter-FPS-hætte (`5 / 8 / 10 / 12 / 15`), B-frame-overspringning, smart nedskalering af streams bredere end `960 px` til `640 px` (efterlader almindelige understrømme urørt) og deaktiveret gitterudjævning.
  * **Ultra-Eco (Keyframes)**: Keyframes kun på gitter med mere end 4 kameraer.
  * Fuld native kvalitet og FPS gendannes automatisk i fuld skærm, 1:1-tilstand og hurtig afspilning.
* **Sæt videoafkodning og -gengivelse på pause, når vinduet er minimeret**: Pause pr. vindue på tværs af Windows, X11 og Wayland/KWin, mens RTSP-forbindelserne holdes i live.
* **Global Camera Stream**: Skift alle *Auto* kameraer globalt mellem `Auto`, `Main stream` og `Sub-stream` (manuelt fastgjorte kameraer beholder deres valg).

#### 3c. Fjernbetjening — LAN WebUI (under Indstillinger)
Indbygget lokalt netværks webkontrolpanel (**deaktiveret som standard**):
* **Protokol og sikkerhed**: Standard er **HTTPS (TLS 1.2+)** med et automatisk genereret selvsigneret certifikat (eller brugerdefineret `.crt`/`.key`), HTTP Digest-godkendelse, konfigurerbart arbejdsstationsnavn og port (standard `8787`).
* **WebUI-funktioner**:
  * Kontrolelementer pr. vindue for hoved- og hvert ekstravindue (layoutkontakt, fuldskærm, åbne/luk ekstravinduer, 3-sekunders **Identificer skærme** overlejring, skift af placering/visningsvedholdenhed, nulstil vinduespositioner).
  * **Live Grid Preview**: Understøtter op til `9×9` (81 kameraer), on-demand snapshots, der bevarer billedformatet og `Video fit`, og en **Skjul badges**.
  * Fjern-GPU/CPU, slotgrænser, ydeevneprofil, badgeskriftstørrelse, overlejring og kontekstmenukontroller.
  * Dual-line statistikdiagrammer i realtid (CPU/GPU/VRAM/RAM/netværk).
  * **NVR Status modal** (fejldetaljer, mute pr. optager, *Tjek nu*).
  * **Backup Manager (`ConfigBackup`) & eksport/import**: Opdager `backups/` og `KVision.conf.bak`, opretter nye sikkerhedskopier (`0600`), understøtter lokal gendannelse og import på værtssiden med en **obligatorisk sikkerhedskopiering** og **dobbelt bekræftelse**. Downloads kræver **HTTPS** og tilbyder **ingen adgangskoder** (redigering af WebUI-adgangskoder/hashes, NVR-adgangskoder, `streamKey` og RTSP URL-legitimationsoplysninger) eller **fuld** (efter en sikkerhedsadvarsel).
  * Live **Diagnostisk logning til/fra** og log download, skrivebeskyttet **Audit Log viewer**, opdateringskontrol og fjerngenstart.
* **IP-adgangskontrol (kun desktop/CLI, Default-Deny)**: Tillader private LAN-netværk (RFC 1918) og localhost som standard. Understøtter individuelle IP'er, CIDR-undernet og IPv4-områder (blokeringslisten tilsidesætter altid tilladelseslisten), en live IP-tester, offentlige advarsler/wildcard-advarsler og nyligt blokerede IP'er med et-klik *+ Tillad*.
* **30-dages revisionslog (`remote_audit.jsonl`)**: Vedvarende login kun for ejeren af logins, lockouts, blokerede IP'er, serverhændelser og WebUI-handlinger med kategorifiltrering (*Alle / Logins / Handlinger / Blokeret*) og søgning. Retention (standard `30` dage, område `1–3650`) kan kun redigeres med vilje via `KVision.conf` eller CLI.

### 4. Importer/eksporter (backup-ikon)
Overfør komplette konfigurationer (`KVision.conf` / `KVision.ini`) mellem Linux og Windows med automatisk stisanering, oprydning af inkompatibel mappe/TLS-certifikatsti, en sikkerhedskopiering før import og aktiv konfigurationsfilstiinfo.

### 5. Ændringslog (dokument/ur-ikon)
Interaktiv udgivelseshistorik for KVision-versioner, nye funktioner og fejlrettelser.

### 6. Om (info-ikon)
Versionsoplysninger, forfatterkreditter, original `cctv-viewer`-kredit, GitHub/supportlinks og links til nyttige lagerscripts under `tools/`.

---

## 10. Tastaturgenveje og musekontroller

### Tastaturgenveje:
| Tast / genvej | Handling |
|---|---|
| **F** / **F11** | Skift fuldskærmstilstand. |
| **M** | Slå lyd fra/til (aktivt kamera med lyd). |
| **Plads** | Afspil/Pause i vinduet Afspilningsarkiv. |
| **Alt + 1** til **Alt + 9** | Skift til forudindstilling/layoutindeks 1 til 9. |
| **Alt + venstre pil** | Skift til forrige forudindstilling/layout. |
| **Alt + højre pil** | Skift til næste forudindstilling/layout. |
| **Piletaster (op/ned/venstre/højre)** | Naviger aktivt valg mellem kameravisningsporte. |
| **Shift + piletaster** | Vælg flere tilstødende visningsporte (f.eks. til cellefletning). |
| **Ctrl + F** / **Ctrl + S** | Åbn/skift kamerasøgning. |
| **Ctrl + N** | Åbn et nyt hjælpevindue. |
| **Ctrl + Q** | Afslut KVision (med bekræftelsesprompt). |
| **F2** | Rediger tilpasset gitteropdeling i *Layout & Grid Tools*. |
| **+** / **-** | Optisk zoom ind/ud (PTZ-kompatible Hikvision-kameraer). |
| **Piletaster** (fuld skærm / 1x1 / PTZ-pude åben) | Pan/tilt PTZ-kompatible Hikvision-kameraer, mens de holdes; slip for at stoppe. |
| **Shift** (træk markeringsramme) | Lås 16:9 billedformat under interaktiv zoom. |
| **Esc** | Afslut fuld skærm / afvis aktive dialoger, luk PTZ-puden, *Valg/Indstillinger*, *Optagerkameraer* eller *Layout- og gitterværktøjer*. |

### Museinteraktion:
* **Venstre museknap**:
  * **Dobbeltklik** på et kamerafelt for at maksimere det til fuld skærm; dobbeltklik igen for at gendanne gitteret.
  * Træk tidslinjen i afspilningsarkivet for jævn navigation.
* **Knap i midten af musen (klik og træk på hjulet)**:
  * Panorer digitalt zoomet video (Live, Arkiv og Mini-afspiller).
* **Højre museknap (kontekstmenu)**:
  * Åbner hurtige handlinger for den klikkede flise (fjern, omdøb, tilføj kamera, valg af hoved-/understrøm, billedformat, fletning/opdeling, visningsportindstillinger).
* **Rullehjul for mus**:
  * Zoom tidslinjen i afspilningsarkiv.

---

## 11. Optagelse af snapshots og stikonfiguration

Tag snapshots i høj kvalitet fra enhver viewport i Live View eller Playback Archive.

### Optagelse af snapshots:
1. Klik på kameraikonet i nederste højre hjørne af en hvilken som helst visningsport.
2. Rammen gemmes som en JPEG (kvalitet 98 — stort set tabsfrit).
3. Kameraikonet blinker orange (`#ff7a00`) i 1 sekund for at bekræfte.
4. **Fuld opløsning**: Arkivsnapshots optages med streamens fulde native dekoderopløsning uanset flisestørrelse eller skærmskalering.

### Gem stikonfigurationer:
1. Gå til **Indstillinger** (tandhjulsikon).
2. Under **Gemmer** skal du konfigurere:
   * **Standardsnapshotsti**: Mappe til snapshots (standard til OS Pictures-mappen, f.eks. `Pictures/CCTV`).
   * **Standard optagelsessti**: Mappe til downloadede MP4-klip (standard til OS Videos-mappen, f.eks. `Videos/CCTV`).
   * **Midlertidig downloadmappe (`Default` / `Custom`)**: Mappe til midlertidige `.pspart`-filer oprettet under MP4-eksporter.
3. Ved at klikke på `...` åbnes den oprindelige OS-mappevælger.
4. **Browserknapadfærd**: Åbner ved den konfigurerede sti, hvis den findes; ellers falder tilbage til din hjemmemappe.

### Brugergrænsefladeindstillinger (UI):
1. Gå til **Indstillinger → Brugergrænseflade**.
2. Tilpas fliseoverlejringer og læsbarhed:
   * **Vis kanalstatus i øverste venstre hjørne** (standard aktiveret).
   * **Vis kameraoplysninger i nederste venstre hjørne** (standard aktiveret).
   * **Vis afkodningsdetaljer i viewport-badge** (deaktiveret som standard) — viser GPU/CPU-driver og estimeret VRAM.
   * **Vis kun kontrolikoner, når du svæver** (standard aktiveret).
   * **Vis kun infofelter, når du svæver** (standard deaktiveret).
   * **Skriftstørrelse på Viewport-badge** og **gennemsigtighed i baggrunden for handling og lydstyrke** (`0%–100%`).

---

## 12. Hovedløs CLI-fjernbetjening og versionsinspektion (SSH / konsol)

KVision inkluderer en hovedløs konsoltilstand, der kører **uden en desktop-skærmserver (`DISPLAY` / Wayland)**, hvilket gør den ideel til at administrere en kameraarbejdsstation over SSH. Den kommunikerer med den kørende desktop-instans via en brugerdefineret lokal IPC-socket (`kvision-ctl-<hash>`) — på Linux er `libPlayCtrl.so` lazy-loaded, så stdout og `--json` output indeholder ingen `XOpenDisplay` støj.

### Grundlæggende kommandoer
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

### Fælles muligheder

* `-c, --config <path>` — målret mod en brugerdefineret `KVision.conf` / `KVision.ini` fil.
* `--demo` — målret mod en isoleret `--demo`-tilstandsinstans.
* `--json` — output maskinlæsbar JSON (fungerer rent med `jq`).
* `--require-running` — afslut med en fejl, hvis der ikke kører en tilsvarende KVision-instans.
* `-u, --user <name>` — HTTP Digest brugernavn.
* `--password-prompt` / `--password-stdin` — indtast adgangskoden sikkert uden at efterlade den i shell-historikken eller `ps` (min. 8 tegn).
* `-p, --port <1024-65535>` — WebUI-lytteport (standard `8787`).
* `--https` / `--http` — tjener over TLS 1.2+ (standard) eller almindelig HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — brug brugerdefinerede PEM-certifikat/nøglefiler eller genskab det automatisk selvsignerede certifikat.
* `--station-name <name>` — brugerdefineret arbejdsstations navn vist i WebUI-headeren.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — skift RFC 1918 LAN og lokal værtsadgang.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4-område tilladelsesliste og blokeringsliste (blokeringsliste tilsidesætter altid tilladelsesliste).
* `--audit-retention <days>` — opbevaringsperiode for revisionslog (`1–3650` dage).

### Offline Fallback & Sikkerhedsnotater

* **Når KVision ikke kører**, validerer `kvision remote enable|config|disable` alle input og gemmer dem offline til `KVision.conf` (inklusive Digest `passwordHash`), så de anvendes automatisk ved næste opstart. Send `--require-running` i automatiseringsscripts for at kræve en live-instans.
* **Når KVision kører**, gælder opdateringer med det samme og synkroniseres live til *Indstillinger → Fjernbetjening*, hvis vinduet Indstillinger er åbent.
* **Brugerejerskab**: Den lokale IPC-socket er begrænset til den samme OS-bruger, der kører KVision på skrivebordet. Hvis du forbinder via SSH som `root`, skal du køre `sudo -u <desktop-user> kvision remote ...`.
* Fungerer identisk med pakkede binære filer og `.AppImage`-filer (brug den fulde sti til `.AppImage`, hvis den ikke er i `$PATH`).
