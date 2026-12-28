# Användarmanual för KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Stöd KVision:** Om du tycker att den här programvaran är användbar och tycker om att använda den kan du stödja utvecklingen av den genom att [köpa en kaffe till mig](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Denna bruksanvisning har automatiskt översatts och formaterats med hjälp av artificiell intelligens (AI).

**KVision** är en avancerad skrivbordsapplikation i VMS (Video Management System) klass designad för samtidig visning av live-videoströmmar (RTSP/ONVIF) och integration med Hikvision NVR/DVR-inspelare (både i Live-läge och Playback-arkivläge).

Programmet har optimerats för stabilitet, smidig drift (60 FPS) och minimal systemresursförbrukning.

---

## Innehållsförteckning
1. [Beskrivning av knappåtgärder](#1-description-of-button-actions)
2. [Installation och start](#2-installation-and-launching)
3. [Hantera NVR/DVR-inspelare](#3-managing-nvrdvr-recorders)
4. [Live View och Viewport Overlays](#4-live-view-and-viewport-overlays)
5. [Skärmlayouter, förinställningar och verktygsfält](#5-screen-layouts-presets-and-toolbar)
6. [Systemstatistikpanel (Systemstatistik)](#6-system-statistics-panel-system-stats)
7. [Playback Archive Player](#7-playback-archive-player)
8. [Ladda ner inspelningar (nedladdare)](#8-downloading-recordings-downloader)
9. [Avancerade inställningar och anpassning i fönstret Alternativ](#9-advanced-settings-and-customization-in-options-window)
10. [Kortkommandon och muskontroller](#10-keyboard-shortcuts-and-mouse-controls)
11. [Ta ögonblicksbilder och sökvägskonfiguration](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI-fjärrkontroll och versionsinspektion (SSH / konsol)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Beskrivning av knappåtgärder

Det här avsnittet beskriver innebörden av alla ikoner och knappar som används i programmet.

### Översta verktygsfältet
* {ICON:quit} **Stäng fönstret**: Ber om bekräftelse och avslutar programmet rent.
* {ICON:pin} **Pin Bar**: Låser den övre stapeln expanderad eller låter den automatiskt döljas när pekaren lämnar.
* {ICON:fullscreen} **Helskärm**: Växlar helskärmsläge för det aktiva fönstret.
* {ICON:minimize} **Minimera**: Minimerar fönstret till systemets aktivitetsfält.
* {ICON:options} **Alternativ**: Öppnar eller stänger sidopanelen med inspelare, layouter, inställningar och verktyg.
* {ICON:new_window} **Nytt fönster**: Öppnar ett oberoende extrafönster för kameravisning med flera bildskärmar.
* {ICON:search} **Kamerasökning (`Ctrl+F` / `Ctrl+S`)**: Öppnar snabb kamerasökning efter namn eller IP över alla inspelare och layouter.
* {ICON:nvr_status} **NVR Health Status**: Grön (OK) eller pulserande röd (fel) övervakningsindikator — klicka för att öppna `NvrStatusDialog`.
* {ICON:archive} **Arkiv**: Öppnar uppspelningsarkivfönstret.
* {ICON:instructions} **Manuell**: Öppnar detta användarmanualfönster.
* {ICON:stats} **Statistik**: Växlar vänster systemövervakningspanel (CPU, RAM, GPU, VRAM, nätverk).
* {ICON:lock} **Lås rutnät**: Förhindrar oavsiktlig redigering eller storleksändring av kamerans rutnät.
* {ICON:hamburger} **Fler alternativ**: Öppnar avancerade layout- och rutnätsverktyg (bildförhållande, avkodning, asymmetrisk cellsammanfogning).

### Viewport-överlägg (kameror)
* {ICON:snapshot} **Snapshot**: Fångar en fullupplöst JPEG-bild direkt från avkodaren.
* {ICON:play} **Kameraarkiv**: Öppnar arkivuppspelning för den kameran med den konfigurerade tillbakaspolningsförskjutningen.
* {ICON:quick_play} **Snabbuppspelning (minispelare)**: Spelar upp de senaste 30 minuterna direkt inuti kamerarutan utan att lämna Live View eller öppna hela arkivfönstret.
* {ICON:grid_1x1} **1:1-läge**: Visar videon med sin ursprungliga pixelupplösning utan att töjas ut.
* {ICON:zoom_in} **Zooma in**: Aktiverar interaktiv markeringszoom. Håll ned `Shift` medan du drar för att låsa ett 16:9-förhållande. Håll ned och dra mittenknappen för att panorera den zoomade vyn.
* {ICON:zoom_out} **Återställ zoom**: Avslutar digital zoom och återställer hela kameraramen.
* {ICON:ptz} **PTZ-kontroll**: Öppnar 8-vägs D-pad på skärmen, hastighetsväljare (`1–7`), optisk zoom (`+` / `−`), draghandtag och stängningsknapp (`×`) för PTZ-kompatibla Hikvision-kameror.
* {ICON:speaker_unmute} **Stäng av ljud**: Indikerar aktivt ljud; klicka för att stänga av ljudet.
* {ICON:speaker_mute} **Slå på ljud**: Indikerar avstängt ljud; klicka för att stänga av ljudet.

### Uppspelningsarkivfönster

**Översta fältet:**
* {ICON:close} **Stäng**: Stänger uppspelningsarkivfönstret.
* {ICON:pin} **Pin Bar**: Låser den övre raden expanderad eller tillåter automatisk döljning.
* {ICON:fullscreen} **Helskärm**: Växlar helskärmsläge.
* {ICON:sidebar} **Visa/dölj sidofält**: Växlar sidofältet för kamera och inspelare.
* {ICON:timeline_show} / {ICON:timeline_hide} **Visa/dölj tidslinje**: Växlar den nedre tidslinjen och navigeringskontrollerna.
* {ICON:video_folder} **Videomapp**: Öppnar systemmappen som innehåller nedladdade MP4-klipp.
* {ICON:photo_folder} **Snapshots Folder**: Öppnar systemmappen som innehåller sparade ögonblicksbilder.
* Grid-knappar `1x1`, `1x2`, `2x1`, `2x2`: Växla samtidig uppspelning mellan 1, 2 (horisontell/vertikal) eller 4 kameror.

**Nedre stapel och tidslinje:**
* {ICON:prev_day} **Föregående dag**: Hoppar till föregående dags inspelningar.
* {ICON:calendar_select} **Datumväljare (kalender)**: Öppnar en interaktiv kalender för att välja ett datum.
* {ICON:next_day} **Nästa dag**: Hoppar till nästa dags inspelningar.
* {ICON:today} **Idag**: Hoppar direkt tillbaka till dagens inspelningar.
* {ICON:refresh_recordings} **Uppdatera inspelningar**: Rensar cacheminnet och frågar om inspelaren efter tillgängliga segment.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Tidslinjezoom**: Ställer in den synliga tidslinjen till 1 timme, 8 timmar eller 24 timmar.
* {ICON:timeline_center} **Center tidslinje**: Centrerar tidslinjevyn på det aktuella spelhuvudet.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Uppspelningshastighet**: Växlar mellan 1x, 2x och 4x hastighet.
* {ICON:download} **Ladda ner**: Öppnar inspelningsexportverktyget för att spara ett klipp på disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Hoppa tillbaka**: Spolar tillbaka med 60, 45 eller 15 sekunder.
* {ICON:play} / {ICON:pause} **Spela/pausa**: Startar eller pausar arkivuppspelning.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Hoppa framåt**: Hoppa framåt med 15, 45 eller 60 sekunder.

**Andra diagnostik- och kontrollikoner:**
* {ICON:calendar} **Kalender**: Kalenderrelaterade åtgärder.
* {ICON:clock} **Tid**: Tidsnavigering och val av intervall.
* {ICON:zoom} **Skala**: Zooma vyer och tidslinjer.
* {ICON:timeline_toggle} **Tidslinjeväxling**: Tidslinjesynlighet och uppdatering.
* {ICON:trash} **Ta bort**: Tar säkert bort konfigurerade inspelare eller layouter.
* {ICON:warning} **Varning**: Viktiga systemmeddelanden och bekräftelsedialoger.

---

## 2. Installation och start

Förbyggda paket för alla plattformar som stöds publiceras på [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installationsprogram:** Ladda ner och kör `KVision-windows-x64-setup.exe`.
* **Bärbar:** Extrahera `KVision-windows-x64.zip` till valfri mapp och kör `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Så här installerar du från det förbyggda paketet:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Detta installerar applikationen, startprogrammet `.desktop` och Hikvision SDK-biblioteken under `/usr/lib/kvision`.

### Debian / Ubuntu (förbyggd `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora/RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Gör körbar och kör (deltauppdateringar stöds via den medföljande `.zsync`-filen):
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

### Bygga från källan (Linux)
Om du föredrar att bygga manuellt:

1. Installera bygg- och körtidsberoenden. På Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurera med CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Sammanställa:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installera:
   ```bash
   sudo cmake --install build
   ```

### Bygger på Ubuntu / Debian (och derivat)

#### Alternativ A: Snabbinstallationsskript (rekommenderas)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Alternativ B: Manuell konstruktion steg-för-steg
1. Aktivera `universe`-förvaret (krävs på Ubuntu 22.04 / 24.04 för Qt5 multimediapaket) och installera beroenden:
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
2. Konfigurera och bygg:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installera:
   ```bash
   sudo cmake --install build
   ```

### Lansering och användbara CLI-flaggor
Starta KVision från din programmeny eller genom att köra:
```bash
kvision
```

Vanliga startflaggor:
* `--full-screen` — starta omedelbart i helskärmsläge (används även av autostart av inloggning).
* `-c, --config <path>` — använd en anpassad `KVision.conf` / `KVision.ini` konfigurationsfil.
* `--verbose` — skriv ut detaljerade diagnostiska loggar till konsolen (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — starta isolerat demoläge med virtuella kameror och PTZ-simulering (berör inte din riktiga konfiguration).
* `--auxiliary` — intern flagga som används när extra fönster för flera bildskärmar skapas.

Huvudlösa CLI-kommandon (`kvision version`, `kvision status`, `kvision remote ...`) som körs utan en visningsserver dokumenteras i [avsnitt 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Felsökning: Live View och videoströmmar (Ubuntu / Debian)

#### Kameror upptäcks, men brickor visar en svart skärm eller ett utropstecken
1. ** Saknar QtMultimedia plugins på Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Utan `libqt5multimedia5-plugins` kan Qt Quick `VideoOutput` inte rendera avkodade ramar.

2. **RTSP-transportprotokoll (UDP blockerad):**
   De flesta routrar (särskilt med NAT/port forwarding) och många Hikvision-inspelare blockerar UDP-paket. Öppna **Inspelare**, redigera inspelaren och växla **RTSP Transport** från `Auto` eller `UDP` till **`TCP`**.

3. **Fullständig installation krävs (`sudo cmake --install build`):**
   Kör inte KVision direkt från `build/` utan att installera. `sudo cmake --install build` kopierar Hikvision SDK-bibliotek till `/usr/lib/x86_64-linux-gnu/kvision`, vilket krävs för arkivuppspelning.

4. **Testa RTSP-strömmen utanför KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Om `ffplay` spelar korrekt med `-rtsp_transport tcp` medan KVision visar en svart skärm, installera `libqt5multimedia5-plugins`.

5. **Testa lokalt med den inbyggda NVR-simulatorn:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Lägg till en inspelare i KVision med IP `127.0.0.1`, HTTP-port `17080`, RTSP-port `17554`, användare `admin`, lösenord `12345`, och transportera `TCP`, klicka sedan på **Detektera kameror** och spara. Om testdiagram med liveklockor visas fungerar KVision korrekt och problemet ligger i nätverket eller fysiska NVR-inställningar.

### Felsökning av bildskärmsskalning (KDE Plasma)

Sedan v2.4.4 känner KVision automatiskt av och tillämpar fraktionerad skrivbordsskalning (125 %, 145 %, 150 %) konfigurerad i KDE Plasma.

#### Native Wayland Support
För optimal skalning och prestanda under Wayland, installera `qt5-wayland` (Arch / Manjaro / CachyOS) eller `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Åsidosätt manuell skalning
Så här tvingar du fram en specifik skalfaktor (t.ex. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Hantera NVR/DVR-inspelare

Så här konfigurerar du en Hikvision-inspelare:
1. Öppna sidoalternativpanelen och välj fliken **Inspelare** (serverikon).
2. Ange enhetens anslutningsinställningar:
   * **IP-adress**: Inspelarens nätverksadress.
   * **SDK-port**: Hikvision SDK-port (standard `8000`).
   * **HTTP/ISAPI-port**: HTTP/ISAPI-port för kameraupptäckt och PTZ-kapacitetskontroller (standard `80`).
   * **RTSP-port**: RTSP-videoströmningsport (standard `554`).
   * **RTSP Transport**: `TCP`, `UDP`, eller `Auto` (`TCP` rekommenderas).
   * **Användarnamn**: Inspelarens användarnamn (t.ex. `admin`).
   * **Lösenord**: Inspelarens lösenord.
   * **Stream Key (BETA, valfritt)**: För inspelare med Hikvision *Stream Encryption* aktiverat, ange den skiftlägeskänsliga verifieringskoden (inkluderar en visa/dölj-växling). Möjliggör AES-128-dekryptering för livevisning (via SDK), arkivuppspelning, miniatyrbilder och dekrypterade MP4-nedladdningar i farten. Eftersom krypterad video avkodas på CPU:n istället för GPU:n, lämna det här fältet tomt för okrypterade inspelare.
   * **Inaktivera PTZ-växling**: Döljer PTZ-kontroller för alla kanaler på den här inspelaren (användbart för analoga DVR-enheter med fasta kameror).
3. Klicka på **Anslut** (eller **Spara**).
4. KVision upptäcker automatiskt aktiva kameror (kanaler) och lägger till dem i inspelningslistan.
5. **Färgkodade åtgärder & Återställ NVR-layout**: Inspelningskortets åtgärdsknappar är färgkodade för snabb skanning. Om en inspelares förinställda rutnätslayout raderades klickar du på **Återställ NVR-layout** för att återskapa den (inaktiveras automatiskt när en layout redan finns, inklusive dolda).
6. **Fönster för kameralista (`NvrCamerasWindow`)**: Klicka på bildskärmsikonen på ett inspelareskort för att öppna den sida vid sida kameralistan. Härifrån kan du:
   * **Generera miniatyrer**: Hämtar bakgrundsbilder från underströmmar så att du snabbt kan känna igen kameror.
   * **Inaktivera inaktiva NVR/DVR-kanaler**: Använd växlar per kanal eller bulk (*Välj/avmarkera alla*, *Visa inaktiverade kanaler*). Inaktiverade kanaler utelämnas från arkivets sidofält (hoppar över onödiga kvarhållnings- och rörelsefrågor), kamerasökning, generering av batch-miniatyrbilder, *Lägg till alla kanaler* och NVR-förinställd rutnätsstorlek samtidigt som anpassade namn bevaras vid återupptäckt.
   * **Inaktivera PTZ per kamera**: Snabbväxling för att dölja PTZ-kontroller för en enskild kanal.
   * **Per-camera Video Fit (`Fill` / `Fit` / `Stretch`)**: Växlingsikon med en enkel sida och bulkåtgärd för utvalda kameror.
   * **Tilldela kameror (Dra & Släpp eller Klicka & Tilldela)**: Dra valfri kamerabricka direkt till en visningsport, eller välj en visningsport och klicka på den gröna **+**-knappen.
   * **Byt namn på kameror lokalt**: Klicka på pennikonen för att tilldela ett lokalt alias utan att ändra själva NVR:n (klicka på **Återställ** för att återställa standardnamnet).
7. **SDK-inloggningsstatuspunkt**:
   * **Grön (INLOGGAD IN)**: Aktiv Hikvision SDK-session (behövs för PTZ, arkivuppspelning och nedladdningar).
   * **Röd (INTE LOGGADE IN)**: Ingen aktiv SDK-session. Okrypterade RTSP-liveströmmar fungerar fortfarande oberoende (krypterade `streamKey`-kanaler kräver SDK).
8. **NVR Health Status Monitoring (`NvrStatusDialog`)**: KVision mäter inspelare i bakgrunden för offline-/inloggningsfel, CPU-överbelastning (>85%), hårdvarufel, HDD/S.M.A.R.T. fel, oformaterade enheter och fulla enheter utan loop överskrivning. Status är tillgänglig från den översta raden och WebUI, med varningsavstängning per brännare och manuell **Kolla nu**.
9. **Ta bort en brännare**: Klicka på den röda papperskorgen och slutför tvåstegsbekräftelsen (*Bekräfta NVR-borttagning* -> *Varning!*). KVision loggar ut, tar bort brännaren från konfigurationen och rensar upp dess automatiskt genererade förinställda rutnät.

---

## 4. Live View och Viewport Overlays

Huvudfönstret renderar livevideoströmmar:
* **Camera Grid**: Visar RTSP-strömmar eller direkta Hikvision SDK-strömmar samtidigt.
* **Stream Quality Selection**: Högerklicka på en ruta för att välja **Main Stream** (högsta kvalitet) eller **Sub Stream** (lägre bandbredd och belastning). Du kan också byta alla *Auto* kameror globalt i *Inställningar → Avkodning och kvalitet*.
* **Video Fit & Aspect Ratio (`Stretch` / `Fit` / `Fill`)**: Styr hur kameraflöden fyller sina brickor på tre nivåer:
  * **Globalt** i *Inställningar → Användargränssnitt* och *Layout & Grid Tools*.
  * **Per kamera** i *Inspelningskameror*.
  * **Per viewport** via högerklicka på **Aspect Ratio**-undermenyn, *Viewport Settings* eller *Layout & Grid Tools* (med en **Reset viewports**-knapp för att rensa manuella åsidosättningar av viewport utan att påverka kamerainställningarna på brännarens nivå).
* **Kamerasökning (`Ctrl+F` / `Ctrl+S`)**: Sök bland alla inspelare och layouter efter namn eller IP. Om du klickar på ett resultat hoppar du till dess vy och markerar brickan; du kan också dra ett resultat direkt till valfri visningsport.
* **Snabb helskärmsväxling (dubbelklicka)**: Dubbelklicka på valfri kameraruta för att maximera den till helskärm; dubbelklicka igen för att återställa rutnätet.
* **Dölj automatiskt översta fältet**: Fäst eller dölj det övre fältet automatiskt (konfigurerbar triggerhöjd i px, dölj fördröjning i ms och bakgrundstransparens i *Inställningar → Användargränssnitt*).
* **Multi-Monitor & Auxiliary Windows**: Öppna oberoende extra fönster via `Ctrl+N` eller **Nytt fönster** (gräns `0–3`). KVision kommer ihåg varje fönsters målmonitor (matchad av serienummer, utdatanamn, modell eller index – inklusive Linux Wayland / KDE KWin / GNOME), normala dimensioner, position, tillstånd (`windowed`/`maximized`/`fullscreen`), lista över öppna extrafönster och varje hjälpfönsters senast laddade layout. Om du klickar på **Återställ fönsterpositioner till standard** flyttas huvudfönstret och alla öppna extrafönster tillbaka till den primära monitorn samtidigt utan att avbryta liveströmmar.

### Viewport Control Overlays
I det nedre högra hörnet av varje kameraruta (alltid synlig eller när du håller muspekaren, beroende på användargränssnittets inställningar) sitter en **enhetlig segmenterad åtgärdsfält** (med justerbar bakgrundstransparens) som innehåller upp till sex kontroller. Det övre vänstra hörnet kan också visa anslutningsstatus och ett **GPU/CPU-avkodningsmärke** (med valfri drivrutin och uppskattade VRAM-detaljer).

1. **Kameraikon (Snapshot)**: Fångar en JPEG-bild med naturlig upplösning (kvalitet 98) direkt från avkodaren och blinkar orange (`#ff7a00`) i 1 sekund.
2. **Uppspelningsikon (arkiv)**: Öppnar `PlaybackWindow` för den kameran med start vid den konfigurerade tillbakaspolningsförskjutningen (*Inställningar → Uppspelning*).
3. **Böjd pilikon (snabbuppspelning/minispelare)**: Spelar upp de senaste 30 minuterna direkt inuti kamerarutan utan att lämna Live View.
   * **Kontroller**: Spela upp/pausa, tidsstämpel och relativ offset (t.ex. `-12:34`), interaktiv tidslinjereglage med blågröna inspelningssegment, hastighetsväxling (`1x`, `2x`, `4x`) och stängningsknapp (`✕`).
   * **Zooma och panorera**: Fullständig interaktiv markeringszoom och panorering med mittenklick fungerar inuti minispelaren.
4. **1:1-ikon (Native Scale)**: Visar video pixel-för-pixel i sin ursprungliga upplösning utan att sträckas ut (markerat i ljust teal när aktiv).
5. **Förstoringsikon (interaktiv zoom)**: Dra en rektangel för att digitalt zooma in i en region:
   * **Proportionell zoom**: Håll ned **Skift** medan du drar för att låsa bildförhållandet 16:9.
   * **Panorera zoom**: Håll ned **mellanmusknappen** och dra för att panorera runt den zoomade bilden (live, arkiv och minispelare).
   * **Återställ**: Klicka på minusförstoraren med röd kant för att återgå till hela bilden.
6. **Fyrapilsikon (PTZ-kontroll)**: Visas endast på PTZ-kompatibla kanaler (autoprobed via ISAPI `PTZCtrlProxy` / `PTZCtrl`; förblir synlig om kapaciteten inte kan fastställas). Kan stängas av per brännare eller per kamera. Klicka för att växla PTZ-plattan på skärmen:
   * **8-vägs D-pad**: Tryck och håll ned för att panorera/luta/flytta diagonalt; släpp för att stoppa.
   * **Hastighetsväljare (mitten)**: `1–7` (standard `4`). Vänsterklicka snabbare, högerklicka långsammare.
   * **+ / −**: Optisk zoom in/ut medan den hålls nedtryckt.
   * **Draghandtag & Stäng-knapp**: Dra i hörnhandtaget för att flytta om dynan (dubbelklicka för att återställa). Klicka på den cirkulära stängningsknappen (`×`) i det övre högra hörnet för att stoppa rörelsen, dölja plattan och återställa tangentbordets fokus till visningsporten.
   * **Tangentbord**: Piltangenterna panorerar/lutar medan de hålls i helskärm, 1x1-layout eller när PTZ-plattan är öppen (`Esc` stänger plattan i rutnätsvy). Rörelsen stoppas automatiskt vid förlust av fokus, källan byter eller avslutar helskärm.

---

## 5. Skärmlayouter, förinställningar och verktygsfält

Hantera sparade layouter på fliken **Förinställningar** (stjärnikon):
* **Skapa nya förinställningar**: Lägg till anpassade layouter med valfritt antal kolumner/rader (t.ex. 2x2, 3x3, 4x4).
* **Anpassad märkesfärg och avkodningsläge**: Tilldela en anpassad märkesfärg och åsidosätt **Videoavkodning (`Default` / `GPU` / `CPU`)** per layout.
* **Tilldela och byt kameror**: Dra kameror från *Inspelningskameror* eller *Kamerasökning* till valfri visningsport (eller välj en ruta och klicka på **+**). Dra en visningsport till en annan för att byta dem, eller använd högerklicka på **Swap viewport**.

### Översta verktygsfältets kontroller
1. **Stäng fönster (rött ✕)**: Frågar om utgångsbekräftelse.
2. **Pin Bar**: Låser den övre stapeln synlig eller aktiverar automatisk döljning.
3. **Helskärm**: Växlar helskärmsläge.
4. **Minimera**: Minimerar fönstret och återställer dess tidigare tillstånd.
5. **ALTERNATIV**: Öppnar den vänstra sidopanelen (inspelare, layouter, grupper, inställningar, import/export, ändringslogg, om).
6. **NYTT FÖNSTER**: Öppnar ett extra fönster för flera bildskärmar.
7. **SÖK**: Öppnar kamerasökning (`Ctrl+F` / `Ctrl+S`).
8. **NVR STATUS**: Grön eller pulserande röd hälsoindikator som öppnar `NvrStatusDialog`.
9. **ARKIV**: Öppnar fönstret för uppspelningsarkiv.
10. **MANUELL**: Öppnar detta dokumentationsfönster.
11. **STATS**: Växlar den vänstra panelen Systemstatistik.
12. **Lås rutnät (hänglås)**: Låser gallerdimensioner mot oavsiktliga ändringar.
13. **Gridstorleksknappar (1x1 till 9x9)**: Växlar mellan 1 och 81 samtidiga brickor.
14. **Fler alternativ (Hamburgermeny)**: Öppnar `Layout & Grid Tools`.
15. **Förinställda/Visa & Gruppknappar**: Dynamiskt renderade layout- och gruppknappar.

### Layout- och rutnätsverktyg (`ToolsWindow`)
Den uppdaterade `ToolsWindow` visar den aktiva vyrubriken, stöder helskärm för extrafönster och stängs med `Esc`:
1. **Lås upp verktygsrutan**: Säkerhetsväxling förhindrar oavsiktliga redigeringar.
2. **Custom Grid Division (`F2` / Hold)**: Tryck och håll en rutnätsstorleksknapp eller välj den och tryck på **`F2`** för att programmera om den med en anpassad asymmetrisk delning (t.ex. `2x3`, `1x4`).
3. **Geometrikvot**: Kraft **16:9** eller **4:3** rutnätsgeometri.
4. **Video Fit & Reset viewports**: Integrerad `Stretch` / `Fit` / `Fill` väljare och **Reset viewports**-knapp.
5. **Avkodningsläge per layout**: Växla den aktiva layouten mellan *Standard*, *GPU* och *CPU*.
6. **Gridlås och celloperationer**: Synkroniserad rutnätslåsväxling, **Slå samman markerade celler** och **Dela vald cell**.

### Layoutgrupper, hopfällbara dockningsboxar och dra-och-släpp-beställning
Den omgjorda redigeraren för **Layoutgrupper** har en layout med två kolumner med en **liveförhandsgranskning i toppfältet**, dra-och-släpp-ordning, avgränsare och tydliga växlar för **Dold/Endast Grupp/På**.

#### Skapa, byta namn på och ta bort grupper
1. Öppna Alternativ (**{ICON:options}**) och välj **Layoutgrupper** (nedan **Förinställningar**).
2. Skriv ett namn i **Nytt gruppnamn...** och klicka på **Skapa grupp** (eller tryck på **Retur**).
3. Klicka på gruppnamnsfältet för att byta namn på det och bekräfta med **Retur**.
4. Papperskorgen tar bara bort gruppen (layouterna förblir intakta). **Lös upp grupp** tar bort alla grupper på en gång.

#### Tilldela layouter och "Visa även som ogrupperad"
* Vilken layout som helst (**Custom**, **NVR View** eller **NVR Grid**) kan tillhöra en eller flera grupper.
* Om du aktiverar **Visa även som ogrupperad** behålls en oberoende knapp för den layouten i det översta fältet utöver dess gruppmedlemskap.

#### Komprimerad knapp kontra expanderad ruta
* **Komprimerad**: Matchar höjden på en standardvyknapp och visar gruppnamnet med versaler (plus namnet på den aktiva vyn under när en medlemsvy är aktiv).
* **Utökad**: Animeras smidigt till en kantad behållare med en nålikon, komprimeringspil (`▾`) och knappar för alla tilldelade vyer.

#### Fästa och "komprimerat som standard" ({ICON:pin})
* **Fäst vertikalt (av)**: Förblir expanderad tills den komprimeras manuellt.
* **Minimeras som standard (på)**: Sätter ihop automatiskt när du klickar utanför, flyttar från den översta raden, döljer den översta raden eller expanderar en annan automatiskt komprimerande grupp.

#### Dra-och-släpp-beställning och radbrytningsseparatorer (`↵`)
* Dra brickor horisontellt i **Övre stapelordning** för att ordna ogrupperade vyer, grupper och avgränsare.
* Klicka på **Lägg till avgränsare** för att infoga en `↵ New line`-markör (delar rader när intilliggande grupper expanderas).
* Alla ändringar synkroniseras live mellan huvud- och extrafönster utan att avbryta videoströmmar.

---

## 6. Systemstatistikpanel (Systemstatistik)

Glider ut från den vänstra kanten av Live View för att övervaka datortillstånd och programbelastning:
* **Dubbellinjediagram (totalt system vs. KVision)**:
  * **CPU**: Systemets totala CPU-användning tillsammans med KVisions egen process-CPU-användning.
  * **GPU/VRAM**: Grafikkorts kärnbelastning och VRAM-användning (totalt system kontra KVision), plus aktiva GPU-platser. Stöder dedikerade GPU:er (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) och **integrerade GPU:er** (Intel `i915`/`xe`, AMD APU, Windows delat GPU-minne).
  * **RAM**: Minnesanvändning av `kvision` och underordnade processer.
  * **Nätverk**: Faktisk inkommande bithastighet över alla aktiva live-, arkiv- och nedladdningssessioner.
* **Multithreaded (`StatsWorker`)**: Datainsamling körs på en dedikerad tråd för att undvika att videoramen tappas.
* **Fäst växla**: Klicka på **Håll öppen** (nålikon) för att låsa panelen expanderad.

---

## 7. Uppspelningsarkivspelare

Öppna via uppspelnings-/arkivikonen på valfri kamera eller inspelare för att granska synkroniserade Hikvision-inspelningar över flera kanaler.

### Tidslinje och kontroller:
* **Konfigurerbar återspolningsförskjutning**: Öppnande av arkivuppspelning från Live View hoppar tillbaka med den offset som konfigurerats i *Inställningar → Uppspelning* (`playbackOffsetSeconds`).
* **Konfigurerbar förinställd tidslinjespann**: Ställ in standardtid för synlig tidslinje (`playbackTimelineHours`) i *Inställningar → Uppspelning*.
* **Pausa stora rutnät på arkiv**: Aktivera `pauseLargeGridsOnArchive` (med en kameratröskel) för att pausa tunga rutnät medan du granskar arkivmaterial.
* **Navigering och zoom**: Dra tidslinjen åt vänster/höger med musen och zooma mjukt med rullningshjulet.
* **Genvägar för snabbzoom**: Runda knappar **1h**, **8h** och **24h** plus ikonen **Center (hårkors)**.
* **Datumnavigering**: **<** (previous day), **>** (nästa dag), **Kalender**, **Uppdatera** (rensar cacheminne och återförfrågningar) och **Idag**.
* **Hastighet och VCR-hopp**: **1x**, **2x**, **4x** uppspelningshastigheter och **15**, **45**, **60** sekunders hoppknappar.
* **Tillgänglighetsstaplar & Auto-Follow**: Färgade staplar visar inspelade segment på disken. Det röda spelhuvudet spåras kontinuerligt och centreras automatiskt när vyn lämnas (pausas medan du drar manuellt).

### Arkiv kamera sidofält
Listar alla aktiva (icke-inaktiverade) kanaler över konfigurerade inspelare:
* **Lägg till och byt (dra och släpp eller klicka)**: Klicka på en kanal (eller dess **+**-knapp) eller dra den till valfri spelarplats utan att avbryta pågående spelare. Dra spelare mellan slots för att byta dem.
* **Kontextmeny**: Högerklicka på en plats för att byta huvud-/underström eller stänga spelaren.

---

## 8. Ladda ner inspelningar (nedladdning)

Exportera valda inspelningsintervall direkt till MP4 från Playback Archive-fönstret:
1. Klicka på nedladdningsikonen (nedåtpil) för kameran.
2. Välj start- och sluttidsintervall.
3. Välj destinationsvägen.
4. Klicka på **Ladda ner**.

### Avancerade nedladdningsfunktioner:
* **Sekventiell nedladdning av segment (1 GB-delar)**: Delar automatiskt upp långa intervall i ~1 GB-segment och laddar ner/återuppgraderar dem sekventiellt via temporära `.pspart`-filer till `.mp4`.
* **On-the-fly-dekryptering (Stream Encryption BETA)**: Inspelare med en konfigurerad `streamKey` dekrypterar automatiskt och matar ut spelbara `.mp4`-filer.
* **Anpassad temporär nedladdningsmapp (`Default` / `Custom`)**: Välj en dedikerad katalog för tillfälliga `.pspart`-filer i *Inställningar → Spara* — perfekt för USB-enheter, NAS-resurser eller molnsynkroniserade mappar.
* **Visualisering av övergripande framsteg**: Visar både den aktuella delens framsteg och den totala procentandelen för alla segment.
* **Filnamns-IP-rengöring**: Avlägsnar automatiskt inspelarens IP-adresser från video- och snapshot-filnamn (t.ex. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Avancerade inställningar och anpassning i fönstret Alternativ

Alternativs sidofält är organiserat i tydliga huvudflikar och underflikar (*Viewport Details* och *Layout & Grid Tools* öppnas kontextuellt via högerklick eller hamburgermenyn):

### 1. Inspelare (serverikon)
Fullständig Hikvision NVR/DVR-anslutningshanterare inklusive SDK/HTTP/RTSP-portar, Stream Key, PTZ-växling, layoutåterställning och kamerahantering med inaktiv kanalväxling (se avsnitt 3).

### 2. Förinställningar/vyer (stjärnikon)
Skapa sparade rutnätslayouter, ändra ordning via **dra-och-släpp**, växla översta fältets synlighet, välj en **märkesfärg** och åsidosätt **Videoavkodning (`Default` / `GPU` / `CPU`)** per layout.

#### 2a. Layoutgrupper (under Förinställningar)
Redaktör med två kolumner med förhandsgranskning av den övre raden i realtid: hopfällbara inramade grupper, **Komprimerade som standard** / standardinställningar för stift, **Ladbrytning** (`↵`) avgränsare, *Dold/endast grupp/på fält* växlar och dra-och-släpp-ordning (se avsnitt 5).

### 3. Inställningar (kugghjulsikon)
* **Allmänt**:
  * **Tillåt att flera applikationsinstanser körs** (läge för en instans som standard).
  * **Extra fönstergräns** (`0–3`).
  * **Kom ihåg fönsterpositioner, bildskärmar och öppna fönster efter omstart** (`rememberWindowPlacement`).
  * **Kom ihåg laddad vy i extrafönster efter omstart** (`rememberAuxiliaryLayouts`).
  * **Återställ fönsterpositioner till standard** — flyttar huvudfönstret och alla öppna extrafönster tillbaka till den primära monitorn utan att avbryta liveströmmar.
  * **Generera fullständiga diagnostiska loggar** (`kvision_diagnostic.log`) – även växlande live utan omstart från WebUI.
  * **Sök automatiskt efter uppdateringar** (var 12:e timme), **Stäng av pulserande uppdateringsglöd** och **Anpassad uppdateringskanal** (`updateChannel`).
* **Kamerastation**:
  * **Förhindra datorns viloläge när KVision är öppet** (aktiverat som standard).
  * **Förhindra skärmtomning och skärmsläckare medan KVision är öppen** (aktiverat som standard; på Linux, återhämtar automatiskt D-Bus-hämmare om skrivbordstjänsterna startar sent eller omstartar).
  * **Starta KVision helskärm när jag loggar in** (Linux XDG autostart utanför Flatpak; Windows `HKCU\...\Run` registernyckel; inaktiverad som standard).
* **Ljud**:
  * **Inaktivera ljudet helt**.
  * **Att maximera kameran till helskärm slår inte på ljudet**.
* **NVR-statusövervakning (`NvrMonitoring`)**:
  * Individuella växlar för offline-/inloggningsfel, CPU-överbelastning (>85 %), hårdvarufel i brännaren, hårddiskfel, oformaterade enheter och fulla enheter utan loopöverskrivning.
* **Uppspelning**:
  * Standardförskjutning för tillbakaspolning (`playbackOffsetSeconds`), standardtidslinjespann (`playbackTimelineHours`) och **Pausa livevisning på stora rutnät när arkivet är öppet** (`pauseLargeGridsOnArchive` + tröskel).
* **Spara**:
  * Standardsökväg för ögonblicksbilder, standardsökväg för inspelningar och **Tillfällig nedladdningsmapp (`Default` / `Custom`)** för `.pspart`-filer.
* **System Media Configuration (FFmpeg)**:
  * Globala standardalternativ för FFmpeg för nya kameror (rekommenderas: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) och knappen **Uppdatera alla kameror**.
  * > [!TIPS]
  * > På äldre konfigurationer, ändra `-analyzeduration 0` till `-analyzeduration 100000` (0.1s) så att kameror utan ljudspår inte stannar under FFmpegs 5-sekunders timeout.
  * `-fflags nobuffer` sänker latensen men kan stamma på instabila länkar; `-flags low_delay` snabbar upp renderingen men kan smeta ut B-frame-strömmar under snabb rörelse.
  * Markera **"Ignorera globala FFmpeg-inställningar"** i en individuell dialogruta för visningsportinställningar för att utesluta den brickan från massuppdateringar.
* **Språk**: Systemstandard plus **22 ytterligare språk** (totalt 23 språk).

#### 3a. Användargränssnitt (under Inställningar)
* **Kontextmenyinställningar (9 växlar)**: Aktivera högerklicksmeny, Tillåt byte av visningsportar, Aktivera *Ta bort kamera*, Aktivera *Byt namn*, Tillåt ändring av visningsportinställningar, Aktivera *Strömval*, Tillåt ändring av visningsportens bildförhållande (*Videopassning*), Aktivera sammanfogning och dela visningsportar*, och Aktivera *Lägg till kamera*.
* **Video Fit**: Globalt läge `Stretch` / `Fit` / `Fill` och knappen **Återställ visningsportar**.
* **Viewport Overlays**: Kanalstatus (överst till vänster), kamerainformation (nederst till vänster), **avkodningsdetaljer i märket**, kontrollikoner endast vid hovring, informationsfält endast vid hovring, **viewport-märkets teckensnittsstorlek (`viewportBadgeFontSize`)** och **handlings- och volymfältets bakgrundstransparens (`0%–100%`)**.
* **Översta fältet och fönsterbeteende**: Visa översta fältet som standard, **sväva triggerhöjd (px)**, **dölj fördröjning (ms)**, **Översta fältets bakgrundsgenomskinlighet (`0%–100%`)**, dölj muspekaren i helskärm och **inaktivera visningsportens zoomanimering**.

#### 3b. Avkodning och kvalitet (under Inställningar)
Hårdvaruacceleration är **strikt opt-in** — KVision har som standard CPU-avkodning:
* **Videoavkodning (GPU/CPU)**:
  * Globalt läge: `CPU` (standard) eller `Auto (GPU)`.
  * Kameratröskel för automatisk layout (`maxGpuStreams`) och delad samtidig **GPU-kortplatsgräns (`1–64`, `maxGpuSlots`)** över alla fönster (liveändringar balanserar om smidigt efter 300 ms).
  * **Helskärmsprioritet** och automatiskt **VRAM/RAM-säkerhetsskydd** (NVML, Linux DRM sysfs, Windows DXGI) med en 30-sekunders drivrutinsbrytare och `VRAM limit` statusindikator.
  * **Tillåt GPU-avkodning i extrafönster** och **Visa avkodningsdetaljer i viewport-märket**.
  * Per-layout åsidosätter (*Standard / GPU / CPU*).
* **Prestandaprofil (svag hårdvara)** (oberoende av CPU/GPU-avkodning):
  * **Normal (Full)**: Inbyggd upplösning, jämn skalning, obegränsad FPS (standard).
  * **Eco (Smooth)**: Konfigurerbart rutnät FPS-lock (`5 / 8 / 10 / 12 / 15`), B-frame-hoppning, smart nedskalning av strömmar bredare än `960 px` till `640 px` (lämnar vanliga delströmmar orörda) och inaktiverad rutnätsutjämning.
  * **Ultra-Eco (Keyframes)**: Nyckelrutor endast på rutnät med fler än 4 kameror.
  * Fullständig kvalitet och FPS återställs automatiskt i helskärm, 1:1-läge och snabb uppspelning.
* **Pausa videoavkodning och rendering när fönstret är minimerat**: Pausa per fönster över Windows, X11 och Wayland/KWin samtidigt som RTSP-anslutningarna hålls vid liv.
* **Global Camera Stream**: Växla alla *Auto* kameror globalt mellan `Auto`, `Main stream` och `Sub-stream` (manuellt fästa kameror behåller sitt val).

#### 3c. Fjärrkontroll — LAN WebUI (under Inställningar)
Inbyggd kontrollpanel för lokalt nätverk (**inaktiverad som standard**):
* **Protokoll och säkerhet**: Standardinställningen är **HTTPS (TLS 1.2+)** med ett automatiskt genererat självsignerat certifikat (eller anpassat `.crt`/`.key`), HTTP Digest-autentisering, konfigurerbart arbetsstationsnamn och port (standard `8787`).
* **WebUI-funktioner**:
  * Kontroller per fönster för huvud- och varje extra fönster (layout-omkopplare, helskärm, öppna/stäng extra fönster, 3-sekunders **Identifiera monitorer**-överlägg, växlar för placering/visningsbeständighet, återställ fönsterpositioner).
  * **Live Grid Preview**: Stöder upp till `9×9` (81 kameror), ögonblicksbilder på begäran som bevarar bildförhållande och `Video fit`, och en **Dölj märken**-växling.
  * Fjärrstyrd GPU/CPU, platsgränser, prestandaprofil, märkesstorlek, överlagring och kontextmenykontroller.
  * Dual-line statistikdiagram i realtid (CPU/GPU/VRAM/RAM/nätverk).
  * **NVR-statusmodal** (felinformation, tystnad per inspelningsenhet, *Kontrollera nu*).
  * **Backup Manager (`ConfigBackup`) & Export/Import**: Upptäcker `backups/` och `KVision.conf.bak`, skapar nya säkerhetskopior (`0600`), stöder lokal återställning och import på värdsidan med en **obligatorisk säkerhetskopiering** och **dubbel bekräftelse**. Nedladdningar kräver **HTTPS** och erbjuder **inga lösenord** (redigering av WebUI-lösenord/hashar, NVR-lösenord, `streamKey` och RTSP URL-uppgifter) eller **full** (efter en säkerhetsvarning).
  * Live **Diagnostisk loggning växla** och loggnedladdning, skrivskyddad **Revisionsloggvisare**, uppdateringskontroll och fjärromstart.
* **IP-åtkomstkontroll (endast skrivbord/CLI, Default-Deny)**: Tillåter privata LAN-nätverk (RFC 1918) och lokal värd som standard. Stöder individuella IP-adresser, CIDR-undernät och IPv4-intervall (blockeringslistan åsidosätter alltid godkännandelistan), en live-IP-testare, offentliga/wildcard-varningar och nyligen blockerade IP-adresser med ett klick *+ Tillåt*.
* **30-dagars granskningslogg (`remote_audit.jsonl`)**: Beständig logg över inloggningar, lockouter, blockerade IP-adresser, serverhändelser och WebUI-åtgärder med kategorifiltrering (*Alla / Inloggningar / Åtgärder / Blockerade*) och sökning. Retention (standard `30` dagar, intervall `1–3650`) är avsiktligt redigerbar endast via `KVision.conf` eller CLI.

### 4. Importera/exportera (ikon för säkerhetskopiering)
Överför fullständiga konfigurationer (`KVision.conf` / `KVision.ini`) mellan Linux och Windows med automatisk sanering av sökvägar, rensning av inkompatibel mapp/TLS-certifikatsökväg, en säkerhetskopia före import och information om aktiv konfigurationsfilssökväg.

### 5. Ändringslogg (dokument/klockikon)
Interaktiv utgivningshistorik för KVision-versioner, nya funktioner och buggfixar.

### 6. Om (infoikon)
Versionsinformation, författarkrediter, original `cctv-viewer` kredit, GitHub/supportlänkar och länkar till användbara arkivskript under `tools/`.

---

## 10. Kortkommandon och muskontroller

### Kortkommandon:
| Tangent / Genväg | Handling |
|---|---|
| **F** / **F11** | Växla helskärmsläge. |
| **M** | Stänga av / slå på ljudet (aktiv kamera med ljud). |
| **Utrymme** | Spela upp/pausa i fönstret Playback Archive. |
| **Alt + 1** till **Alt + 9** | Växla till förinställnings-/layoutindex 1 till 9. |
| **Alt + vänsterpil** | Växla till föregående förinställning/layout. |
| **Alt + högerpil** | Växla till nästa förinställning/layout. |
| **Piltangenter (upp/ner/vänster/höger)** | Navigera aktivt val mellan kamerans visningsportar. |
| **Skift + piltangenter** | Välj flera intilliggande visningsportar (t.ex. för cellsammanfogning). |
| **Ctrl + F** / **Ctrl + S** | Öppna / växla kamerasökning. |
| **Ctrl + N** | Öppna ett nytt extrafönster. |
| **Ctrl + Q** | Avsluta KVision (med bekräftelseprompt). |
| **F2** | Redigera anpassad rutnätsuppdelning i *Layout & Grid Tools*. |
| **+** / **-** | Optisk zoom in/ut (PTZ-kompatibla Hikvision-kameror). |
| **Piltangenter** (helskärm / 1x1 / PTZ-platta öppen) | Panorera/luta PTZ-kompatibla Hikvision-kameror medan de hålls; släpp för att stoppa. |
| **Skift** (dra markeringsram) | Lås bildförhållandet 16:9 under interaktiv zoom. |
| **Esc** | Stäng helskärm/stäng aktiva dialogrutor, stäng PTZ-knappen, *Alternativ/Inställningar*, *Inspelningskameror* eller *Layout- och rutnätsverktyg*. |

### Musinteraktion:
* **Vänster musknapp**:
  * **Dubbelklicka** på en kameraruta för att maximera den till helskärm; dubbelklicka igen för att återställa rutnätet.
  * Dra tidslinjen i Playback Archive för smidig navigering.
* **Mellan musknapp (klicka och dra på hjulet)**:
  * Panorera digitalt zoomad video (Live, Arkiv och Mini-spelare).
* **Höger musknapp (sammanhangsmeny)**:
  * Öppnar snabba åtgärder för den klickade brickan (ta bort, byt namn på, lägg till kamera, val av huvud/underström, bildförhållande, sammanfoga/delning, visningsportinställningar).
* **Scrollhjul för mus**:
  * Zooma tidslinjen i Playback Archive.

---

## 11. Ta ögonblicksbilder och sökvägskonfiguration

Fånga högkvalitativa ögonblicksbilder från valfri visningsport i Live View eller Playback Archive.

### Ta ögonblicksbilder:
1. Klicka på kameraikonen i det nedre högra hörnet av valfri visningsport.
2. Ramen sparas som en JPEG (kvalitet 98 — praktiskt taget förlustfri).
3. Kameraikonen blinkar orange (`#ff7a00`) i 1 sekund för att bekräfta.
4. **Fullupplösning**: Arkivögonblicksbilder fångas med strömmens fullständiga inbyggda avkodarupplösning oavsett brickstorlek eller skärmskalning.

### Spara sökvägskonfigurationer:
1. Gå till **Inställningar** (kugghjulsikon).
2. Konfigurera under **Spara**:
   * **Standardsökväg för ögonblicksbilder**: Mapp för ögonblicksbilder (standard till mappen OS Pictures, t.ex. `Pictures/CCTV`).
   * **Standardinspelningssökväg**: Mapp för nedladdade MP4-klipp (standard till OS Videos-mappen, t.ex. `Videos/CCTV`).
   * **Tillfällig nedladdningsmapp (`Default` / `Custom`)**: Mapp för temporära `.pspart`-filer skapade under MP4-exporter.
3. Genom att klicka på `...` öppnas den inbyggda OS-mappväljaren.
4. **Webbläsarknappbeteende**: Öppnas vid den konfigurerade sökvägen om den finns; annars faller tillbaka till din hemkatalog.

### Användargränssnittsinställningar (UI):
1. Gå till **Inställningar → Användargränssnitt**.
2. Anpassa kakelöverlägg och läsbarhet:
   * **Visa kanalstatus i det övre vänstra hörnet** (standard aktiverad).
   * **Visa kamerainformation i det nedre vänstra hörnet** (standard aktiverat).
   * **Visa avkodningsdetaljer i viewport-märket** (standardinaktiverad) — visar GPU/CPU-drivrutin och uppskattat VRAM.
   * **Visa kontrollikoner endast när du svävar** (standard aktiverad).
   * **Visa informationsfält endast när du håller muspekaren** (standard inaktiverad).
   * **Viewport-märkets teckensnittsstorlek** och **Action- och volymfältets bakgrundstransparens** (`0%–100%`).

---

## 12. Huvudlös CLI-fjärrkontroll och versionsinspektion (SSH / konsol)

KVision inkluderar ett huvudlöst konsolläge som körs **utan en skrivbordsskärmsserver (`DISPLAY` / Wayland)**, vilket gör den idealisk för att hantera en kameraarbetsstation över SSH. Den kommunicerar med den pågående skrivbordsinstansen via en användarspecifik lokal IPC-socket (`kvision-ctl-<hash>`) — på Linux är `libPlayCtrl.so` lazy-loaded så stdout och `--json`-utgången innehåller inget `XOpenDisplay`-brus.

### Grundläggande kommandon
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

### Vanliga alternativ

* `-c, --config <path>` — rikta in en anpassad `KVision.conf` / `KVision.ini`-fil.
* `--demo` — rikta in sig på en isolerad `--demo`-lägesinstans.
* `--json` — matar ut maskinläsbar JSON (fungerar rent med `jq`).
* `--require-running` — avsluta med ett fel om ingen matchande KVision-instans körs.
* `-u, --user <name>` — HTTP Digest användarnamn.
* `--password-prompt` / `--password-stdin` — ange lösenordet säkert utan att lämna det i skalhistoriken eller `ps` (minst 8 tecken).
* `-p, --port <1024-65535>` — WebUI-lyssningsport (standard `8787`).
* `--https` / `--http` — tjäna över TLS 1.2+ (standard) eller vanlig HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — använd anpassade PEM-certifikat/nyckelfiler eller generera det automatiskt självsignerade certifikatet.
* `--station-name <name>` — anpassat arbetsstationsnamn som visas i WebUI-huvudet.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — växla mellan RFC 1918 LAN och lokal värdåtkomst.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4-intervallets godkännandelista och blockeringslista (blockeringslistan åsidosätter alltid godkännandelistan).
* `--audit-retention <days>` — lagringsperiod för revisionslogg (`1–3650` dagar).

### Offline reserv- och säkerhetsanteckningar

* **När KVision inte körs**, validerar `kvision remote enable|config|disable` alla ingångar och sparar dem offline till `KVision.conf` (inklusive Digest `passwordHash`) så att de tillämpas automatiskt vid nästa uppstart. Skicka `--require-running` i automatiseringsskript för att kräva en live-instans.
* **När KVision körs** gäller uppdateringar omedelbart och synkroniseras live till *Inställningar → Fjärrkontroll* om fönstret Inställningar är öppet.
* **Användarägande**: Den lokala IPC-socket är begränsad till samma OS-användare som kör KVision på skrivbordet. Om du ansluter via SSH som `root`, kör `sudo -u <desktop-user> kvision remote ...`.
* Fungerar identiskt med paketerade binärfiler och `.AppImage`-filer (använd hela sökvägen till `.AppImage` om den inte finns i `$PATH`).
