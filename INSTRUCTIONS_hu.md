# KVision felhasználói kézikönyv

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **KVision támogatása:** Ha hasznosnak találja ezt a szoftvert és élvezi a használatát, akkor [https://buymeacoffee.com/arkanis) támogathatja a fejlesztését. ☕

> [!NOTE]
> Ezt a használati útmutatót a mesterséges intelligencia (AI) segítségével automatikusan lefordították és formázták.

A **KVision** egy fejlett VMS (Video Management System) osztályú asztali alkalmazás, amelyet az élő videofolyamok (RTSP/ONVIF) egyidejű megtekintésére és a Hikvision NVR/DVR-felvevőkkel való integrációra terveztek (élő módban és lejátszási archiválási módban egyaránt).

A program stabilitásra, zökkenőmentes működésre (60 FPS) és minimális rendszererőforrás-felhasználásra lett optimalizálva.

---

## Tartalomjegyzék
1. [A gombműveletek leírása](#1-description-of-button-actions)
2. [Telepítés és indítás](#2-installation-and-launching)
3. [NVR/DVR-felvevők kezelése](#3-managing-nvrdvr-recorders)
4. [Élő nézet és nézetablak fedvények](#4-live-view-and-viewport-overlays)
5. [Képernyőelrendezések, előbeállítások és eszköztár](#5-screen-layouts-presets-and-toolbar)
6. [Rendszerstatisztikai panel (Rendszerstatisztikák)](#6-system-statistics-panel-system-stats)
7. [Lejátszási archív lejátszó](#7-playback-archive-player)
8. [Felvételek letöltése (Letöltő)](#8-downloading-recordings-downloader)
9. [Speciális beállítások és testreszabás a Beállítások ablakban](#9-advanced-settings-and-customization-in-options-window)
10. [Billentyűparancsok és egérvezérlők](#10-keyboard-shortcuts-and-mouse-controls)
11. [Pillanatképek készítése és az útvonal konfigurációja](#11-taking-snapshots-and-path-configuration)
12. [Fej nélküli CLI távirányító és verzióellenőrzés (SSH / konzol)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. A gombműveletek leírása

Ez a rész az alkalmazásban használt összes ikon és gomb jelentését írja le.

### Felső eszköztár
* {ICON:quit} **Ablak bezárása**: Megerősítést kér, és tisztán kilép az alkalmazásból.
* {ICON:pin} **Pin Bar**: Kibontva zárolja a felső sávot, vagy lehetővé teszi az automatikus elrejtést, amikor a mutató kilép.
* {ICON:fullscreen} **Teljes képernyő**: Átkapcsolja a teljes képernyős módot az aktív ablakhoz.
* {ICON:minimize} **Kis méret**: A rendszertálcára mutató ablakot kicsinyíti.
* {ICON:options} **Opciók**: Megnyitja vagy bezárja a rögzítőket, elrendezéseket, beállításokat és eszközöket tartalmazó oldalpanelt.
* {ICON:new_window} **Új ablak**: Független segédablakot nyit meg a többmonitoros kamerás megtekintéshez.
* {ICON:search} **Kamera keresés (`Ctrl+F` / `Ctrl+S`)**: Megnyitja a gyors kamerakeresést név vagy IP alapján az összes rögzítőn és elrendezésen.
* {ICON:nvr_status} **NVR állapota**: Zöld (OK) vagy villogó piros (hiba) jelzőfény – kattintson a `NvrStatusDialog` megnyitásához.
* {ICON:archive} **Archívum**: Megnyitja a Playback Archive ablakot.
* {ICON:instructions} **Kézi**: Megnyitja ezt a felhasználói kézikönyv ablakot.
* {ICON:stats} **Statisztika**: A bal oldali rendszerfigyelő panel (CPU, RAM, GPU, VRAM, hálózat) váltása.
* {ICON:lock} **Rácszár**: Megakadályozza a kamerarács véletlenszerű szerkesztését vagy átméretezését.
* {ICON:hamburger} **További beállítások**: Megnyitja a speciális elrendezési és rácseszközöket (képarány, dekódolás, aszimmetrikus cellaegyesítés).

### Nézetablakok (kamerák)
* {ICON:snapshot} **Pillanatfelvétel**: Teljes felbontású JPEG képkockát rögzít közvetlenül a dekóderről.
* {ICON:play} **Kamera archívum**: Megnyitja az archív lejátszást az adott kamerához a konfigurált visszatekerési eltolás mellett.
* {ICON:quick_play} **Gyors lejátszás (minilejátszó)**: Az utolsó 30 percet közvetlenül a kameralapon belül játssza le anélkül, hogy elhagyná az Élő nézetet vagy megnyitná a teljes archív ablakot.
* {ICON:grid_1x1} **1:1 mód**: A videót a natív pixel felbontásban jeleníti meg, nyújtás nélkül.
* {ICON:zoom_in} **Nagyítás**: Engedélyezi az interaktív kijelölő nagyítást. Húzás közben tartsa lenyomva a `Shift` gombot a 16:9-es képarány rögzítéséhez. Tartsa lenyomva és húzza a középső egérgombot a nagyított nézet pásztázásához.
* {ICON:zoom_out} **Zoom visszaállítása**: Kilép a digitális zoomból, és visszaállítja a teljes kameraképet.
* {ICON:ptz} **PTZ vezérlés**: Megnyitja a képernyőn a 8 irányú D-padot, a sebességválasztót (`1–7`), az optikai zoomot (`+` / `−`), a fogantyút és a bezárás gombot (`×`) a PTZ-képes Hikvision kamerákhoz.
* {ICON:speaker_unmute} **Hang némítása**: Az aktív hangot jelzi; kattintson a némításhoz.
* {ICON:speaker_mute} **Hang némítása**: Elnémított hangot jelez; kattintson a némítás feloldásához.

### Lejátszási archívum ablak

**Felső bár:**
* {ICON:close} **Bezárás**: Bezárja a Playback Archive ablakot.
* {ICON:pin} **Pin Bar**: Kibontva zárolja a felső sávot, vagy lehetővé teszi az automatikus elrejtést.
* {ICON:fullscreen} **Teljes képernyő**: Bekapcsolja a teljes képernyős módot.
* {ICON:sidebar} **Oldalsáv megjelenítése/elrejtése**: A kamera és a felvevő lista oldalsávjának váltása.
* {ICON:timeline_show} / {ICON:timeline_hide} **Idővonal megjelenítése/elrejtése**: Bekapcsolja az alsó idővonalat és a navigációs vezérlőket.
* {ICON:video_folder} **Videó mappa**: Megnyitja a letöltött MP4 klipeket tartalmazó rendszermappát.
* {ICON:photo_folder} **Pillanatképek mappa**: Megnyitja a mentett pillanatképeket tartalmazó rendszermappát.
* Rács gombok `1x1`, `1x2`, `2x1`, `2x2`: Váltás az egyidejű lejátszás között 1, 2 (vízszintes/függőleges) vagy 4 kamera között.

**Alsó sáv és idővonal:**
* {ICON:prev_day} **Előző nap**: Ugrás az előző napi felvételekre.
* {ICON:calendar_select} **Dátumválasztó (naptár)**: Megnyit egy interaktív naptárt a dátum kiválasztásához.
* {ICON:next_day} **Next Day**: Ugrás a következő napi felvételekre.
* {ICON:today} **Ma**: Egyenesen visszaugrik a mai felvételekhez.
* {ICON:refresh_recordings} **Felvételek frissítése**: Törli a gyorsítótárat, és újra lekérdezi a rögzítőt az elérhető szegmensekre vonatkozóan.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Idővonal nagyítás**: A látható idővonal hosszát 1 órára, 8 órára vagy 24 órára állítja be.
* {ICON:timeline_center} **Középső idővonal**: Az idővonal nézetet az aktuális lejátszófej középpontjába állítja.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Lejátszási sebesség**: Váltás 1x, 2x és 4x sebesség között.
* {ICON:download} **Letöltés**: Megnyitja a felvétel exportáló eszközt a klip lemezre mentéséhez.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Ugrás vissza**: 60, 45 vagy 15 másodperccel visszateker.
* {ICON:play} / {ICON:pause} **Lejátszás / Szünet**: Elindítja vagy szünetelteti az archív lejátszást.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Ugrás előre**: Előreugrás 15, 45 vagy 60 másodperccel.

**Egyéb diagnosztikai és vezérlőikonok:**
* {ICON:calendar} **Naptár**: Naptárral kapcsolatos műveletek.
* {ICON:clock} **Idő**: Időbeli navigáció és tartomány kiválasztása.
* {ICON:zoom} **Skála**: Nézetek és idővonalak nagyítása.
* {ICON:timeline_toggle} **Idővonal Toggle**: Idővonal láthatósága és frissítése.
* {ICON:trash} **Törlés**: Biztonságosan eltávolítja a konfigurált rögzítőket vagy elrendezéseket.
* {ICON:warning} **Figyelem**: Fontos rendszerinformációk és megerősítő párbeszédpanelek.

---

## 2. Telepítés és indítás

Az összes támogatott platform előre elkészített csomagjait a [GitHub Releases](https://github.com/Arkanista/KVision/releases oldalon teszik közzé).

### Windows (x64)
* **Telepítő:** Töltse le és futtassa a `KVision-windows-x64-setup.exe` programot.
* **Hordozható:** Bontsa ki a `KVision-windows-x64.zip`-ot bármelyik mappába, és futtassa a `kvision.exe`-t.

### Arch Linux / CachyOS / Manjaro (Pacman)
Telepítés az előre elkészített csomagból:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Ezzel telepíti az alkalmazást, a `.desktop` indítót és a Hikvision SDK könyvtárakat a `/usr/lib/kvision` alatt.

### Debian / Ubuntu (előre beépített `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Tegye végrehajthatóvá és futtassa (a delta frissítéseket a mellékelt `.zsync` fájl támogatja):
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

### Forrásból építés (Linux)
Ha inkább manuálisan szeretne építeni:

1. Telepítse a build- és futásidejű függőségeket. Arch Linux / CachyOS rendszeren:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurálás a CMake segítségével:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Összeállítás:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Telepítés:
   ```bash
   sudo cmake --install build
   ```

### Ubuntu / Debian (és származékai) alapú

#### A lehetőség: Gyorstelepítő szkript (ajánlott)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### B lehetőség: Kézi készítés lépésről lépésre
1. Engedélyezze a `universe` tárolót (az Ubuntu 22.04 / 24.04 esetén Qt5 multimédiás csomagokhoz szükséges), és telepítse a függőségeket:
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
2. Konfigurálás és összeállítás:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Telepítés:
   ```bash
   sudo cmake --install build
   ```

### Indítása és hasznos CLI Flags
Indítsa el a KVisiont az alkalmazás menüjéből vagy futtassa:
```bash
kvision
```

Gyakori indítási jelzők:
* `--full-screen` — azonnali indítás teljes képernyős módban (a bejelentkezési automatikus indítás is használja).
* `-c, --config <path>` — egyéni `KVision.conf` / `KVision.ini` konfigurációs fájl használata.
* `--verbose` — részletes diagnosztikai naplók nyomtatása a konzolra (`[PTZ]`, GPU, WebUI stb.).
* `--demo` — elszigetelt Demo mód indítása virtuális kamerákkal és PTZ szimulációval (nem érinti a valós konfigurációt).
* `--auxiliary` – belső jelző, amelyet a többmonitoros kiegészítő ablakok létrehozásakor használnak.

A megjelenítőkiszolgáló nélkül futó fej nélküli CLI parancsokat (`kvision version`, `kvision status`, `kvision remote ...`) a [12] (#12-headless-cli-remote-control--version-inspection-ssh--console) dokumentálja.

### Hibaelhárítás: Élő nézet és videofolyamok (Ubuntu / Debian)

#### A rendszer kamerákat észlel, de a csempéken fekete képernyő vagy felkiáltójel látható
1. **Hiányzó QtMultimedia beépülő modul az Ubuntun:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   A `libqt5multimedia5-plugins` nélkül a Qt Quick `VideoOutput` nem tudja megjeleníteni a dekódolt képkockákat.

2. **RTSP szállítási protokoll (UDP blokkolva):**
   A legtöbb útválasztó (különösen NAT/port-továbbítással) és sok Hikvision-felvevő blokkolja az UDP-csomagokat. Nyissa meg a **Rögzítőket**, szerkessze a felvevőt, és állítsa az **RTSP Transport** beállítást `Auto`-ról vagy `UDP`-ről **`TCP`**-ra.

3. **Teljes telepítés szükséges (`sudo cmake --install build`):**
   Telepítés nélkül ne futtassa a KVisiont közvetlenül a `build/`-ból. A `sudo cmake --install build` átmásolja a Hikvision SDK-könyvtárakat a `/usr/lib/x86_64-linux-gnu/kvision`-ba, ami szükséges az archív lejátszáshoz.

4. **Tesztelje az RTSP adatfolyamot a KVisionon kívül:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Ha a `ffplay` megfelelően játszik a `-rtsp_transport tcp`-vel, miközben a KVision fekete képernyőt mutat, telepítse a `libqt5multimedia5-plugins`-ot.

5. **Tesztelés helyben a beépített NVR-szimulátorral:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Adjon hozzá egy felvevőt a KVision-hoz IP `127.0.0.1`, HTTP port `17080`, RTSP port `17554`, felhasználó `admin`, jelszó `12345` és szállítás `TCP` használatával, majd kattintson a **Kamerák észlelése** lehetőségre, és mentse. Ha megjelennek az élő órákat tartalmazó tesztdiagramok, a KVision megfelelően működik, és a probléma a hálózati vagy a fizikai NVR beállításaiban rejlik.

### Képernyőméretezési hibaelhárítás (KDE plazma)

A 2.4.4-es verzió óta a KVision automatikusan felismeri és alkalmazza a KDE Plasmában beállított töredékes asztali méretezést (125%, 145%, 150%).

#### Natív Wayland támogatás
A Wayland alatti optimális méretezés és teljesítmény érdekében telepítse a `qt5-wayland` (Arch / Manjaro / CachyOS) vagy a `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Kézi méretezés felülbírálása
Egy adott léptéktényező (pl. **150%**) kényszerítése:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. NVR/DVR-felvevők kezelése

A Hikvision felvevő konfigurálása:
1. Nyissa meg az oldalsó beállítási panelt, és válassza a **Rögzítők** lapot (szerver ikon).
2. Adja meg az eszköz csatlakozási beállításait:
   * **IP-cím**: A rögzítő hálózati címe.
   * **SDK-port**: Hikvision SDK-port (alapértelmezett `8000`).
   * **HTTP / ISAPI port**: HTTP/ISAPI port a kamerafelderítéshez és a PTZ képességek ellenőrzéséhez (alapértelmezett `80`).
   * **RTSP port**: RTSP video streaming port (alapértelmezett `554`).
   * **RTSP szállítás**: `TCP`, `UDP` vagy `Auto` (a `TCP` ajánlott).
   * **Felhasználónév**: A rögzítő felhasználóneve (pl. `admin`).
   * **Password**: A rögzítő jelszava.
   * **Streamkulcs (BÉTA, opcionális)**: A Hikvision *Stream Encryption* engedélyezésével rendelkező felvevők esetében adja meg a kis- és nagybetűk megkülönböztető kódját (beleértve a megjelenítés/elrejtés kapcsolót). Lehetővé teszi az AES-128 visszafejtését élő nézethez (SDK-n keresztül), archív lejátszáshoz, bélyegképekhez és menet közbeni dekódolt MP4 letöltéshez. Mivel a titkosított videó dekódolása a CPU-n történik a GPU helyett, hagyja üresen ezt a mezőt a nem titkosított felvevők esetében.
   * ** PTZ kapcsoló kikapcsolása**: Elrejti a PTZ vezérlőket a felvevő összes csatornájához (hasznos a rögzített kamerás analóg DVR-eknél).
3. Kattintson a **Csatlakozás** (vagy a **Mentés**) gombra.
4. A KVision automatikusan felismeri az aktív kamerákat (csatornákat), és hozzáadja őket a rögzítők listájához.
5. **Színkódolt műveletek és NVR-elrendezés visszaállítása**: A felvevőkártya műveletgombjai színkóddal vannak ellátva a gyors szkennelés érdekében. Ha egy felvevő előre beállított rácselrendezését törölték, kattintson az **NVR-elrendezés visszaállítása** elemre az újbóli létrehozásához (automatikusan le van tiltva, ha már létezik elrendezés, beleértve a rejtetteket is).
6. **Kameralista ablak (`NvrCamerasWindow`)**: Kattintson a felvevőkártyán lévő monitor ikonra a csempézett kameralista megnyitásához. Innen a következőket teheti:
   * **Indexképek generálása**: háttér-pillanatfelvételeket kér az alfolyamokból, így gyorsan felismerheti a kamerákat.
   * **Inaktív NVR/DVR-csatornák letiltása**: Használjon csatornánkénti vagy tömeges kapcsolót (*Összes kijelölése/kijelölés törlése*, *Letiltott csatornák megjelenítése*). A letiltott csatornák kimaradnak az Archívum oldalsávról (a szükségtelen megőrzési és mozgási lekérdezések kihagyása), a kamerakeresésből, a kötegelt indexkép generálásból, az *összes csatorna hozzáadása* és az NVR előre beállított rácsméretezéséből, miközben megőrzi az egyéni neveket az újbóli felfedezés során.
   * **Kameránkénti PTZ letiltása**: Gyors kapcsoló az egyes csatornák PTZ vezérlőinek elrejtéséhez.
   * **Kameránkénti videoillesztés (`Fill` / `Fit` / `Stretch`)**: Egylapos kapcsolóikon és tömeges művelet a kiválasztott kamerákhoz.
   * **Kamerák hozzárendelése (Drag & Drop vagy Click & Assign)**: Húzza bármelyik kameracsempét közvetlenül egy nézetablakra, vagy válasszon ki egy nézetablakot, és kattintson a zöld **+** gombra.
   * **Kamerák helyi átnevezése**: Kattintson a ceruza ikonra, ha az NVR megváltoztatása nélkül szeretne helyi álnevet rendelni (az alapértelmezett név visszaállításához kattintson a **Visszaállítás** gombra).
7. **SDK bejelentkezési állapotpont**:
   * **Zöld (BEJELENTKEZVE)**: Aktív Hikvision SDK-munkamenet (PTZ-hez, archív lejátszáshoz és letöltésekhez szükséges).
   * **Piros (NINCS BEJELENTKEZVE)**: Nincs aktív SDK-munkamenet. A titkosítatlan RTSP élő közvetítések továbbra is függetlenül működnek (a titkosított `streamKey` csatornákhoz SDK szükséges).
8. **NVR állapotfigyelés (`NvrStatusDialog`)**: A KVision lekérdezi a rögzítőket a háttérben offline/bejelentkezési hibák, CPU túlterhelés (>85%), hardverhibák, HDD/S.M.A.R.T. hibák, formázatlan meghajtók és hurok felülírás nélküli teljes meghajtók. Az állapot a felső sávról és a WebUI-ról érhető el, felvevőnkénti riasztás némítással és manuális **Ellenőrizze**.
9. **Rögzítő eltávolítása**: Kattintson a piros kuka ikonra, és fejezze be a kétlépcsős megerősítést (*NVR-törlés megerősítése* -> *Figyelem!*). A KVision kijelentkezik, eltávolítja a rögzítőt a konfigurációból, és megtisztítja az automatikusan generált előre beállított rácsokat.

---

## 4. Élő nézet és nézetablak átfedések

A főablak élő videó streameket jelenít meg:
* **Camera Grid**: Egyidejűleg jeleníti meg az RTSP adatfolyamokat vagy a közvetlen Hikvision SDK adatfolyamokat.
* **Adatfolyam minőségének kiválasztása**: Kattintson a jobb gombbal egy csempére a **Fő adatfolyam** (legjobb minőség) vagy **Sub Stream** (kisebb sávszélesség és terhelés) kiválasztásához. Az összes *Automatikus* kamerát globálisan is átkapcsolhatja a *Beállítások → Dekódolás és minőség* menüpontban.
* **Videó illeszkedése és képaránya (`Stretch` / `Fit` / `Fill`)**: Három szinten szabályozhatja, hogy a kamera feedjei hogyan töltsék ki a csempéket:
  * **Globálisan** a *Beállítások → Felhasználói felület* és az *Elrendezés és rácseszközök* menüpontban.
  * **Kameránként** a *Rögzítő kamerákban*.
  * **Nézetablakonként** a jobb gombbal kattintva a **Képarány** almenü, a *Nézetablak beállításai* vagy a *Elrendezés és rácseszközök* elemre (a **Nézetablak visszaállítása** gombbal törölheti a kézi nézetablak felülírásait a rögzítő szintű kamerabeállítások befolyásolása nélkül).
* **Kamerás keresés (`Ctrl+F` / `Ctrl+S`)**: Keresés az összes felvevő és elrendezés között név vagy IP-cím alapján. Az eredményre kattintva a nézetre ugrik, és kiemeli a csempét; az eredményt közvetlenül bármelyik nézetablakra is húzhatja.
* **Gyors teljes képernyő váltás (dupla kattintás)**: Kattintson duplán bármelyik kameralapra, hogy teljes képernyőre maximalizálja; kattintson ismét duplán a rács visszaállításához.
* **Felső sáv automatikus elrejtése**: A felső sáv rögzítése vagy automatikus elrejtése (konfigurálható triggermagasság px-ben, elrejtési késleltetés ms-ban és a háttér átlátszósága a *Beállítások → Felhasználói felület* menüpontban).
* **Többmonitoros és kiegészítő ablakok**: Független segédablakok megnyitása a `Ctrl+N` vagy **Új ablak** segítségével (korlát `0–3`). A KVision megjegyzi az egyes ablakok célmonitorát (sorozatszámmal, kimenetnévvel, modellel vagy indexszel egyeztetve – beleértve a Linux Wayland / KDE KWin / GNOME-ot), a normál méreteket, a pozíciót, az állapotot (`windowed`/`maximized`/`fullscreen`), a megnyitott segédablakok listáját és az egyes segédablak utoljára újraindított elrendezését. Az **Ablakpozíciók alaphelyzetbe állítása** lehetőségre kattintva a főablak és az összes nyitott kiegészítő ablak egyidejűleg visszakerül az elsődleges monitorra, az élő közvetítések megszakítása nélkül.

### Nézetablak vezérlő fedvények
Az egyes kameracsempék jobb alsó sarkában (a felhasználói felület beállításaitól függően mindig látható vagy lebegve) található egy **egységes szegmentált műveletsáv** (állítható háttérátlátszósággal), amely legfeljebb hat vezérlőt tartalmaz. A bal felső sarokban a kapcsolat állapota és a **GPU/CPU dekódolási jelvény** is megjeleníthető (opcionális illesztőprogram és becsült VRAM-adatokkal).

1. **Kameraikon (pillanatfelvétel)**: Natív felbontású JPEG-kockát (98-as minőség) rögzít közvetlenül a dekóderből, és narancssárgán (`#ff7a00`) villog 1 másodpercig.
2. **Lejátszási ikon (Archívum)**: Megnyitja az adott kamera `PlaybackWindow` elemét a konfigurált visszatekerés eltolásától kezdve (*Beállítások → Lejátszás*).
3. **Görbített nyíl ikon (Gyors lejátszás / Minilejátszó)**: Az utolsó 30 percet közvetlenül a kameralapon belül játssza le anélkül, hogy elhagyná az Élő nézetet.
   * **Kezelőszervek**: Lejátszás/Szünet, időbélyeg és relatív eltolás (pl. `-12:34`), interaktív idővonal-csúszka kékeszöld felvételi szegmensekkel, sebességváltó (`1x`, `2x`, `4x`) és bezárás gomb (`✕`).
   * **Zoom & Pan**: Teljes interaktív kijelölő zoom és középső gombos pásztázás működik a minilejátszóban.
4. **1:1 ikon (natív méretarány)**: A videót pixelenként natív felbontásban, nyújtás nélkül jeleníti meg (aktív kékeszöld színnel kiemelve).
5. **Nagyító ikon (interaktív zoom)**: húzzon egy téglalapot egy régió digitális nagyításához:
   * **Arányos zoom**: Tartsa lenyomva a **Shift** billentyűt húzás közben a 16:9-es képarány rögzítéséhez.
   * **Pásztázás**: Tartsa lenyomva a **középső egérgombot**, és húzással pásztázhat a nagyított képen (élő, archív és minilejátszó).
   * **Reset**: Kattintson a piros szegélyű mínusz nagyítóra a teljes képhez való visszatéréshez.
6. **Négy nyíl ikon (PTZ-vezérlés)**: Csak a PTZ-képes csatornákon jelenik meg (automatikus vizsgálat ISAPI `PTZCtrlProxy` / `PTZCtrl` segítségével; látható marad, ha a képességek nem határozhatók meg). Felvevőnként vagy kameránként letiltható. Kattintson ide a képernyőn megjelenő PTZ pad váltásához:
   * **8 irányú D-pad**: Tartsa lenyomva a pásztázáshoz/döntéshez/átlós mozgatáshoz; engedje el, hogy megálljon.
   * **Sebességválasztó (középen)**: `1–7` (alapértelmezett `4`). Bal kattintás gyorsabb, jobb gomb lassabban.
   * **+ / −**: Optikai nagyítás/kicsinyítés nyomva tartás közben.
   * **Húzás és bezárás gomb**: Húzza el a sarokfogantyút a párna áthelyezéséhez (kattintson duplán a visszaállításhoz). Kattintson a körkörös bezárás (`×`) gombra a jobb felső sarokban a mozgás leállításához, a pad elrejtéséhez és a billentyűzet fókuszának visszaállításához a nézetablakba.
   * **Billentyűzet**: A nyílbillentyűk pásztáznak/dönthetők teljes képernyőn, 1x1-es elrendezésben, vagy amikor a PTZ pad nyitva van (a `Esc` bezárja a padot rácsnézetben). A mozgás automatikusan leáll fókuszvesztéskor, forrásváltáskor vagy a teljes képernyőből való kilépéskor.

---

## 5. Képernyőelrendezések, Előbeállítások és Eszköztár

A mentett elrendezések kezelése az **Előbeállítások** lapon (csillag ikon):
* **Új előre beállított értékek létrehozása**: Adjon hozzá egyéni elrendezéseket tetszőleges oszlop-/sorszámmal (pl. 2x2, 3x3, 4x4).
* **Egyéni jelvényszín és dekódolási mód**: Rendeljen hozzá egyéni jelvényszínt, és írja felül a **Videodekódolást (`Default` / `GPU` / `CPU`)** elrendezésenként.
* **Kamerák hozzárendelése és cseréje**: Húzza a kamerákat a *Rögzítőkamerák* vagy a *Kamerakereső* közül bármelyik nézetablakra (vagy válasszon ki egy csempét, és kattintson a **+** elemre). Húzza az egyik nézetablakot a másikra a felcseréléséhez, vagy kattintson a jobb gombbal a **Nézetablakok cseréje** lehetőségre.

### Felső eszköztár vezérlői
1. **Ablak bezárása (piros ✕)**: A kilépés megerősítését kéri.
2. **Pin Bar**: Láthatóvá teszi a felső sávot, vagy engedélyezi az automatikus elrejtést.
3. **Teljes képernyő**: Bekapcsolja a teljes képernyős módot.
4. **Kis méret**: Kis méretre csökkenti az ablakot, és visszaállítja a korábbi állapotát.
5. **OPCIÓK**: Megnyitja a bal oldali panelt (rögzítők, elrendezések, csoportok, beállítások, import/exportálás, változásnapló, névjegy).
6. **ÚJ ABLAK**: Megnyit egy többmonitoros kiegészítő ablakot.
7. **KERESÉS**: Megnyitja a Kamerakeresést (`Ctrl+F` / `Ctrl+S`).
8. **NVR ÁLLAPOT**: Zöld vagy villogó piros állapotjelző megnyitása `NvrStatusDialog`.
9. **ARCHÍVUM**: Megnyitja a Playback Archive ablakot.
10. **KÉZI**: Megnyitja ezt a dokumentációs ablakot.
11. **STATS**: Bekapcsolja a bal oldali Rendszerstatisztika panelt.
12. **Reteszelő rács (lakat)**: A rács méreteit rögzíti a véletlen változtatások ellen.
13. **Rácsméret gombok (1x1-től 9x9-ig)**: Váltás 1 és 81 egyidejű csempe között.
14. **További opciók (Hamburger menü)**: Megnyitja a `Layout & Grid Tools`-t.
15. **Előre beállított / Nézet és csoport gombok**: Dinamikusan megjelenített elrendezés és csoport gombok.

### Layout & Grid Tools (`ToolsWindow`)
A frissített `ToolsWindow` az aktív nézet fejlécét mutatja, támogatja a teljes képernyőt a kiegészítő ablakoknál, és a `Esc`-vel záródik:
1. **Az eszközök panel feloldása**: Biztonsági kapcsoló, amely megakadályozza a véletlen szerkesztéseket.
2. **Egyéni rácsfelosztás (`F2` / Tartás)**: Nyomja meg és tartsa lenyomva a rácsméret gombot, vagy válassza ki, és nyomja meg a **`F2`** gombot, hogy újraprogramozza egy egyéni aszimmetrikus felosztással (például `2x3`, `1x4`).
3. **Geometria arány**: Erő **16:9** vagy **4:3** rácsgeometria.
4. **Videóillesztés és visszaállítás nézetablakok**: Beépített `Stretch` / `Fit` / `Fill` választó és **Nézetablak visszaállítása** gomb.
5. **Elrendezésenkénti dekódolási mód**: Váltson az aktív elrendezés között az *Alapértelmezett*, *GPU* és *CPU* között.
6. **Rácszár és cellaműveletek**: Szinkronizált rácszár kapcsoló, **Kiemelt cellák egyesítése** és **Kijelölt cella felosztása**.

### Elrendezési csoportok, összecsukható dokkolódobozok és húzással történő rendelés
Az újratervezett **Layout Groups** szerkesztő kétoszlopos elrendezést tartalmaz **élő felső sáv előnézettel**, fogd és vidd sorrendet, elválasztókat és áttekinthető **Rejtett / Csak csoport / On bar** kapcsolót.

#### Csoportok létrehozása, átnevezése és törlése
1. Nyissa meg a Beállításokat (**{ICON:options}**), és válassza az **Elrendezéscsoportok** lehetőséget (az **Előbeállítások** alatt).
2. Írjon be egy nevet az **Új csoportnév...** mezőbe, és kattintson a **Csoport létrehozása** lehetőségre (vagy nyomja meg az **Enter** billentyűt).
3. Kattintson a csoportnév mezőre az átnevezéshez, és erősítse meg az **Enter** billentyűvel.
4. A kuka ikon csak a csoportot törli (az elrendezések érintetlenek maradnak). A **Csoport feloldása** az összes csoportot egyszerre eltávolítja.

#### Elrendezések hozzárendelése és "Megjelenítés csoportosítatlanként is"
* Bármely elrendezés (**Egyéni**, **NVR-nézet** vagy **NVR-rács**) egy vagy több csoporthoz tartozhat.
* Ha engedélyezi a **Megjelenítés csoportosítatlanként is** beállítást, akkor a csoporttagságon kívül egy független gomb is megmarad az adott elrendezéshez a felső sávon.

#### Összecsukott gomb vs. kibontott doboz
* **Összecsukva**: Megfelel egy szabványos nézetgomb magasságának, és a csoport nevét nagybetűvel jeleníti meg (plusz az aktív nézet neve alatta, ha egy tagnézet aktív).
* **Kibontva**: Simán animál egy szegélyezett tárolóba egy gombostű ikonnal, összecsukó nyíllal (`▾`) és gombokkal az összes hozzárendelt nézethez.

#### Rögzítés és „Alapértelmezés szerint összecsukva” ({ICON:pin})
* **Függőlegesen rögzítve (ki)**: A kézi összecsukásig kibontva marad.
* **Alapértelmezés szerint összecsukva (bekapcsolva)**: Automatikusan összecsukódik, ha kívülre kattint, elmozdul a felső sávról, elrejti a felső sávot, vagy kibont egy másik automatikusan összecsukható csoportot.

#### Fogd és vidd rendezési és sortörés-elválasztók (`↵`)
* Húzza vízszintesen a csempéket a **Felső sáv sorrendjében** a csoportosítatlan nézetek, csoportok és elválasztók rendezéséhez.
* Kattintson az **Elválasztó hozzáadása** lehetőségre egy `↵ New line` jelölő beszúrásához (felosztja a sorokat, ha a szomszédos csoportokat kibontja).
* Minden változás élőben szinkronizálódik a fő és a kiegészítő ablakok között, a videofolyamok megszakítása nélkül.

---

## 6. Rendszerstatisztikai panel (Rendszerstatisztikák)

Az Élő nézet bal széléből kicsúsztatva figyelheti a számítógép állapotát és az alkalmazásterhelést:
* **Kétvonalas diagramok (Total System vs. KVision)**:
  * **CPU**: A rendszer teljes CPU-használata a KVision saját processzorhasználata mellett.
  * **GPU / VRAM**: Grafikus kártya magterhelése és VRAM-használat (teljes rendszer vs. KVision), plusz aktív GPU-nyílások. Támogatja a dedikált GPU-kat (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) és **integrált GPU-kat** (Intel `i915`/`xe`, AMD APU, Windows megosztott GPU-memória).
  * **RAM**: A `kvision` és a gyermekfolyamatok memóriahasználata.
  * **Hálózat**: A tényleges bejövő bitsebesség az összes aktív élő, archiválási és letöltési munkamenetben.
* **Többszálú (`StatsWorker`)**: Az adatgyűjtés egy dedikált szálon fut, hogy elkerülje a videókockák kiesését.
* **Pin Toggle**: Kattintson a **Nyitva tartás** (tűs ikon) lehetőségre a kibontott panel zárolásához.

---

## 7. Playback Archive Player

Nyissa meg a lejátszás/archiválás ikonjával bármely kamerán vagy felvevőn, hogy megtekinthesse a szinkronizált Hikvision-felvételeket több csatornán.

### Idővonal és vezérlők:
* **Konfigurálható visszatekerés eltolása**: Az archív lejátszás megnyitása az Élő nézetből a *Beállítások → Lejátszás* (`playbackOffsetSeconds`) menüpontban konfigurált eltolás szerint ugrik vissza.
* **Konfigurálható alapértelmezett idővonal hossz**: Állítsa be az alapértelmezett látható idővonal időtartamot (`playbackTimelineHours`) a *Beállítások → Lejátszás* menüpontban.
* **Nagy rácsok szüneteltetése az archívumban**: Engedélyezze a `pauseLargeGridsOnArchive` funkciót (kamera küszöbértékkel), hogy szüneteltesse a nehéz élő rácsokat az archív felvételek megtekintése közben.
* **Navigáció és nagyítás**: Húzza az idővonalat balra/jobbra az egérrel, és finoman nagyítson a görgővel.
* **Gyors zoom billentyűparancsok**: Kerek **1h**, **8h** és **24h** gombok, valamint a **Közép (szálkereszt)** ikon.
* **Dátumnavigáció**: **<** (previous day), **>** (másnap), **Naptár**, **Frissítés** (törli a gyorsítótárat és újra lekérdezi) és **Ma**.
* **Sebesség és videomagnó ugrások**: **1x**, **2x**, **4x** lejátszási sebességek és **15**, **45**, **60** másodperces ugrásgombok.
* **Elérhetőségi sávok és automatikus követés**: A színes sávok a lemezen rögzített szegmenseket mutatják. A piros lejátszófejet folyamatosan követi, és automatikusan középre állítja, amikor kilép a nézetből (kézi húzás közben szünetel).

### Archívum Kamera oldalsáv
Felsorolja az összes aktív (nem letiltott) csatornát a konfigurált rögzítők között:
* **Hozzáadás és csere (Drag & Drop vagy Click)**: Kattintson egy csatornára (vagy annak **+** gombra), vagy húzza bármelyik játékoshelyre anélkül, hogy megszakítaná a futó játékosokat. Húzza a játékosokat a helyek között, hogy felcserélje őket.
* **Kontextus menü**: Kattintson jobb gombbal egy nyílásra a fő/al adatfolyam közötti váltáshoz vagy a lejátszó bezárásához.

---

## 8. Felvételek letöltése (letöltő)

Exportálja a kiválasztott felvételi tartományokat közvetlenül MP4-be a Playback Archive ablakból:
1. Kattintson a kamera letöltési ikonjára (lefelé mutató nyíl).
2. Válassza ki a kezdési és befejezési időtartományt.
3. Válassza ki a cél útvonalát.
4. Kattintson a **Letöltés** gombra.

### Speciális letöltési funkciók:
* **Szekvenciális szegmensletöltés (1 GB-os részek)**: A nagy tartományokat automatikusan ~1 GB-os szegmensekre bontja, és szekvenciálisan letölti/újrakeverzi őket ideiglenes `.pspart` fájlokon keresztül `.mp4`-be.
* **On-the-fly Decryption (Stream Encryption BETA)**: A konfigurált `streamKey`-val rendelkező felvevők automatikusan visszafejtik és kiadják a lejátszható `.mp4` fájlokat.
* **Egyéni ideiglenes letöltési mappa (`Default` / `Custom`)**: Válasszon egy dedikált könyvtárat az ideiglenes `.pspart` fájlokhoz a *Beállítások → Mentés* menüpontban – ideális USB-meghajtókhoz, NAS-megosztásokhoz vagy felhőszinkronizált mappákhoz.
* **Általános előrehaladás vizualizáció**: Megjeleníti az aktuális rész előrehaladását és a teljes százalékos arányt az összes szegmensben.
* **Fájlnév IP-tisztítása**: Automatikusan eltávolítja a felvevő IP-címeit a video- és pillanatfelvételek fájlneveiről (pl. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Speciális beállítások és testreszabás a Beállítások ablakban

Az Opciók oldalsáv áttekinthető főlapokra és allapokra van rendezve (*Nézetablak részletei* és *Elrendezés és rácseszközök* kontextus szerint nyílnak meg jobb gombbal vagy a hamburger menüvel):

### 1. Felvevők (szerver ikon)
Teljes Hikvision NVR/DVR kapcsolatkezelő, beleértve az SDK/HTTP/RTSP portokat, a Stream Key, a PTZ kapcsolót, az elrendezés visszaállítását és a kamerakezelést inaktív csatornaváltással (lásd 3. szakasz).

### 2. Előbeállítások / Nézetek (csillag ikon)
Hozzon létre mentett rácselrendezéseket, rendezze át **húzással**, kapcsolja át a felső sáv láthatóságát, válasszon egy **jelvény színét**, és írja felül a **Video dekódolást (`Default` / `GPU` / `CPU`)** elrendezésenként.

#### 2a. Elrendezési csoportok (az Előbeállítások alatt)
Kétoszlopos szerkesztő élő felső sáv előnézettel: összecsukható keretes csoportok, **Alapértelmezés szerint összecsukva** / alapbeállítások, **Sortörés** (`↵`) elválasztók, *Rejtett / Csak csoport / A sávon* kapcsolók és fogd és vidd rendezés (lásd 5. szakasz).

### 3. Beállítások (fogaskerék ikon)
* **Általános**:
  * **Több alkalmazáspéldány futtatásának engedélyezése** (alapértelmezés szerint egypéldányos mód).
  * **Segédablak korlát** (`0–3`).
  * **Ne felejtse el az ablakok pozícióit, a monitorokat és a nyitott ablakokat az újraindítás után** (`rememberWindowPlacement`).
  * **Emlékezzen a betöltött nézetre a segédablakokban az újraindítás után** (`rememberAuxiliaryLayouts`).
  * **Ablakok alaphelyzetbe állítása** – az élő közvetítések megszakítása nélkül visszahelyezi a főablakot és az összes nyitott kiegészítő ablakot az elsődleges monitorra.
  * **Teljes diagnosztikai naplók létrehozása** (`kvision_diagnostic.log`) – élőben is átkapcsolható újraindítás nélkül a WebUI-ról.
  * **Frissítések automatikus keresése** (12 óránként), **A frissítések lüktető fényének némítása** és **Egyéni frissítési csatorna** (`updateChannel`).
* **Kameraállomás**:
  * **A számítógép alvó állapotának megakadályozása, amíg a KVision nyitva van** (alapértelmezés szerint engedélyezve van).
  * **Megakadályozza a képernyő elsötétülését és a képernyővédőt, amíg a KVision nyitva van** (alapértelmezés szerint engedélyezve van; Linuxon automatikusan újra beszerzi a D-Bus-gátlókat, ha az asztali szolgáltatások későn indulnak vagy újraindulnak).
  * **A KVision indítása teljes képernyős bejelentkezéskor** (Linux XDG automatikus indítása Flatpakon kívül; Windows `HKCU\...\Run` rendszerleíró kulcs; alapértelmezés szerint le van tiltva).
* **Hang**:
  * **A hang teljes letiltása**.
  * **A kamera teljes képernyőre állítása nem szünteti meg a némítást**.
* **NVR állapotfigyelés (`NvrMonitoring`)**:
  * Egyéni kapcsolók az offline/bejelentkezési hibák, a CPU túlterhelés (>85%), a rögzítő hardverhibái, a HDD-hibák, a formázatlan meghajtók és a hurok felülírás nélküli teljes meghajtók esetén.
* **Lejátszás**:
  * Alapértelmezett visszatekerési eltolás (`playbackOffsetSeconds`), alapértelmezett idővonal-tartomány (`playbackTimelineHours`) és **Az élő nézet szüneteltetése nagy rácsokon, ha az archívum nyitva van** (`pauseLargeGridsOnArchive` + küszöb).
* **Mentés**:
  * A pillanatképek alapértelmezett elérési útja, az alapértelmezett felvételi útvonal és az **Ideiglenes letöltési mappa (`Default` / `Custom`)** a `.pspart` fájlokhoz.
* **Rendszermédia-konfiguráció (FFmpeg)**:
  * Globális alapértelmezett FFmpeg-beállítások az új kamerákhoz (ajánlott: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) és az **Az összes kamera frissítése** gomb.
  * > [!TIPP]
  * > Régebbi konfigurációkon módosítsa a `-analyzeduration 0`-ot `-analyzeduration 100000`-ra (0,1 s), hogy a hangsáv nélküli kamerák ne akadjanak el az FFmpeg 5 másodperces időtúllépése miatt.
  * A `-fflags nobuffer` csökkenti a várakozási időt, de akadozhat az instabil hivatkozásokon; A `-flags low_delay` felgyorsítja a renderelést, de gyors mozgás közben elkenheti a B-kockás adatfolyamokat.
  * Jelölje be a **"Globális FFmpeg-beállítások figyelmen kívül hagyása"** jelölőnégyzetet az egyes Nézetablakok beállításai párbeszédpanelen, hogy kizárja az adott csempét a tömeges frissítésekből.
* **Nyelv**: A rendszer alapértelmezése plusz **22 további nyelv** (összesen 23 nyelv).

#### 3a. Felhasználói felület (a Beállítások alatt)
* **Kontextus menü beállításai (9 váltás)**: Jobb kattintás menü engedélyezése, Nézetablakok felcserélésének engedélyezése, *Kamera eltávolítása*, *Átnevezés* engedélyezése, Nézetablakok beállításainak módosításának engedélyezése, *Streamválasztás* engedélyezése, Nézetablakok képarányának módosításának engedélyezése (*Videó illesztése*), Nézetablakok egyesítésének és felosztásának engedélyezése és *Kamera hozzáadása* engedélyezése.
* **Videóillesztés**: Globális `Stretch` / `Fit` / `Fill` mód és **Nézetablak visszaállítása** gomb.
* **Nézetablak-fedvények**: Csatorna állapota (bal felső sarokban), kamerainformációk (bal alsó sarokban), **dekódolási részletek a jelvényben**, vezérlőikonok csak az egeret mozgatva, információs mezők csak lebegtetéskor, **nézetablak jelvényének betűmérete (`viewportBadgeFontSize`)** és **művelet- és hangerősáv háttérátlátszósága (`0%–100%`)**
* **Felső sáv és ablak viselkedése**: A felső sáv megjelenítése alapértelmezés szerint, **lebegtetési indítási magasság (px)**, **elrejtési késleltetés (ms)**, **felső sáv háttérátlátszósága (`0%–100%`)**, egérkurzor elrejtése teljes képernyőn, és **a nézetablak zoom-animációjának letiltása**.

#### 3b. Dekódolás és minőség (a Beállítások alatt)
A hardveres gyorsítás **szigorúan kötelező** – a KVision alapértelmezés szerint a CPU dekódolást használja:
* **Videodekódolás (GPU/CPU)**:
  * Globális mód: `CPU` (alapértelmezett) vagy `Auto (GPU)`.
  * Automatikus elrendezésű kameraküszöb (`maxGpuStreams`) és megosztott egyidejű **GPU-helykorlát (`1–64`, `maxGpuSlots`)** az összes ablakban (az élő változások zökkenőmentesen újraegyensúlyozódnak 300 ms után).
  * **Teljes képernyős prioritás** és automatikus **VRAM / RAM biztonsági őr** (NVML, Linux DRM sysfs, Windows DXGI) 30 másodperces illesztőprogram-megszakítóval és `VRAM limit` állapotjelzővel.
  * **A GPU-dekódolás engedélyezése a segédablakokban** és **A dekódolás részleteinek megjelenítése a nézetablakban**.
  * Elrendezésenkénti felülírások (*Alapértelmezett / GPU / CPU*).
* **Teljesítményprofil (gyenge hardver)** (CPU/GPU dekódolástól független):
  * **Normál (Teljes)**: Natív felbontás, sima skálázás, korlátlan FPS (alapértelmezett).
  * **Eco (Smooth)**: Konfigurálható rács FPS-sapka (`5 / 8 / 10 / 12 / 15`), B-kockák kihagyása, a `960 px`-nél szélesebb adatfolyamok intelligens leskálázása `640 px`-ra (a normál alfolyamok érintetlenül hagyása), valamint letiltott rácssimítás.
  * **Ultra-Eco (kulcskockák)**: Kulcskockák csak 4-nél több kamerát tartalmazó rácsokon.
  * Teljes natív minőség és FPS automatikusan visszaáll teljes képernyőn, 1:1 módban és gyors lejátszásban.
* **A videó dekódolásának és megjelenítésének szüneteltetése, ha az ablak minimálisra van állítva**: ablakonkénti szünet a Windows, X11 és Wayland/KWin rendszeren, miközben életben tartja az RTSP kapcsolatokat.
* **Global Camera Stream**: Váltson az összes *Automatikus* kamerára globálisan a `Auto`, `Main stream` és `Sub-stream` között (a manuálisan rögzített kamerák megtartják a választásukat).

#### 3c. Távirányító – LAN WebUI (a Beállítások alatt)
Beépített helyi hálózati webes vezérlőpult (**alapértelmezés szerint letiltva**):
* **Protokoll és biztonság**: Alapértelmezés szerint **HTTPS (TLS 1.2+)** automatikusan generált önaláírt tanúsítvánnyal (vagy egyéni `.crt`/`.key`), HTTP Digest hitelesítéssel, konfigurálható munkaállomásnévvel és porttal (alapértelmezett `8787`).
* **WebUI képességek**:
  * Ablakonkénti vezérlők a fő és az egyes segédablakokhoz (elrendezés kapcsoló, teljes képernyő, segédablakok nyitása/zárása, 3 másodperces **A monitorok azonosítása** átfedés, elhelyezés/nézet állandóság kapcsolók, ablakpozíciók visszaállítása).
  * **Élő rács előnézet**: Támogatja a `9×9`-t (81 kamera), az igény szerinti pillanatfelvételeket a képarány és a `Video fit` megőrzésével, valamint a **jelvények elrejtése** kapcsolót.
  * Távoli GPU/CPU, slot-korlátok, teljesítményprofil, jelvény betűmérete, átfedés és helyi menü vezérlői.
  * Valós idejű, kétsoros statisztikai diagramok (CPU/GPU/VRAM/RAM/hálózat).
  * **NVR állapot modális** (hiba részletei, felvevőnkénti némítás, *Ellenőrizze most*).
  * **Backup Manager (`ConfigBackup`) & Export/Import**: Felfedezi a `backups/`-et és `KVision.conf.bak`-et, új biztonsági mentéseket hoz létre (`0600`), támogatja a helyi gazdagépoldali visszaállítást és importálást **kötelező biztonsági mentéssel** és **kettős megerősítéssel**. A letöltésekhez **HTTPS** szükséges, és **nincs jelszó** (a WebUI jelszavak/kivonatok, NVR jelszavak, `streamKey` és RTSP URL hitelesítő adatok) vagy **teljes** (biztonsági figyelmeztetés után).
  * Élő **Diagnosztikai naplózás kapcsolója** és naplóletöltés, csak olvasható **Audit Log Viewer**, frissítések ellenőrzése és távoli újraindítás.
* **IP-hozzáférés vezérlése (csak asztali számítógép/CLI, Alapértelmezett tiltás)**: Alapértelmezés szerint engedélyezi a privát LAN-hálózatokat (RFC 1918) és a helyi gazdagépet. Támogatja az egyedi IP-címeket, CIDR-alhálózatokat és IPv4-tartományokat (a tiltólista mindig felülbírálja az engedélyezési listát), az élő IP-tesztelőt, a nyilvános/helyettesítő figyelmeztetéseket és a közelmúltban blokkolt IP-címeket egy kattintással *+ Engedélyezés*.
* **30 napos ellenőrzési napló (`remote_audit.jsonl`)**: A bejelentkezések, kizárások, blokkolt IP-címek, szerveresemények és WebUI-műveletek állandó, csak tulajdonosok általi naplója kategóriaszűréssel (*Összes / Bejelentkezés / Műveletek / Letiltva*) és kereséssel. A megőrzés (alapértelmezett `30` nap, tartomány `1–3650`) szándékosan csak `KVision.conf`-on vagy CLI-n keresztül szerkeszthető.

### 4. Importálás/exportálás (Biztonsági mentés ikon)
A teljes konfigurációk (`KVision.conf` / `KVision.ini`) átvitele Linux és Windows között automatikus elérési út-tisztítással, nem kompatibilis mappa/TLS-tanúsítvány-útvonal-tisztítással, biztonsági mentéssel az importálás előtt és az aktív konfigurációs fájl elérési útjával.

### 5. Változásnapló (Dokumentum/Óra ikon)
A KVision verziók interaktív kiadástörténete, új szolgáltatások és hibajavítások.

### 6. Névjegy (Információs ikon)
Verzióinformációk, szerzői források, eredeti `cctv-viewer` forrás, GitHub/támogatási hivatkozások, valamint a `tools/` alatt található hasznos tárolószkriptekre mutató linkek.

---

## 10. Billentyűparancsok és egérvezérlők

### Billentyűparancsok:
| Billentyű/parancsikon | Akció |
|---|---|
| **F** / **F11** | Teljes képernyős mód váltása. |
| **M** | Hang némítása / némítás feloldása (aktív kamera hanggal). |
| **Tér** | Lejátszás / Szünet a Playback Archive ablakban. |
| **Alt + 1** - **Alt + 9** | Váltson az 1–9. előre beállított/elrendezési indexre. |
| **Alt + balra nyíl** | Váltás az előző beállításra/elrendezésre. |
| **Alt + jobbra nyíl** | Váltás a következő előre beállított/elrendezésre. |
| **Nyíl billentyűk (fel/le/balra/jobbra)** | Navigáljon az aktív kiválasztásban a kameranézeti ablakok között. |
| **Shift + nyílbillentyűk** | Válasszon ki több szomszédos nézetablakot (például cellaegyesítéshez). |
| **Ctrl + F** / **Ctrl + S** | Nyissa meg / kapcsolja be a Kamerakeresést. |
| **Ctrl + N** | Nyisson meg egy új segédablakot. |
| **Ctrl + Q** | Lépjen ki a KVision-ból (megerősítő üzenettel). |
| **F2** | Szerkessze az egyéni rácsfelosztást a *Layout & Grid Tools* alkalmazásban. |
| **+** / **-** | Optikai nagyítás/kicsinyítés (PTZ-képes Hikvision kamerák). |
| **Nyílbillentyűk** (teljes képernyő / 1x1 / PTZ pad nyitva) | Pásztázás/döntés PTZ-képes Hikvision kamerák kézben tartva; engedje el, hogy megálljon. |
| **Shift** (húzósátor) | 16:9 képarány rögzítése interaktív zoom közben. |
| **Esc** | Lépjen ki a teljes képernyős módból / zárja be az aktív párbeszédpaneleket, zárja be a PTZ padot, az *Opciók/Beállítások*, a *Rögzítőkamerák* vagy a *Elrendezés és rácseszközök* lehetőséget. |

### Egér interakció:
* **Bal egérgomb**:
  * **Kattintson duplán** egy kameracsempére a teljes képernyős megjelenítéshez; kattintson ismét duplán a rács visszaállításához.
  * A zökkenőmentes navigáció érdekében húzza az idővonalat a Lejátszási archívumban.
* **Középső egérgomb (kerék kattintás és húzás)**:
  * Pásztázzon digitálisan nagyított videó (élő, archív és minilejátszó).
* **Jobb egérgomb (helyi menü)**:
  * Megnyitja a rákattintott csempével kapcsolatos gyors műveleteket (eltávolítás, átnevezés, kamera hozzáadása, fő/aladatfolyam kiválasztása, képarány, összevonás/felosztás, nézetablak beállításai).
* **Egér görgető kereke**:
  * Nagyítsa ki az idővonalat a Playback Archívumban.

---

## 11. Pillanatképek készítése és az útvonal konfigurálása

Rögzítsen kiváló minőségű pillanatfelvételeket bármely nézetből az Élő nézetben vagy a Playback Archívumban.

### Pillanatfelvételek készítése:
1. Kattintson a kameraikon fedvényére bármely nézetablak jobb alsó sarkában.
2. A keret JPEG formátumban kerül mentésre (98-as minőség – gyakorlatilag veszteségmentes).
3. A kamera ikonja narancssárgán (`#ff7a00`) villog 1 másodpercig a megerősítéshez.
4. **Teljes felbontás**: Az archív pillanatképek az adatfolyam teljes natív dekóderfelbontásával készülnek, függetlenül a csempe méretétől vagy a kijelző méretétől.

### Útvonal konfigurációk mentése:
1. Nyissa meg a **Beállítások** (fogaskerék ikon).
2. A **Mentés** alatt állítsa be:
   * **Alapértelmezett pillanatképek elérési útja**: Pillanatképek mappa (alapértelmezett az OS Pictures mappa, pl. `Pictures/CCTV`).
   * **Alapértelmezett felvételi útvonal**: A letöltött MP4 klipek mappa (alapértelmezett az OS Videók mappa, pl. `Videos/CCTV`).
   * **Ideiglenes letöltési mappa (`Default` / `Custom`)**: MP4 exportálás során létrehozott ideiglenes `.pspart` fájlok mappa.
3. A `...` gombra kattintva megnyílik a natív operációs rendszer mappaválasztója.
4. **Böngészőgomb viselkedése**: A beállított útvonalon nyílik meg, ha létezik; ellenkező esetben visszakerül a saját könyvtárába.

### Felhasználói felület beállításai (UI):
1. Lépjen a **Beállítások → Felhasználói felület** menüpontra.
2. A csempefedvények és olvashatóság testreszabása:
   * **Csatorna állapotának megjelenítése a bal felső sarokban** (alapértelmezett engedélyezve).
   * **A kamera adatainak megjelenítése a bal alsó sarokban** (alapértelmezett engedélyezve).
   * **A dekódolás részleteinek megjelenítése a nézetablakban** (alapértelmezett kikapcsolva) – a GPU/CPU illesztőprogramot és a becsült VRAM-ot mutatja.
   * **A vezérlőikonok csak lebegtetéskor jelennek meg** (alapértelmezett engedélyezve).
   * **Az információs mezők csak lebegtetéskor jelennek meg** (alapértelmezett kikapcsolva).
   * **A nézetablak jelvényének betűmérete** és a **Művelet- és hangerősáv háttérátlátszósága** (`0%–100%`).

---

## 12. Fej nélküli CLI távirányító és verzióellenőrzés (SSH / konzol)

A KVision tartalmaz egy fej nélküli konzol módot, amely **asztali megjelenítőszerver nélkül fut (`DISPLAY` / Wayland)**, így ideális a kamera munkaállomások SSH-n keresztüli kezelésére. Egy felhasználói hatókörű helyi IPC socketen (`kvision-ctl-<hash>`) keresztül kommunikál a futó asztali példányokkal – Linuxon a `libPlayCtrl.so` lustán van betöltve, így az stdout és a `--json` kimenet nem tartalmaz `XOpenDisplay` zajt.

### Alapvető parancsok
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

### Általános lehetőségek

* `-c, --config <path>` — egyéni `KVision.conf` / `KVision.ini` fájl célzása.
* `--demo` — cél egy elszigetelt `--demo` módú példány.
* `--json` — géppel olvasható JSON kimenet (tisztán működik a `jq`-el).
* `--require-running` — kilépés hibával, ha nem fut egyező KVision példány.
* `-u, --user <name>` — HTTP Digest felhasználónév.
* `--password-prompt` / `--password-stdin` — írja be biztonságosan a jelszót anélkül, hogy a shell előzményeiben vagy a `ps`-ban maradna (legalább 8 karakter).
* `-p, --port <1024-65535>` — WebUI figyelő port (alapértelmezett `8787`).
* `--https` / `--http` – kiszolgálás TLS 1.2+ (alapértelmezett) vagy egyszerű HTTP-n keresztül.
* `--cert <path>` / `--key <path>` / `--regen-cert` — egyéni PEM-tanúsítvány-/kulcsfájlok használata, vagy az automatikusan aláírt tanúsítvány újbóli létrehozása.
* `--station-name <name>` — a WebUI fejlécében látható egyéni munkaállomásnév.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — az RFC 1918 LAN és a localhost hozzáférés közötti váltás.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4-tartomány engedélyezési listája és tiltólistája (a tiltólista mindig felülírja az engedélyezési listát).
* `--audit-retention <days>` — auditnapló megőrzési időszak (`1–3650` nap).

### Offline tartalék és biztonsági megjegyzések

* **Amikor a KVision nem fut**, a `kvision remote enable|config|disable` minden bemenetet érvényesít, és offline módban elmenti a `KVision.conf`-be (beleértve a Digest `passwordHash`-et is), így a következő indításkor automatikusan érvényesül. Adja meg a `--require-running` parancsot az automatizálási szkriptekben, hogy élő példányt igényeljen.
* **Amikor a KVision fut**, a frissítések azonnal érvénybe lépnek, és élőben szinkronizálódnak a *Beállítások → Távirányító* menüponttal, ha a Beállítások ablak nyitva van.
* **Felhasználói tulajdon**: A helyi IPC socket ugyanazon operációs rendszer felhasználóra korlátozódik, amely a KVisiont futtatja az asztalon. Ha SSH-n keresztül csatlakozik `root`-ként, futtassa a `sudo -u <desktop-user> kvision remote ...`-t.
* Ugyanúgy működik a csomagolt binárisokkal és a `.AppImage` fájlokkal (használja a `.AppImage` teljes elérési útját, ha az nincs a `$PATH`-ban).
