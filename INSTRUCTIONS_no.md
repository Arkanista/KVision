# Brukerhåndbok for KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Støtt KVision:** Hvis du synes denne programvaren er nyttig og liker å bruke den, kan du støtte utviklingen ved å [kjøpe meg en kaffe](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Denne bruksanvisningen er automatisk oversatt og formatert ved hjelp av kunstig intelligens (AI).

**KVision** er en avansert VMS (Video Management System) klasse skrivebordsapplikasjon designet for samtidig visning av live videostrømmer (RTSP/ONVIF) og integrasjon med Hikvision NVR/DVR-opptakere (både i Live-modus og Playback-arkivmodus).

Programmet er optimert for stabilitet, jevn drift (60 FPS) og minimalt systemressursforbruk.

---

## Innholdsfortegnelse
1. [Beskrivelse av knappehandlinger](#1-description-of-button-actions)
2. [Installasjon og lansering](#2-installation-and-launching)
3. [Administrere NVR/DVR-opptakere](#3-managing-nvrdvr-recorders)
4. [Live View og Viewport Overlays](#4-live-view-and-viewport-overlays)
5. [Skjermoppsett, forhåndsinnstillinger og verktøylinje](#5-screen-layouts-presets-and-toolbar)
6. [System Statistics Panel (System Stats)](#6-system-statistics-panel-system-stats)
7. [Playback Archive Player](#7-playback-archive-player)
8. [Nedlasting av opptak (nedlaster)](#8-downloading-recordings-downloader)
9. [Avanserte innstillinger og tilpasning i Options-vinduet](#9-advanced-settings-and-customization-in-options-window)
10. [Tastatursnarveier og musekontroller](#10-keyboard-shortcuts-and-mouse-controls)
11. [Ta øyeblikksbilder og banekonfigurasjon](#11-taking-snapshots-and-path-configuration)
12. [Hodeløs CLI-fjernkontroll og versjonsinspeksjon (SSH / konsoll)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Beskrivelse av knappehandlinger

Denne delen beskriver betydningen av alle ikoner og knapper som brukes i applikasjonen.

### Øverste verktøylinje
* {ICON:quit} **Lukk vindu**: Ber om bekreftelse og avslutter programmet rent.
* {ICON:pin} **Pin Bar**: Låser topplinjen utvidet eller lar den automatisk skjules når pekeren går.
* {ICON:fullscreen} **Fullskjerm**: Bytter fullskjermmodus for det aktive vinduet.
* {ICON:minimize} **Minimer**: Minimerer vinduet til systemets oppgavelinje.
* {ICON:options} **Alternativer**: Åpner eller lukker sidepanelet med opptakere, oppsett, innstillinger og verktøy.
* {ICON:new_window} **Nytt vindu**: Åpner et uavhengig tilleggsvindu for kameravisning med flere skjermer.
* {ICON:search} **Kamerasøk (`Ctrl+F` / `Ctrl+S`)**: Åpner raskt kamerasøk etter navn eller IP på tvers av alle opptakere og oppsett.
* {ICON:nvr_status} **NVR-helsestatus**: Grønn (OK) eller pulserende rød (feil) overvåkingsindikator – klikk for å åpne `NvrStatusDialog`.
* {ICON:archive} **Arkiv**: Åpner vinduet Avspillingsarkiv.
* {ICON:instructions} **Manuell**: Åpner dette brukerhåndbokvinduet.
* {ICON:stats} **Statistikk**: Veksler på venstre systemovervåkingspanel (CPU, RAM, GPU, VRAM, Network).
* {ICON:lock} **Lås rutenett**: Forhindrer utilsiktet redigering eller endring av størrelse på kameranettet.
* {ICON:hamburger} **Flere alternativer**: Åpner avanserte layout- og rutenettverktøy (sideforhold, dekoding, asymmetrisk cellesammenslåing).

### Viewport-overlegg (kameraer)
* {ICON:snapshot} **Snapshot**: Tar opp en JPEG-ramme med full oppløsning direkte fra dekoderen.
* {ICON:play} **Kameraarkiv**: Åpner arkivavspilling for det kameraet med den konfigurerte tilbakespolingsforskyvningen.
* {ICON:quick_play} **Hurtigavspilling (minispiller)**: Spiller av de siste 30 minuttene direkte inne i kameraflisen uten å forlate Live View eller åpne hele arkivvinduet.
* {ICON:grid_1x1} **1:1-modus**: Viser videoen med sin opprinnelige pikseloppløsning uten å strekke seg.
* {ICON:zoom_in} **Zoom inn**: Aktiverer interaktiv markeringszoom. Hold `Shift` mens du drar for å låse et 16:9-forhold. Hold og dra den midterste museknappen for å panorere den zoomede visningen.
* {ICON:zoom_out} **Tilbakestill zoom**: Avslutter digital zoom og gjenoppretter hele kamerabildet.
* {ICON:ptz} **PTZ-kontroll**: Åpner 8-veis D-pad på skjermen, hastighetsvelger (`1–7`), optisk zoom (`+` / `−`), drahåndtak og lukkeknapp (`×`) for PTZ-kompatible Hikvision-kameraer.
* {ICON:speaker_unmute} **Demp lyd**: Indikerer aktiv lyd; klikk for å dempe.
* {ICON:speaker_mute} **Slå på lyd**: Indikerer dempet lyd; klikk for å slå på lyden.

### Avspillingsarkivvindu

**Toppbar:**
* {ICON:close} **Lukk**: Lukker vinduet Avspillingsarkiv.
* {ICON:pin} **Pin Bar**: Låser topplinjen utvidet eller tillater automatisk skjul.
* {ICON:fullscreen} **Fullskjerm**: Bytter fullskjermmodus.
* {ICON:sidebar} **Vis/skjul sidefelt**: Veksler mellom kamera- og opptakslistens sidefelt.
* {ICON:timeline_show} / {ICON:timeline_hide} **Vis/skjul tidslinje**: Veksler på nederste tidslinje og navigasjonskontroller.
* {ICON:video_folder} **Videomappe**: Åpner systemmappen som inneholder nedlastede MP4-klipp.
* {ICON:photo_folder} **Snapshots Folder**: Åpner systemmappen som inneholder lagrede øyeblikksbilder.
* Rutenettknapper `1x1`, `1x2`, `2x1`, `2x2`: Bytter samtidig avspilling mellom 1, 2 (horisontalt/vertikalt) eller 4 kameraer.

**Nedre linje og tidslinje:**
* {ICON:prev_day} **Forrige dag**: Hopper til forrige dags opptak.
* {ICON:calendar_select} **Datovelger (kalender)**: Åpner en interaktiv kalender for å velge en dato.
* {ICON:next_day} **Neste dag**: Hopper til neste dags opptak.
* {ICON:today} **I dag**: Hopper rett tilbake til dagens opptak.
* {ICON:refresh_recordings} **Oppdater opptak**: Tømmer hurtigbufferen og spør opptakeren på nytt etter tilgjengelige segmenter.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Tidslinjezoom**: Setter den synlige tidslinjen til 1 time, 8 timer eller 24 timer.
* {ICON:timeline_center} **Senter tidslinje**: Sentrerer tidslinjevisningen på gjeldende spillehode.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Avspillingshastighet**: Veksler mellom 1x, 2x og 4x hastighet.
* {ICON:download} **Last ned**: Åpner opptakseksportverktøyet for å lagre et klipp på disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Hopp tilbake**: Spoler tilbake med 60, 45 eller 15 sekunder.
* {ICON:play} / {ICON:pause} **Spill / Pause**: Starter eller pauser arkivavspilling.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Hopp fremover**: Hopp fremover med 15, 45 eller 60 sekunder.

**Andre diagnose- og kontrollikoner:**
* {ICON:calendar} **Kalender**: Kalenderrelaterte handlinger.
* {ICON:clock} **Tid**: Tidsnavigering og områdevalg.
* {ICON:zoom} **Skala**: Zooming av visninger og tidslinjer.
* {ICON:timeline_toggle} **Tidslinjeveksling**: Tidslinjesynlighet og oppdatering.
* {ICON:trash} **Slett**: Fjerner trygt konfigurerte opptakere eller oppsett.
* {ICON:warning} **Advarsel**: Viktige systemmeldinger og bekreftelsesdialoger.

---

## 2. Installasjon og lansering

Forhåndsbygde pakker for alle støttede plattformer publiseres på [GitHub-utgivelser](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installasjonsprogram:** Last ned og kjør `KVision-windows-x64-setup.exe`.
* **Bærbar:** Pakk ut `KVision-windows-x64.zip` til en hvilken som helst mappe og kjør `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Slik installerer du fra den forhåndsbygde pakken:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Dette installerer applikasjonen, `.desktop`-starteren og Hikvision SDK-bibliotekene under `/usr/lib/kvision`.

### Debian / Ubuntu (forhåndsbygd `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Gjør kjørbar og kjør (deltaoppdateringer støttes via den medfølgende `.zsync`-filen):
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

### Bygging fra kilde (Linux)
Hvis du foretrekker å bygge manuelt:

1. Installer bygge- og kjøretidsavhengigheter. På Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurer med CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Kompiler:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installer:
   ```bash
   sudo cmake --install build
   ```

### Bygger på Ubuntu / Debian (og derivater)

#### Alternativ A: Hurtiginstalleringsskript (anbefalt)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Alternativ B: Manuell konstruksjon trinn-for-trinn
1. Aktiver `universe`-depotet (påkrevd på Ubuntu 22.04 / 24.04 for Qt5 multimediepakker) og installer avhengigheter:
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
2. Konfigurer og bygg:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installer:
   ```bash
   sudo cmake --install build
   ```

### Lansering og nyttige CLI-flagg
Start KVision fra applikasjonsmenyen eller ved å kjøre:
```bash
kvision
```

Vanlige oppstartsflagg:
* `--full-screen` — start umiddelbart i fullskjermmodus (brukes også ved autostart pålogging).
* `-c, --config <path>` — bruk en tilpasset `KVision.conf` / `KVision.ini` konfigurasjonsfil.
* `--verbose` — skriv ut detaljerte diagnoselogger til konsollen (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — start isolert demomodus med virtuelle kameraer og PTZ-simulering (rører ikke din virkelige konfigurasjon).
* `--auxiliary` — internt flagg som brukes når det gyter ekstra flerskjermsvinduer.

Headless CLI-kommandoer (`kvision version`, `kvision status`, `kvision remote ...`) som kjører uten en skjermserver er dokumentert i [Seksjon 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Feilsøking: Live View og videostrømmer (Ubuntu / Debian)

#### Kameraer oppdages, men fliser viser en svart skjerm eller utropstegn
1. **Mangler QtMultimedia-plugins på Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Uten `libqt5multimedia5-plugins`, kan ikke Qt Quick `VideoOutput` gjengi dekodede rammer.

2. **RTSP-transportprotokoll (UDP blokkert):**
   De fleste rutere (spesielt med NAT/portviderekobling) og mange Hikvision-opptakere blokkerer UDP-pakker. Åpne **Opptakere**, rediger opptakeren og bytt **RTSP Transport** fra `Auto` eller `UDP` til **`TCP`**.

3. **Full installasjon kreves (`sudo cmake --install build`):**
   Ikke kjør KVision rett fra `build/` uten å installere. `sudo cmake --install build` kopierer Hikvision SDK-bibliotekene til `/usr/lib/x86_64-linux-gnu/kvision`, som kreves for arkivavspilling.

4. **Test RTSP-strømmen utenfor KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Hvis `ffplay` spiller riktig med `-rtsp_transport tcp` mens KVision viser en svart skjerm, installer `libqt5multimedia5-plugins`.

5. **Test lokalt med den innebygde NVR-simulatoren:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Legg til en opptaker i KVision med IP `127.0.0.1`, HTTP-port `17080`, RTSP-port `17554`, bruker `admin`, passord `12345`, og transporter `TCP`, og klikk deretter på **Oppdag kameraer** og lagre. Hvis testkart med levende klokker vises, fungerer KVision riktig, og problemet ligger i nettverket eller fysiske NVR-innstillinger.

### Skjermskaleringsfeilsøking (KDE Plasma)

Siden v2.4.4 oppdager og bruker KVision automatisk brøkskalering på skrivebordet (125 %, 145 %, 150 %) konfigurert i KDE Plasma.

#### Native Wayland Support
For optimal skalering og ytelse under Wayland, installer `qt5-wayland` (Arch / Manjaro / CachyOS) eller `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuell skaleringsoverstyring
For å tvinge frem en bestemt skaleringsfaktor (f.eks. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Administrere NVR/DVR-opptakere

Slik konfigurerer du en Hikvision-opptaker:
1. Åpne sidealternativpanelet og velg fanen **Opptakere** (serverikon).
2. Angi enhetstilkoblingsinnstillingene:
   * **IP-adresse**: Nettverksadresse for opptaker.
   * **SDK-port**: Hikvision SDK-port (standard `8000`).
   * **HTTP/ISAPI-port**: HTTP/ISAPI-port for kameraoppdagelse og PTZ-funksjonskontroller (standard `80`).
   * **RTSP-port**: RTSP-videostrømmingsport (standard `554`).
   * **RTSP-transport**: `TCP`, `UDP`, eller `Auto` (`TCP` anbefales).
   * **Brukernavn**: Opptakerens brukernavn (f.eks. `admin`).
   * **Passord**: Opptakspassord.
   * **Stream Key (BETA, valgfritt)**: For opptakere med Hikvision *Stream Encryption* aktivert, skriv inn den store og små bokstavsensitive bekreftelseskoden (inkluderer en vis/skjul-veksling). Aktiverer AES-128-dekryptering for live view (via SDK), arkivavspilling, miniatyrbilder og dekrypterte MP4-nedlastinger. Fordi kryptert video er dekodet på CPU i stedet for GPU, la dette feltet stå tomt for ukrypterte opptakere.
   * **Deaktiver PTZ-veksling**: Skjuler PTZ-kontroller for alle kanaler på denne opptakeren (nyttig for analoge DVR-er med faste kameraer).
3. Klikk på **Koble til** (eller **Lagre**).
4. KVision oppdager automatisk aktive kameraer (kanaler) og legger dem til opptakerlisten.
5. **Fargekodede handlinger og gjenopprett NVR-layout**: Opptakskortets handlingsknapper er fargekodet for rask skanning. Hvis en opptakers forhåndsinnstilte rutenettoppsett ble slettet, klikker du på **Gjenopprett NVR-oppsett** for å gjenskape det (automatisk deaktivert når et oppsett allerede eksisterer, inkludert skjulte).
6. **Kameralistevindu (`NvrCamerasWindow`)**: Klikk på skjermikonet på et opptakerkort for å åpne den flislagte kameralisten. Herfra kan du:
   * **Generer miniatyrbilder**: Henter bakgrunnsbilder fra understrømmer slik at du raskt kan gjenkjenne kameraer.
   * **Deaktiver inaktive NVR/DVR-kanaler**: Bruk per-kanal- eller massevekslere (*Velg/fravelg alle*, *Vis deaktiverte kanaler*). Deaktiverte kanaler utelates fra Arkiv-sidepanelet (hopper over unødvendige oppbevarings- og bevegelsesforespørsler), kamerasøk, generering av batch-miniatyrbilder, *Legg til alle kanaler* og forhåndsinnstilt rutenettstørrelse for NVR, samtidig som egendefinerte navn bevares på tvers av gjenoppdagelse.
   * **Deaktiver PTZ per kamera**: Rask veksling for å skjule PTZ-kontroller for en individuell kanal.
   * **Videotilpasning per kamera (`Fill` / `Fit` / `Stretch`)**: Vekslingsikon på én flis og bulkhandling for utvalgte kameraer.
   * **Tildel kameraer (Drag og slipp eller Klikk og tildel)**: Dra en hvilken som helst kameraflis rett inn på en visningsport, eller velg en visningsport og klikk på den grønne **+**-knappen.
   * **Gi nytt navn til kameraer lokalt**: Klikk på blyantikonet for å tilordne et lokalt alias uten å endre selve NVR (klikk på **Tilbakestill** for å gjenopprette standardnavnet).
7. **SDK-påloggingsstatuspunkt**:
   * **Grønn (LOGG PÅ)**: Aktiv Hikvision SDK-økt (nødvendig for PTZ, arkivavspilling og nedlastinger).
   * **Rød (IKKE PÅLOGGGET)**: Ingen aktiv SDK-økt. Ukrypterte RTSP-livestrømmer fungerer fortsatt uavhengig (krypterte `streamKey`-kanaler krever SDK).
8. **NVR-helsestatusovervåking (`NvrStatusDialog`)**: KVision måler opptakere i bakgrunnen for offline-/påloggingsfeil, CPU-overbelastning (>85 %), maskinvarefeil, HDD/S.M.A.R.T. feil, uformaterte stasjoner og fulle stasjoner uten loop-overskriving. Status er tilgjengelig fra topplinjen og WebUI, med demping av varsel per opptaker og manuell **Sjekk nå**.
9. **Fjerne en opptaker**: Klikk på det røde søppelikonet og fullfør totrinnsbekreftelsen (*Bekreft NVR-sletting* -> *Advarsel!*). KVision logger av, fjerner opptakeren fra konfigurasjonen og rydder opp i de automatisk genererte forhåndsinnstilte rutenettene.

---

## 4. Live View og Viewport Overlays

Hovedvinduet gjengir live videostrømmer:
* **Camera Grid**: Viser RTSP-strømmer eller direkte Hikvision SDK-strømmer samtidig.
* **Stream Quality Selection**: Høyreklikk på en flis for å velge **Main Stream** (høyeste kvalitet) eller **Sub Stream** (lavere båndbredde og belastning). Du kan også bytte alle *Auto*-kameraer globalt i *Innstillinger → Dekoding og kvalitet*.
* **Videotilpasning og bildeforhold (`Stretch` / `Fit` / `Fill`)**: Kontroller hvordan kamerafeeder fyller flisene deres på tre nivåer:
  * **Globalt** i *Innstillinger → Brukergrensesnitt* og *Layout & Grid Tools*.
  * **Per kamera** i *opptakerkameraer*.
  * **Per viewport** via høyreklikk **Aspect Ratio**-undermenyen, *Viewport Settings*, eller *Layout & Grid Tools* (med en **Reset viewports**-knapp for å fjerne manuelle viewportoverstyringer uten å påvirke kamerainnstillingene på opptakernivå).
* **Kamerasøk (`Ctrl+F` / `Ctrl+S`)**: Søk på tvers av alle opptakere og oppsett etter navn eller IP. Ved å klikke på et resultat hopper du til visningen og fremhever flisen; du kan også dra et resultat direkte til en hvilken som helst visningsport.
* **Rask veksling av fullskjerm (dobbeltklikk)**: Dobbeltklikk på en kameraflis for å maksimere den til fullskjerm; dobbeltklikk igjen for å gjenopprette rutenettet.
* **Toppfelt automatisk skjul**: Fest eller skjul den øverste linjen automatisk (konfigurerbar utløserhøyde i px, skjul forsinkelse i ms og bakgrunnsgjennomsiktighet i *Innstillinger → Brukergrensesnitt*).
* **Multi-Monitor & Auxiliary Windows**: Åpne uavhengige hjelpevinduer via `Ctrl+N` eller **New Window** (grense `0–3`). KVision husker hvert vindus målmonitor (samsvart av serienummer, utdatanavn, modell eller indeks – inkludert Linux Wayland / KDE KWin / GNOME), normale dimensjoner, posisjon, tilstand (`windowed`/`maximized`/`fullscreen`), liste over åpne hjelpevinduer, og hvert tilleggsvindus oppsett på tvers av siste omstarter. Ved å klikke på **Tilbakestill vinduets posisjoner til standard** flyttes hovedvinduet og alle åpne tilleggsvinduer tilbake til hovedskjermen samtidig uten å avbryte direktesendinger.

### Viewport Control Overlays
Nederst til høyre på hver kameraflis (alltid synlig eller ved å holde musepekeren, avhengig av UI-innstillinger) sitter en **unikt segmentert handlingslinje** (med justerbar bakgrunnsgjennomsiktighet) som inneholder opptil seks kontroller. Det øverste venstre hjørnet kan også vise tilkoblingsstatus og et **GPU/CPU-dekodingsmerke** (med valgfri driver og estimerte VRAM-detaljer).

1. **Kameraikon (øyeblikksbilde)**: Tar opp en JPEG-ramme med naturlig oppløsning (kvalitet 98) rett fra dekoderen og blinker oransje (`#ff7a00`) i 1 sekund.
2. **Avspillingsikon (arkiv)**: Åpner `PlaybackWindow` for det kameraet som starter ved den konfigurerte tilbakespolingsforskyvningen (*Innstillinger → Avspilling*).
3. **Krumt pilikon (hurtigavspilling / minispiller)**: Spiller av de siste 30 minuttene direkte inne i kameraflisen uten å forlate Live View.
   * **Kontroller**: Spill av/pause, tidsstempel og relativ offset (f.eks. `-12:34`), interaktiv tidslinjeglidebryter med blågrønne opptakssegmenter, hastighetsveksling (`1x`, `2x`, `4x`) og lukkeknapp (`✕`).
   * **Zoom og panorering**: Full interaktiv marquee-zoom og panorering med midt-klikk fungerer inne i minispilleren.
4. **1:1-ikon (Native Scale)**: Viser video piksel-for-piksel med sin opprinnelige oppløsning uten å strekke seg (uthevet i lys blågrønn når den er aktiv).
5. **Forstørrelsesikon (interaktiv zoom)**: Dra et rektangel for å zoome digitalt inn i et område:
   * **Proportional zoom**: Hold inne **Shift** mens du drar for å låse et sideforhold på 16:9.
   * **Pan zoom**: Hold nede **midtmuseknappen** og dra for å panorere rundt det zoomede bildet (Live, Arkiv og Minispiller).
   * **Tilbakestill**: Klikk på minusforstørrelsen med rød kant for å gå tilbake til hele bildet.
6. **Fire-pil-ikon (PTZ-kontroll)**: Vises bare på PTZ-kompatible kanaler (auto-undersøkt via ISAPI `PTZCtrlProxy` / `PTZCtrl`; forblir synlig hvis evner ikke kan bestemmes). Kan deaktiveres per opptaker eller per kamera. Klikk for å veksle mellom PTZ-puten på skjermen:
   * **8-veis D-pad**: Trykk og hold for å panorere/vippe/flytte diagonalt; slipp for å stoppe.
   * **Hastighetsvelger (senter)**: `1–7` (standard `4`). Venstreklikk raskere, høyreklikk saktere.
   * **+ / −**: Optisk zoom inn/ut mens den holdes.
   * **Dra håndtak og lukkeknapp**: Dra i hjørnehåndtaket for å flytte puten (dobbeltklikk for å tilbakestille). Klikk på den sirkulære lukkeknappen (`×`) øverst til høyre for å stoppe bevegelsen, skjule puten og returnere tastaturfokus til visningsporten.
   * **Tastatur**: Piltastene panorerer/vipper mens de holdes i fullskjerm, 1x1-oppsett, eller når PTZ-feltet er åpent (`Esc` lukker feltet i rutenettvisning). Bevegelsen stopper automatisk ved tap av fokus, kildebytte eller avslutter fullskjerm.

---

## 5. Skjermoppsett, forhåndsinnstillinger og verktøylinje

Administrer lagrede oppsett i fanen **Forhåndsinnstillinger** (stjerneikon):
* **Opprett nye forhåndsinnstillinger**: Legg til egendefinerte oppsett med hvilken som helst kolonne-/radantall (f.eks. 2x2, 3x3, 4x4).
* **Egendefinert merkefarge og dekodingsmodus**: Tilordne en egendefinert merkefarge og overstyr **Videodekoding (`Default` / `GPU` / `CPU`)** per layout.
* **Tildel og bytt kameraer**: Dra kameraer fra *opptakerkameraer* eller *kamerasøk* til en hvilken som helst visningsport (eller velg en flis og klikk **+**). Dra en visningsport til en annen for å bytte dem, eller bruk høyreklikk på **Swap viewports**.

### Øverste verktøylinjekontroller
1. **Lukk vindu (rødt ✕)**: Ber om utgangsbekreftelse.
2. **Pin Bar**: Låser den øverste linjen synlig eller aktiverer automatisk skjul.
3. **Fullskjerm**: Bytter fullskjermmodus.
4. **Minimer**: Minimerer vinduet og gjenoppretter dets forrige tilstand.
5. **ALTERNATIVER**: Åpner venstre sidepanel (opptakere, oppsett, grupper, innstillinger, import/eksport, endringslogg, om).
6. **NYTT VINDU**: Åpner et ekstra flerskjermsvindu.
7. **SØK**: Åpner kamerasøk (`Ctrl+F` / `Ctrl+S`).
8. **NVR STATUS**: Grønn eller pulserende rød helseindikator som åpner `NvrStatusDialog`.
9. **ARKIV**: Åpner vinduet Avspillingsarkiv.
10. **MANUELL**: Åpner dette dokumentasjonsvinduet.
11. **STATS**: Veksler på venstre systemstatistikkpanel.
12. **Låsegitter (hengelås)**: Låser rutenettdimensjoner mot utilsiktede endringer.
13. **Grid Size-knapper (1x1 til 9x9)**: Bytter mellom 1 og 81 samtidige fliser.
14. **Flere alternativer (Hamburgermeny)**: Åpner `Layout & Grid Tools`.
15. **Forhåndsinnstilte/Vis og gruppeknapper**: Dynamisk gjengitt layout og gruppeknapper.

### Layout- og rutenettverktøy (`ToolsWindow`)
Den oppdaterte `ToolsWindow` viser den aktive visningsoverskriften, støtter fullskjerm for tilleggsvinduer, og lukkes med `Esc`:
1. **Lås opp verktøyrute**: Sikkerhetsbryter som forhindrer utilsiktede redigeringer.
2. **Custom Grid Division (`F2` / Hold)**: Trykk og hold en rutenettstørrelsesknapp eller velg den og trykk **`F2`** for å omprogrammere den med en egendefinert asymmetrisk splitt (f.eks. `2x3`, `1x4`).
3. **Geometriforhold**: Kraft **16:9** eller **4:3** rutenettgeometri.
4. **Video Fit & Reset viewports**: Integrert `Stretch` / `Fit` / `Fill`-velger og **Reset viewports**-knapp.
5. **Per-layout-dekodingsmodus**: Bytt det aktive oppsettet mellom *Standard*, *GPU* og *CPU*.
6. **Grid lås og celleoperasjoner**: Synkronisert rutenettlås-veksling, **Slå sammen uthevede celler** og **Del valgt celle**.

### Layoutgrupper, sammenleggbare dockbokser og dra-og-slipp-bestilling
Den redesignede **Layout Groups**-editoren har en to-kolonne layout med en **live-forhåndsvisning i topplinjen**, dra-og-slipp-bestilling, skilletegn og klare **Skjult / Bare gruppe / På-linje** veksler.

#### Opprette, gi nytt navn og slette grupper
1. Åpne Alternativer (**{ICON:options}**) og velg **Layout-grupper** (under **Forhåndsinnstillinger**).
2. Skriv inn et navn i **Nytt gruppenavn...** og klikk på **Opprett gruppe** (eller trykk på **Enter**).
3. Klikk på gruppenavnfeltet for å gi det nytt navn og bekreft med **Enter**.
4. Papirkurvikonet sletter bare gruppen (oppsettene forblir intakte). **Oppløs gruppe** fjerner alle grupper samtidig.

#### Tilordne layouter og "Vis også som ugruppert"
* Enhver layout (**Egendefinert**, **NVR View** eller **NVR Grid**) kan tilhøre én eller flere grupper.
* Aktivering av **Vis også som ugruppert** beholder en uavhengig knapp for det oppsettet på topplinjen i tillegg til gruppemedlemskapet.

#### Skjult knapp vs. utvidet boks
* **Skjulet**: Tilsvarer høyden på en standardvisningsknapp, og viser gruppenavnet med store bokstaver (pluss navnet på den aktive visningen under når en medlemsvisning er aktiv).
* **Utvidet**: Animerer jevnt til en beholder med kanter med et nålikon, komprimeringspil (`▾`) og knapper for alle tilordnede visninger.

#### Festing og «skjult som standard» ({ICON:pin})
* **Fastet vertikalt (av)**: Forblir utvidet til det skjules manuelt.
* **Skjulet som standard (på)**: Skjuler automatisk når du klikker utenfor, flytter fra topplinjen, skjuler topplinjen eller utvider en annen automatisk sammenslående gruppe.

#### Dra-og-slipp-bestilling og linjeskift-separatorer (`↵`)
* Dra fliser horisontalt i **Topplinjerekkefølge** for å ordne ugrupperte visninger, grupper og skilletegn.
* Klikk på **Legg til skilletegn** for å sette inn en `↵ New line`-markør (deler rader når tilstøtende grupper utvides).
* Alle endringer synkroniseres direkte mellom hoved- og tilleggsvinduer uten å avbryte videostrømmen.

---

## 6. Systemstatistikkpanel (systemstatistikk)

Skyves ut fra venstre kant av Live View for å overvåke datamaskinens helse og programbelastning:
* **Dual-line diagrammer (totalt system vs. KVision)**:
  * **CPU**: Generell system-CPU-bruk sammen med KVisions egen prosess-CPU-bruk.
  * **GPU / VRAM**: Kjernebelastning for grafikkort og VRAM-bruk (totalt system vs. KVision), pluss aktive GPU-spor. Støtter dedikerte GPUer (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) og **integrerte GPUer** (Intel `i915`/`xe`, AMD APU, Windows delt GPU-minne).
  * **RAM**: Minnebruk av `kvision` og underordnede prosesser.
  * **Nettverk**: Faktisk inngående bitrate på tvers av alle aktive live-, arkiv- og nedlastingsøkter.
* **Multithreaded (`StatsWorker`)**: Datainnsamling kjøres på en dedikert tråd for å unngå at videoramme faller.
* **Pin veksle**: Klikk på **Hold åpen** (nålikon) for å låse panelet utvidet.

---

## 7. Avspillingsarkivspiller

Åpne via spill/arkiv-ikonet på et hvilket som helst kamera eller opptaker for å se synkroniserte Hikvision-opptak på tvers av flere kanaler.

### Tidslinje og kontroller:
* **Konfigurerbar tilbakespolingsforskyvning**: Åpning av arkivavspilling fra Live View hopper tilbake med forskyvningen som er konfigurert i *Innstillinger → Avspilling* (`playbackOffsetSeconds`).
* **Konfigurerbart standard tidslinjespenn**: Angi standard synlig tidslinjevarighet (`playbackTimelineHours`) i *Innstillinger → Avspilling*.
* **Sett store tavler på pause på arkiv**: Aktiver `pauseLargeGridsOnArchive` (med en kameraterskel) for å sette tunge live-nett på pause mens du gjennomgår arkivopptak.
* **Navigasjon og zoom**: Dra tidslinjen til venstre/høyre med musen og zoom jevnt med rullehjulet.
* **Hurtigzoomsnarveier**: Runde **1t**, **8t** og **24t**-knapper pluss **Center (trådkors)**-ikonet.
* **Datonavigering**: **<** (previous day), **>** (neste dag), **Kalender**, **Oppdater** (tømmer buffer og spør på nytt), og **I dag**.
* **Hastighet og VCR-hopp**: **1x**, **2x**, **4x** avspillingshastigheter og **15**, **45**, **60** sekundhoppknapper.
* **Tilgjengelighetslinjer og automatisk følg**: Fargede søyler viser innspilte segmenter på disken. Det røde spillehodet spores kontinuerlig og sentreres automatisk når du går ut av visningen (pause mens du drar manuelt).

### Arkiv kamera sidefelt
Viser alle aktive (ikke-deaktiverte) kanaler på tvers av konfigurerte opptakere:
* **Legg til og bytt (dra og slipp eller klikk)**: Klikk på en kanal (eller dens **+**-knapp) eller dra den til en hvilken som helst spillerspor uten å forstyrre løpende spillere. Dra spillere mellom spilleautomater for å bytte dem.
* **Kontekstmeny**: Høyreklikk på et spor for å bytte hoved-/understrøm eller lukke spilleren.

---

## 8. Laste ned opptak (nedlaster)

Eksporter valgte opptaksområder direkte til MP4 fra Playback Archive-vinduet:
1. Klikk på nedlastingsikonet (pil ned) for kameraet.
2. Velg start- og slutttidsintervall.
3. Velg destinasjonsbanen.
4. Klikk på **Last ned**.

### Avanserte nedlastingsfunksjoner:
* **Sekventiell segmentnedlasting (1 GB-deler)**: Deler automatisk lange områder i ~1 GB-segmenter og laster ned/reukserer dem sekvensielt via midlertidige `.pspart`-filer til `.mp4`.
* **On-the-fly dekryptering (Stream Encryption BETA)**: Opptakere med en konfigurert `streamKey` dekrypterer automatisk og sender ut spillbare `.mp4` filer.
* **Egendefinert midlertidig nedlastingsmappe (`Default` / `Custom`)**: Velg en dedikert katalog for midlertidige `.pspart`-filer i *Innstillinger → Lagring* — ideell for USB-stasjoner, NAS-aksjer eller skysynkroniserte mapper.
* **Visualisering av total fremdrift**: Viser både gjeldende delfremdrift og total prosentandel på tvers av alle segmenter.
* **Filnavn-IP-rensing**: Fjerner automatisk opptakerens IP-adresser fra video- og stillbildefilnavn (f.eks. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Avanserte innstillinger og tilpasning i Options-vinduet

Alternativer-sidefeltet er organisert i klare hovedfaner og underfaner (*Viewport-detaljer* og *Layout & Grid Tools* åpnes kontekstuelt via høyreklikk eller hamburgermenyen):

### 1. Opptakere (serverikon)
Full Hikvision NVR/DVR-tilkoblingsbehandling inkludert SDK/HTTP/RTSP-porter, strømnøkkel, PTZ-veksling, layoutgjenoppretting og kameraadministrasjon med inaktiv kanalveksling (se avsnitt 3).

### 2. Forhåndsinnstillinger / visninger (stjerneikon)
Lag lagrede rutenettoppsett, omorganiser via **dra-og-slipp**, bytt topplinjesynlighet, velg en **merkefarge** og overstyr **Videodekoding (`Default` / `GPU` / `CPU`)** per layout.

#### 2a. Layoutgrupper (under forhåndsinnstillinger)
To-kolonne editor med direkte forhåndsvisning på topplinjen: sammenleggbare innrammede grupper, **Skjulet som standard** / pin-standarder, **Linjeskift** (`↵`) skilletegn, *Skjult / Bare gruppe / På linje* veksler og dra-og-slipp-bestilling (se del 5).

### 3. Innstillinger (tannhjulikon)
* **Generelt**:
  * **Tillat å kjøre flere applikasjonsforekomster** (enkeltforekomstmodus som standard).
  * **Grense for ekstra vindu** (`0–3`).
  * **Husk vindusposisjoner, monitorer og åpne vinduer etter omstart** (`rememberWindowPlacement`).
  * **Husk lastet visning i tilleggsvinduer etter omstart** (`rememberAuxiliaryLayouts`).
  * **Tilbakestill vinduets posisjoner til standard** — flytter hovedvinduet og alle åpne tilleggsvinduer tilbake til hovedskjermen uten å avbryte direktesendinger.
  * **Generer fullstendige diagnoselogger** (`kvision_diagnostic.log`) – kan også byttes direkte uten omstart fra WebUI.
  * **Se etter oppdateringer** automatisk (hver 12. time), **Demp pulserende oppdateringsglød** og **Egendefinert oppdateringskanal** (`updateChannel`).
* **Kamerastasjon**:
  * **Forhindre datamaskinens hvilemodus mens KVision er åpen** (aktivert som standard).
  * **Forhindre skjermblanking og skjermsparer mens KVision er åpen** (aktivert som standard; på Linux, henter automatisk D-Bus-hemmere på nytt hvis skrivebordstjenester starter sent eller starter på nytt).
  * **Start KVision fullskjerm når jeg logger på** (Linux XDG autostart utenfor Flatpak; Windows `HKCU\...\Run` registernøkkel; deaktivert som standard).
* **Lyd**:
  * **Deaktiver lyd helt**.
  * **Maksimering av kameraet til fullskjerm slår ikke på lyden**.
* **NVR-statusovervåking (`NvrMonitoring`)**:
  * Individuelle veksler for offline-/påloggingsfeil, CPU-overbelastning (>85 %), maskinvarefeil på opptaker, HDD-feil, uformaterte stasjoner og fulle stasjoner uten sløyfeoverskriving.
* **Avspilling**:
  * Standard tilbakespolingsforskyvning (`playbackOffsetSeconds`), standard tidslinjespenn (`playbackTimelineHours`) og **Sett livevisning på pause på store rutenett når arkivet er åpent** (`pauseLargeGridsOnArchive` + terskel).
* **Lagre**:
  * Standard bane for øyeblikksbilder, standard opptaksbane og **Midlertidig nedlastingsmappe (`Default` / `Custom`)** for `.pspart`-filer.
* **System Media Configuration (FFmpeg)**:
  * Globale standard FFmpeg-alternativer for nye kameraer (anbefalt: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) og knappen **Oppdater alle kameraer**.
  * > [!TIPS]
  * > På eldre konfigurasjoner, endre `-analyzeduration 0` til `-analyzeduration 100000` (0.1s) slik at kameraer uten lydspor ikke stopper for FFmpegs 5-sekunders tidsavbrudd.
  * `-fflags nobuffer` senker ventetiden, men kan stamme på ustabile lenker; `-flags low_delay` øker gjengivelsen, men kan smøre B-frame-strømmer under rask bevegelse.
  * Merk av for **"Ignorer globale FFmpeg-innstillinger"** i en individuell dialogboks for visningsportinnstillinger for å ekskludere den flisen fra masseoppdateringer.
* **Språk**: Systemstandard pluss **22 tilleggsspråk** (totalt 23 språk).

#### 3a. Brukergrensesnitt (under Innstillinger)
* **Innstillinger for kontekstmeny (9 veksler)**: Aktiver høyreklikkmeny, Tillat bytte av visningsporter, Aktiver *Fjern kamera*, Aktiver *Gi nytt navn*, Tillat endring av visningsportinnstillinger, Aktiver *Strømvalg*, Tillat endring av visningsportsideforhold (*Videotilpasning*), Aktiver sammenslåing og deling av visningsporter*, og Aktiver *Legg til kamera*.
* **Video Fit**: Global `Stretch` / `Fit` / `Fill`-modus og **Reset viewports**-knapp.
* **Viewport Overlays**: Kanalstatus (øverst til venstre), kamerainformasjon (nederst til venstre), **dekodingsdetaljer i merket**, kontrollikoner kun ved sveving, infofelt kun ved hover, **Viewport-merkets skriftstørrelse (`viewportBadgeFontSize`)**, og **handlings- og volumlinjens bakgrunnsgjennomsiktighet (`0%–100%`)**.
* **Topplinje og vindusatferd**: Vis topplinje som standard, **sveveutløserhøyde (px)**, **skjul forsinkelse (ms)**, **gjennomsiktighet i bakgrunnen på topplinjen (`0%–100%`)**, skjul musepekeren i fullskjerm og **deaktiver viewport-zoomanimasjon**.

#### 3b. Dekoding og kvalitet (under Innstillinger)
Maskinvareakselerasjon er **strengt opt-in** — KVision har som standard CPU-dekoding:
* **Videodekoding (GPU / CPU)**:
  * Global modus: `CPU` (standard) eller `Auto (GPU)`.
  * Kameraterskel for automatisk layout (`maxGpuStreams`) og delt samtidig **GPU-sporgrense (`1–64`, `maxGpuSlots`)** på tvers av alle vinduer (liveendringer balanserer jevnt etter 300 ms).
  * **Fullskjermprioritet** og automatisk **VRAM / RAM-sikkerhetsvakt** (NVML, Linux DRM sysfs, Windows DXGI) med en 30-sekunders driverkretsbryter og `VRAM limit` statusindikator.
  * **Tillat GPU-dekoding i tilleggsvinduer** og **Vis dekodingsdetaljer i viewport-merket**.
  * Per-layout-overstyringer (*Standard / GPU / CPU*).
* **Ytelsesprofil (svak maskinvare)** (uavhengig av CPU/GPU-dekoding):
  * **Normal (Full)**: Innebygd oppløsning, jevn skalering, uavkortet FPS (standard).
  * **Øko (Smooth)**: Konfigurerbar FPS-kappe (`5 / 8 / 10 / 12 / 15`), B-frame-hopping, smart nedskalering av strømmer bredere enn `960 px` til `640 px` (later vanlige understrømmer urørt), og deaktivert rutenettutjevning.
  * **Ultra-øko (nøkkelrammer)**: Nøkkelbilder kun på rutenett med mer enn 4 kameraer.
  * Full naturlig kvalitet og FPS gjenopprettes automatisk i fullskjerm, 1:1-modus og rask avspilling.
* **Sett videodekoding og gjengivelse på pause når vinduet er minimert**: Pause per vindu på tvers av Windows, X11 og Wayland/KWin mens du holder RTSP-tilkoblinger i live.
* **Global Camera Stream**: Bytt alle *Auto*-kameraer globalt mellom `Auto`, `Main stream` og `Sub-stream` (manuelt festede kameraer beholder valget).

#### 3c. Fjernkontroll — LAN WebUI (under Innstillinger)
Innebygd webkontrollpanel for lokalt nettverk (**deaktivert som standard**):
* **Protokoll og sikkerhet**: Standard er **HTTPS (TLS 1.2+)** med et automatisk generert selvsignert sertifikat (eller tilpasset `.crt`/`.key`), HTTP Digest-autentisering, konfigurerbart arbeidsstasjonsnavn og port (standard `8787`).
* **WebUI-funksjoner**:
  * Per-vindu-kontroller for hoved- og hvert hjelpevindu (layout-bryter, fullskjerm, åpne/lukke tilleggsvinduer, 3-sekunders **Identifiser skjermer**-overlegg, veksler for plassering/visning, tilbakestill vindusposisjoner).
  * **Live Grid Preview**: Støtter opptil `9×9` (81 kameraer), øyeblikksbilder på forespørsel som bevarer sideforhold og `Video fit`, og en **Skjul merker**-bryter.
  * Ekstern GPU/CPU, sporgrenser, ytelsesprofil, merkeskriftstørrelse, overlegg og kontekstmenykontroller.
  * Dual-line statistikkdiagrammer i sanntid (CPU/GPU/VRAM/RAM/nettverk).
  * **NVR Status modal** (feildetaljer, demping per opptaker, *Sjekk nå*).
  * **Backup Manager (`ConfigBackup`) og eksport/import**: Oppdager `backups/` og `KVision.conf.bak`, lager nye sikkerhetskopier (`0600`), støtter lokal gjenoppretting og import på vertssiden med en **obligatorisk sikkerhetskopiering** og **dobbel bekreftelse**. Nedlastinger krever **HTTPS** og tilbyr **ingen passord** (redigering av WebUI-passord/hasher, NVR-passord, `streamKey`, og RTSP URL-legitimasjon) eller **full** (etter en sikkerhetsadvarsel).
  * Live **Diagnostisk logging-veksling** og loggnedlasting, skrivebeskyttet **Revisjonsloggvisning**, oppdateringssjekk og ekstern omstart.
* **IP-tilgangskontroll (bare skrivebord/CLI, Standard-Nekting)**: Tillater private LAN-nettverk (RFC 1918) og lokal vert som standard. Støtter individuelle IP-er, CIDR-undernett og IPv4-områder (blokkeringsliste overstyrer alltid godkjenningslisten), en live IP-tester, offentlige advarsler/jokertegn og nylig blokkerte IP-er med ett klikk *+ Tillat*.
* **30-dagers revisjonslogg (`remote_audit.jsonl`)**: Vedvarende logg for kun eiere over pålogginger, lockouter, blokkerte IP-er, serverhendelser og WebUI-handlinger med kategorifiltrering (*Alle / Pålogginger / Handlinger / Blokkert*) og søk. Oppbevaring (standard `30` dager, område `1–3650`) kan kun redigeres med vilje via `KVision.conf` eller CLI.

### 4. Importer / Eksporter (Sikkerhetskopieringsikon)
Overfør komplette konfigurasjoner (`KVision.conf` / `KVision.ini`) mellom Linux og Windows med automatisk banesanering, opprydding av inkompatibel mappe/TLS-sertbane, sikkerhetskopiering før import og aktiv konfigurasjonsfilbaneinformasjon.

### 5. Endringslogg (dokument/klokkeikon)
Interaktiv utgivelseshistorikk for KVision-versjoner, nye funksjoner og feilrettinger.

### 6. Om (infoikon)
Versjonsinformasjon, forfatterkreditt, original `cctv-viewer`-kreditt, GitHub/støttelenker og lenker til nyttige arkivskript under `tools/`.

---

## 10. Tastatursnarveier og musekontroller

### Tastatursnarveier:
| Tast / snarvei | Handling |
|---|---|
| **F** / **F11** | Slå av fullskjermmodus. |
| **M** | Demp / slå på lyd (aktivt kamera med lyd). |
| **Rom** | Spill av / Pause i vinduet Avspillingsarkiv. |
| **Alt + 1** til **Alt + 9** | Bytt til forhåndsinnstilling/layoutindeks 1 til 9. |
| **Alt + venstrepil** | Bytt til forrige forhåndsinnstilling/layout. |
| **Alt + høyrepil** | Bytt til neste forhåndsinnstilling/oppsett. |
| **Piltaster (opp/ned/venstre/høyre)** | Naviger aktivt valg mellom kameravisningsporter. |
| **Shift + piltastene** | Velg flere tilstøtende visningsporter (f.eks. for cellesammenslåing). |
| **Ctrl + F** / **Ctrl + S** | Åpne / veksle mellom kamerasøk. |
| **Ctrl + N** | Åpne et nytt tilleggsvindu. |
| **Ctrl + Q** | Avslutt KVision (med bekreftelsesmelding). |
| **F2** | Rediger tilpasset rutenettinndeling i *Layout & Grid Tools*. |
| **+** / **-** | Optisk zoom inn/ut (PTZ-kompatible Hikvision-kameraer). |
| **Piltaster** (fullskjerm / 1x1 / PTZ-felt åpen) | Pan/tilt PTZ-kompatible Hikvision-kameraer mens de holdes; slipp for å stoppe. |
| **Shift** (dra markeringsramme) | Lås 16:9 sideforhold under interaktiv zoom. |
| **Esc** | Avslutt fullskjerm / avvis aktive dialoger, lukk PTZ-feltet, *Alternativer/Innstillinger*, *Opptakerkameraer* eller *Oppsett- og rutenettverktøy*. |

### Museinteraksjon:
* **Venstre museknapp**:
  * **Dobbeltklikk** en kameraflis for å maksimere den til fullskjerm; dobbeltklikk igjen for å gjenopprette rutenettet.
  * Dra tidslinjen i Playback Archive for jevn navigering.
* **Middle museknapp (klikk og dra hjul)**:
  * Panorer digitalt zoomet video (Live, Archive og Mini-player).
* **Høyre museknapp (kontekstmeny)**:
  * Åpner raske handlinger for den klikkede flisen (fjern, gi nytt navn, legg til kamera, valg av hoved/understrøm, sideforhold, slå sammen/delt, visningsportinnstillinger).
* **Rullehjul for mus**:
  * Zoom tidslinjen i Playback Archive.

---

## 11. Ta øyeblikksbilder og banekonfigurasjon

Ta øyeblikksbilder av høy kvalitet fra en hvilken som helst visningsport i Live View eller Playback Archive.

### Ta øyeblikksbilder:
1. Klikk på kameraikonoverlegget nederst til høyre i en hvilken som helst visningsport.
2. Rammen lagres som en JPEG (kvalitet 98 — praktisk talt tapsfri).
3. Kameraikonet blinker oransje (`#ff7a00`) i 1 sekund for å bekrefte.
4. **Full oppløsning**: Arkivøyeblikksbilder blir tatt med strømmens fulle dekoderoppløsning uavhengig av flisstørrelse eller skjermskalering.

### Lagre banekonfigurasjoner:
1. Gå til **Innstillinger** (tannhjulikon).
2. Konfigurer under **Lagre**:
   * **Standard stillbilderbane**: Mappe for øyeblikksbilder (standard til OS Pictures-mappen, f.eks. `Pictures/CCTV`).
   * **Standard opptaksbane**: Mappe for nedlastede MP4-klipp (standard til OS Videos-mappen, f.eks. `Videos/CCTV`).
   * **Midlertidig nedlastingsmappe (`Default` / `Custom`)**: Mappe for midlertidige `.pspart`-filer opprettet under MP4-eksporter.
3. Ved å klikke på `...` åpnes den opprinnelige OS-mappevelgeren.
4. **Atferd for nettleserknapp**: Åpnes ved den konfigurerte banen hvis den eksisterer; ellers faller tilbake til hjemmekatalogen din.

### Innstillinger for brukergrensesnitt (UI):
1. Gå til **Innstillinger → Brukergrensesnitt**.
2. Tilpass flisoverlegg og lesbarhet:
   * **Vis kanalstatus i øverste venstre hjørne** (standard aktivert).
   * **Vis kamerainformasjon i nedre venstre hjørne** (standard aktivert).
   * **Vis dekodingsdetaljer i viewport-merket** (standard deaktivert) — viser GPU/CPU-driver og beregnet VRAM.
   * **Vis kontrollikoner kun når du holder musepekeren** (standard aktivert).
   * **Vis informasjonsfelt kun når du holder musepekeren** (standard deaktivert).
   * **Skriftstørrelsen på Viewport-merket** og **Aksjons- og volumlinjens bakgrunnsgjennomsiktighet** (`0%–100%`).

---

## 12. Hodeløs CLI-fjernkontroll og versjonsinspeksjon (SSH / konsoll)

KVision inkluderer en hodeløs konsollmodus som kjører **uten en skrivebordsskjermserver (`DISPLAY` / Wayland)**, noe som gjør den ideell for å administrere en kameraarbeidsstasjon over SSH. Den kommuniserer med den kjørende desktop-forekomsten over en brukerdefinert lokal IPC-socket (`kvision-ctl-<hash>`) – på Linux er `libPlayCtrl.so` lazy-loaded så stdout og `--json`-utgang inneholder ingen `XOpenDisplay` støy.

### Grunnleggende kommandoer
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

### Vanlige alternativer

* `-c, --config <path>` — målrett en tilpasset `KVision.conf` / `KVision.ini`-fil.
* `--demo` — målrett mot en isolert `--demo`-modusforekomst.
* `--json` — ut maskinlesbar JSON (fungerer rent med `jq`).
* `--require-running` — avslutt med en feil hvis ingen samsvarende KVision-forekomst kjører.
* `-u, --user <name>` — HTTP Digest-brukernavn.
* `--password-prompt` / `--password-stdin` — skriv inn passord trygt uten å legge det igjen i skallhistorikken eller `ps` (minst 8 tegn).
* `-p, --port <1024-65535>` — WebUI-lytteport (standard `8787`).
* `--https` / `--http` — server over TLS 1.2+ (standard) eller vanlig HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` – bruk egendefinerte PEM-sertifikater/nøkkelfiler eller regenerer det automatisk selvsignerte sertifikatet.
* `--station-name <name>` — tilpasset arbeidsstasjonsnavn vist i WebUI-overskriften.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` – veksle mellom RFC 1918 LAN og lokal vertstilgang.
* `--allow-ip <rules>` / `--block-ip <rules>` — Tillatelsesliste og blokkeringsliste for IP/CIDR/IPv4-område (blokkeringsliste overstyrer alltid godkjenningsliste).
* `--audit-retention <days>` — oppbevaringsperiode for revisjonslogg (`1–3650` dager).

### Offline reserve- og sikkerhetsmerknader

* **Når KVision ikke kjører**, validerer `kvision remote enable|config|disable` alle innganger og lagrer dem offline til `KVision.conf` (inkludert Digest `passwordHash`) slik at de brukes automatisk ved neste oppstart. Send `--require-running` i automatiseringsskript for å kreve en live-forekomst.
* **Når KVision kjører**, gjelder oppdateringer umiddelbart og synkroniseres direkte til *Innstillinger → Fjernkontroll* hvis Innstillinger-vinduet er åpent.
* **Brukereierskap**: Den lokale IPC-kontakten er begrenset til samme OS-bruker som kjører KVision på skrivebordet. Hvis du kobler til via SSH som `root`, kjør `sudo -u <desktop-user> kvision remote ...`.
* Fungerer identisk med pakkede binærfiler og `.AppImage`-filer (bruk hele banen til `.AppImage` hvis den ikke er i `$PATH`).
