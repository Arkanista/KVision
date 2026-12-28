# Používateľská príručka pre KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Podpora KVision:** Ak považujete tento softvér za užitočný a radi ho používate, môžete podporiť jeho vývoj tým, že si [kúpite kávu](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Tento návod na použitie bol automaticky preložený a naformátovaný s pomocou umelej inteligencie (AI).

**KVision** je pokročilá desktopová aplikácia triedy VMS (Video Management System) určená na súčasné sledovanie živých video streamov (RTSP/ONVIF) a integráciu s rekordérmi Hikvision NVR/DVR (v režime Live aj v režime archívu prehrávania).

Program bol optimalizovaný pre stabilitu, plynulú prevádzku (60 FPS) a minimálnu spotrebu systémových zdrojov.

---

## Obsah
1. [Popis akcií tlačidiel](#1-description-of-button-actions)
2. [Inštalácia a spustenie](#2-installation-and-launching)
3. [Správa rekordérov NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Živé zobrazenie a prekrytie oblasti zobrazenia](#4-live-view-and-viewport-overlays)
5. [Rozloženia obrazovky, predvoľby a panel s nástrojmi](#5-screen-layouts-presets-and-toolbar)
6. [Panel systémových štatistík (Systémové štatistiky)](#6-system-statistics-panel-system-stats)
7. [Playback Archive Player](#7-playback-archive-player)
8. [Sťahovanie nahrávok (sťahovanie)](#8-downloading-recordings-downloader)
9. [Rozšírené nastavenia a prispôsobenie v okne Možnosti](#9-advanced-settings-and-customization-in-options-window)
10. [Klávesové skratky a ovládanie myšou](#10-keyboard-shortcuts-and-mouse-controls)
11. [Snímanie snímok a konfigurácia cesty](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI Remote Control & Version Inspection (SSH / Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Popis akcií tlačidiel

Táto časť popisuje význam všetkých ikon a tlačidiel používaných v aplikácii.

### Horná lišta nástrojov
* {ICON:quit} **Zatvoriť okno**: Výzva na potvrdenie a ukončenie aplikácie.
* {ICON:pin} **Pin Bar**: Uzamyká rozbalenú hornú lištu alebo umožňuje jej automatické skrytie, keď ukazovateľ opustí.
* {ICON:fullscreen} **Celá obrazovka**: Prepína režim celej obrazovky pre aktívne okno.
* {ICON:minimize} **Minimalizovať**: Minimalizuje okno na systémový panel úloh.
* {ICON:options} **Možnosti**: Otvára alebo zatvára bočný panel so záznamníkmi, rozloženiami, nastaveniami a nástrojmi.
* {ICON:new_window} **Nové okno**: Otvorí nezávislé pomocné okno na sledovanie kamier na viacerých monitoroch.
* {ICON:search} **Vyhľadávanie kamery (`Ctrl+F` / `Ctrl+S`)**: Otvorí rýchle vyhľadávanie kamery podľa názvu alebo adresy IP vo všetkých rekordéroch a usporiadaniach.
* {ICON:nvr_status} **Zdravotný stav NVR**: Zelený (OK) alebo pulzujúci červený (chyba) indikátor monitorovania – kliknutím otvorte `NvrStatusDialog`.
* {ICON:archive} **Archív**: Otvorí okno archívu prehrávania.
* {ICON:instructions} **Manuál**: Otvorí okno tohto návodu na použitie.
* {ICON:stats} **Štatistika**: Prepína ľavý panel monitorovania systému (CPU, RAM, GPU, VRAM, sieť).
* {ICON:lock} **Uzamknúť mriežku**: Zabraňuje náhodnej úprave alebo zmene veľkosti mriežky fotoaparátu.
* {ICON:hamburger} **Viac možností**: Otvorí pokročilé nástroje rozloženia a mriežky (pomer strán, dekódovanie, asymetrické zlučovanie buniek).

### Prekrytia výrezov (fotoaparáty)
* {ICON:snapshot} **Snímka**: Zachytí snímku JPEG v plnom rozlíšení priamo z dekodéra.
* {ICON:play} **Archív kamery**: Otvorí prehrávanie archívu pre túto kameru s nakonfigurovaným posunom dozadu.
* {ICON:quick_play} **Rýchle prehrávanie (miniprehrávač)**: Prehrá posledných 30 minút priamo na dlaždici fotoaparátu bez opustenia živého náhľadu alebo otvorenia celého okna archívu.
* {ICON:grid_1x1} **Režim 1:1**: Zobrazuje video v natívnom rozlíšení pixelov bez roztiahnutia.
* {ICON:zoom_in} **Priblížiť**: Umožňuje interaktívne priblíženie. Podržaním `Shift` počas ťahania uzamknete pomer strán 16:9. Podržaním a potiahnutím stredného tlačidla myši posúvajte zväčšené zobrazenie.
* {ICON:zoom_out} **Resetovať priblíženie**: Ukončenie digitálneho priblíženia a obnovenie celej snímky fotoaparátu.
* {ICON:ptz} **Ovládanie PTZ**: Otvára na obrazovke 8-smerový D-pad, volič rýchlosti (`1–7`), optický zoom (`+` / `−`), rukoväť a tlačidlo zatvorenia (`×`) pre kamery Hikvision s podporou PTZ.
* {ICON:speaker_unmute} **Stlmiť zvuk**: Označuje aktívny zvuk; kliknutím stlmíte.
* {ICON:speaker_mute} **Zapnúť zvuk**: Označuje stlmený zvuk; kliknutím zapnete zvuk.

### Okno archívu prehrávania

**Horná lišta:**
* {ICON:close} **Zatvoriť**: Zatvorí okno archívu prehrávania.
* {ICON:pin} **Pin Bar**: Uzamyká rozbalenú hornú lištu alebo umožňuje automatické skrytie.
* {ICON:fullscreen} **Celá obrazovka**: Prepína režim celej obrazovky.
* {ICON:sidebar} **Zobraziť/skryť bočný panel**: Prepína bočný panel zoznamu fotoaparátov a rekordérov.
* {ICON:timeline_show} / {ICON:timeline_hide} **Zobraziť/skryť časovú os**: Prepína spodnú časovú os a ovládacie prvky navigácie.
* {ICON:video_folder} **Priečinok s videami**: Otvorí systémový priečinok obsahujúci stiahnuté klipy MP4.
* {ICON:photo_folder} **Zložka Snapshots**: Otvorí systémový priečinok obsahujúci uložené snímky.
* Mriežkové tlačidlá `1x1`, `1x2`, `2x1`, `2x2`: Prepínanie simultánneho prehrávania medzi 1, 2 (horizontálne/vertikálne) alebo 4 kamerami.

**Spodný panel a časová os:**
* {ICON:prev_day} **Predchádzajúci deň**: Preskočí na záznamy z predchádzajúceho dňa.
* {ICON:calendar_select} **Výber dátumu (Kalendár)**: Otvorí interaktívny kalendár na výber dátumu.
* {ICON:next_day} **Next Day**: Preskočí na nahrávky nasledujúceho dňa.
* {ICON:today} **Dnes**: Skočí priamo späť na dnešné nahrávky.
* {ICON:refresh_recordings} **Obnoviť nahrávky**: Vymaže vyrovnávaciu pamäť a znova sa spýta rekordéra na dostupné segmenty.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Priblíženie na časovej osi**: Nastaví viditeľné rozpätie časovej osi na 1 hodinu, 8 hodín alebo 24 hodín.
* {ICON:timeline_center} **Centrovať časovú os**: Vycentruje zobrazenie časovej osi aktuálnej prehrávacej hlavy.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Rýchlosť prehrávania**: Prepína medzi 1x, 2x a 4x rýchlosťou.
* {ICON:download} **Stiahnuť**: Otvorí nástroj na export záznamu na uloženie klipu na disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Skočiť späť**: Pretočí späť o 60, 45 alebo 15 sekúnd.
* {ICON:play} / {ICON:pause} **Prehrať / Pozastaviť**: Spustí alebo pozastaví prehrávanie archívu.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Preskočiť vpred**: Preskočí dopredu o 15, 45 alebo 60 sekúnd.

**Ďalšie diagnostické a ovládacie ikony:**
* {ICON:calendar} **Kalendár**: Akcie súvisiace s kalendárom.
* {ICON:clock} **Čas**: Časová navigácia a výber rozsahu.
* {ICON:zoom} **Mierka**: Približovanie zobrazení a časových osí.
* {ICON:timeline_toggle} **Prepínanie časovej osi**: Viditeľnosť a obnovenie časovej osi.
* {ICON:trash} **Odstrániť**: Bezpečne odstráni nakonfigurované rekordéry alebo rozloženia.
* {ICON:warning} **Upozornenie**: Dôležité systémové upozornenia a potvrdzovacie dialógové okná.

---

## 2. Inštalácia a spustenie

Vopred zostavené balíčky pre všetky podporované platformy sú zverejnené na [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Inštalátor:** Stiahnite si a spustite `KVision-windows-x64-setup.exe`.
* **Prenosné:** Rozbaľte `KVision-windows-x64.zip` do ľubovoľného priečinka a spustite `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Inštalácia z vopred zostaveného balíka:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Týmto sa nainštaluje aplikácia, spúšťač `.desktop` a knižnice Hikvision SDK pod `/usr/lib/kvision`.

### Debian / Ubuntu (vopred zostavený `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Vytvorte spustiteľný a spustite (podporované delta aktualizácie prostredníctvom sprievodného súboru `.zsync`):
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

### Budovanie zo zdroja (Linux)
Ak dávate prednosť ručnému zostavovaniu:

1. Nainštalujte závislosti zostavy a spustenia. V systéme Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurácia pomocou CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Kompilovať:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Inštalovať:
   ```bash
   sudo cmake --install build
   ```

### Budovanie na Ubuntu / Debiane (a derivátoch)

#### Možnosť A: Rýchly inštalačný skript (odporúča sa)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Možnosť B: Manuálne zostavenie krok za krokom
1. Povoľte úložisko `universe` (vyžaduje sa na Ubuntu 22.04 / 24.04 pre multimediálne balíky Qt5) a nainštalujte závislosti:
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
2. Nakonfigurujte a zostavte:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Inštalovať:
   ```bash
   sudo cmake --install build
   ```

### Spustenie a užitočné príznaky CLI
Spustite KVision z ponuky aplikácie alebo spustením:
```bash
kvision
```

Bežné príznaky pri spustení:
* `--full-screen` — okamžité spustenie v režime celej obrazovky (používa sa aj pri automatickom spustení prihlásenia).
* `-c, --config <path>` — použite vlastný konfiguračný súbor `KVision.conf` / `KVision.ini`.
* `--verbose` — tlač podrobných diagnostických protokolov do konzoly (`[PTZ]`, GPU, WebUI atď.).
* `--demo` — spustite izolovaný demo režim s virtuálnymi kamerami a simuláciou PTZ (nedotýka sa vašej skutočnej konfigurácie).
* `--auxiliary` — interný príznak používaný pri vytváraní pomocných okien s viacerými monitormi.

Bezhlavé príkazy CLI (`kvision version`, `kvision status`, `kvision remote ...`), ktoré sa spúšťajú bez zobrazovacieho servera, sú zdokumentované v [sekcii 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Riešenie problémov: Live View a videostreamy (Ubuntu / Debian)

#### Kamery sú rozpoznané, ale dlaždice zobrazujú čiernu obrazovku alebo výkričník
1. **Chýbajú doplnky QtMultimedia na Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Bez `libqt5multimedia5-plugins` nedokáže Qt Quick `VideoOutput` vykresliť dekódované snímky.

2. **Prenosový protokol RTSP (blokovaný UDP):**
   Väčšina smerovačov (najmä s NAT/presmerovaním portov) a mnoho rekordérov Hikvision blokuje pakety UDP. Otvorte **Recorders**, upravte záznamník a prepnite **RTSP Transport** z `Auto` alebo `UDP` na **`TCP`**.

3. **Vyžaduje sa úplná inštalácia (`sudo cmake --install build`):**
   Nespúšťajte KVision priamo z `build/` bez inštalácie. `sudo cmake --install build` skopíruje knižnice Hikvision SDK do `/usr/lib/x86_64-linux-gnu/kvision`, čo je potrebné na prehrávanie archívu.

4. **Otestujte stream RTSP mimo KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Ak `ffplay` hrá správne s `-rtsp_transport tcp`, zatiaľ čo KVision zobrazuje čiernu obrazovku, nainštalujte `libqt5multimedia5-plugins`.

5. **Otestujte lokálne pomocou vstavaného simulátora NVR:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Pridajte rekordér do KVision pomocou IP `127.0.0.1`, HTTP portu `17080`, RTSP portu `17554`, používateľa `admin`, hesla `12345` a transportujte `TCP`, potom kliknite na **Rozpoznať kamery** a uložte. Ak sa objavia testovacie grafy so živými hodinami, KVision funguje správne a problém spočíva v nastavení siete alebo fyzického NVR.

### Riešenie problémov so škálovaním displeja (KDE Plasma)

Od verzie 2.4.4 KVision automaticky detekuje a aplikuje zlomkové škálovanie pracovnej plochy (125 %, 145 %, 150 %) nakonfigurované v KDE Plasma.

#### Natívna podpora Wayland
Pre optimálne škálovanie a výkon pod Wayland nainštalujte `qt5-wayland` (Arch / Manjaro / CachyOS) alebo `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuálne prepísanie mierky
Ak chcete vynútiť konkrétny mierkový faktor (napr. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Správa rekordérov NVR/DVR

Ak chcete nakonfigurovať rekordér Hikvision:
1. Otvorte bočný panel možností a vyberte kartu **Rekordéry** (ikona servera).
2. Zadajte nastavenia pripojenia zariadenia:
   * **Adresa IP**: Sieťová adresa rekordéra.
   * **SDK Port**: Port Hikvision SDK (predvolené `8000`).
   * **Port HTTP/ISAPI**: Port HTTP/ISAPI na vyhľadávanie kamier a kontrolu schopnosti PTZ (predvolené `80`).
   * **RTSP Port**: Port na streamovanie videa RTSP (predvolené `554`).
   * **RTSP Transport**: `TCP`, `UDP` alebo `Auto` (odporúča sa `TCP`).
   * **Používateľské meno**: Používateľské meno rekordéra (napr. `admin`).
   * **Heslo**: Heslo rekordéra.
   * **Kľúč streamu (BETA, voliteľné)**: V prípade rekordérov s povoleným *Šifrovaním streamu* Hikvision zadajte overovací kód, v ktorom sa rozlišujú malé a veľké písmená (zahŕňa prepínač zobraziť/skryť). Umožňuje dešifrovanie AES-128 pre živé zobrazenie (cez SDK), prehrávanie archívov, miniatúry a dešifrované sťahovanie MP4 za behu. Pretože šifrované video sa dekóduje na CPU namiesto GPU, ponechajte toto pole prázdne pre nešifrované rekordéry.
   * **Zakázať prepínanie PTZ**: Skryje ovládacie prvky PTZ pre všetky kanály na tomto rekordéri (užitočné pre analógové DVR s pevnými kamerami).
3. Kliknite na **Pripojiť** (alebo **Uložiť**).
4. KVision automaticky rozpozná aktívne kamery (kanály) a pridá ich do zoznamu rekordérov.
5. **Farebne označené akcie a obnovenie rozloženia NVR**: Akčné tlačidlá záznamovej karty sú farebne odlíšené pre rýchle skenovanie. Ak bolo prednastavené rozloženie mriežky rekordéra vymazané, kliknutím na **Obnoviť rozloženie NVR** ho znova vytvorte (automaticky sa vypne, keď rozloženie už existuje, vrátane skrytých).
6. **Okno zoznamu kamier (`NvrCamerasWindow`)**: Kliknutím na ikonu monitora na karte záznamníka otvoríte dlaždicový zoznam kamier. Odtiaľto môžete:
   * **Generovať miniatúry**: Načítava snímky pozadia z vedľajších streamov, aby ste rýchlo rozpoznali kamery.
   * **Zakázať neaktívne kanály NVR/DVR**: Použite prepínače pre jednotlivé kanály alebo hromadné (*Vybrať/zrušiť výber všetkých*, *Zobraziť zakázané kanály*). Deaktivované kanály sú vynechané z postranného panela Archív (preskočenie nepotrebných dotazov na uchovávanie a pohyb), Vyhľadávanie fotoaparátu, dávkové generovanie miniatúr, *Pridať všetky kanály* a veľkosť prednastavenej mriežky NVR pri zachovaní vlastných názvov pri opätovnom objavovaní.
   * **Zakázať PTZ na kameru**: Rýchle prepínanie na skrytie ovládacích prvkov PTZ pre individuálny kanál.
   * **Prispôsobenie videa pre každú kameru (`Fill` / `Fit` / `Stretch`)**: Ikona prepínania jednej dlaždice a hromadná akcia pre vybrané kamery.
   * **Priradenie kamier (Drag & Drop alebo Click & Assign)**: Presuňte ľubovoľnú dlaždicu kamery priamo do výrezu alebo vyberte výrez a kliknite na zelené tlačidlo **+**.
   * **Premenovať kamery lokálne**: Kliknutím na ikonu ceruzky priradíte lokálny alias bez zmeny samotného NVR (kliknutím na **Reset** obnovíte predvolený názov).
7. ** Bodka stavu prihlásenia do súpravy SDK**:
   * **Zelená (PRIHLÁŠENÉ)**: Aktívna relácia Hikvision SDK (potrebná pre PTZ, prehrávanie archívu a sťahovanie).
   * **Červená (NEPRIHLÁSENÉ)**: Žiadna aktívna relácia súpravy SDK. Nešifrované živé prenosy RTSP stále fungujú nezávisle (šifrované kanály `streamKey` vyžadujú súpravu SDK).
8. **Monitorovanie zdravotného stavu NVR (`NvrStatusDialog`)**: KVision zisťuje rekordéry na pozadí pre chyby offline/prihlásenia, preťaženie procesora (>85 %), poruchy hardvéru, HDD/S.M.A.R.T. chyby, nenaformátované disky a plné disky bez prepisovania slučky. Stav je dostupný z horného panela a webového používateľského rozhrania, so stlmením upozornení pre jednotlivé rekordéry a manuálnym **Skontrolovať teraz**.
9. **Odstránenie rekordéra**: Kliknite na ikonu červeného koša a dokončite potvrdenie v dvoch krokoch (*Potvrdiť odstránenie NVR* -> *Upozornenie!*). KVision sa odhlási, odstráni záznamník z konfigurácie a vyčistí jeho automaticky generované prednastavené mriežky.

---

## 4. Live View a Viewport Overlay

Hlavné okno vykresľuje živé video streamy:
* **Camera Grid**: Zobrazuje súčasne streamy RTSP alebo priame streamy Hikvision SDK.
* **Výber kvality streamu**: Kliknite pravým tlačidlom myši na dlaždicu a vyberte **Hlavný tok** (najvyššia kvalita) alebo **Vedľajší tok** (nižšia šírka pásma a zaťaženie). Všetky *Automatické* kamery môžete tiež globálne prepínať v *Nastavenia → Dekódovanie a kvalita*.
* **Prispôsobenie videa a pomer strán (`Stretch` / `Fit` / `Fill`)**: Ovládajte, ako kanály kamery vypĺňajú dlaždice na troch úrovniach:
  * **Globálne** v *Nastaveniach → Používateľské rozhranie* a *Nástroje rozloženia a mriežky*.
  * **Na fotoaparát** v *Fotoaparátoch rekordéra*.
  * **Podľa výrezu** prostredníctvom podponuky **Pomer strán** kliknutím pravým tlačidlom myši, *Nastavenia výrezu* alebo *Nástroje rozloženia a mriežky* (s tlačidlom **Resetovať výrezy** na vymazanie manuálnych prepisov výrezov bez ovplyvnenia nastavení kamery na úrovni rekordéra).
* **Vyhľadávanie kamery (`Ctrl+F` / `Ctrl+S`)**: Vyhľadávanie vo všetkých rekordéroch a usporiadaniach podľa názvu alebo adresy IP. Kliknutím na výsledok preskočíte na jeho zobrazenie a zvýrazníte dlaždicu; výsledok môžete tiež presunúť priamo do ľubovoľného výrezu.
* **Rýchle prepnutie na celú obrazovku (dvojité kliknutie)**: Dvojitým kliknutím na ľubovoľnú dlaždicu fotoaparátu ju maximalizujete na celú obrazovku; opätovným dvojitým kliknutím obnovíte mriežku.
* **Automatické skrytie hornej lišty**: Pripne alebo automaticky skryje hornú lištu (výška spustenia v px, skrytie oneskorenia v ms a priehľadnosť pozadia v časti *Nastavenia → Používateľské rozhranie*).
* **Multi-Monitor & Auxiliary Windows**: Otvorte nezávislé pomocné okná cez `Ctrl+N` alebo **Nové okno** (limit `0–3`). KVision si pamätá cieľový monitor každého okna (podľa sériového čísla, názvu výstupu, modelu alebo indexu – vrátane Linux Wayland / KDE KWin / GNOME), normálne rozmery, polohu, stav (`windowed`/`maximized`/`fullscreen`), zoznam otvorených pomocných okien a posledné načítané rozloženie každého pomocného okna počas reštartov. Kliknutím na **Obnoviť pozície okien na predvolené** presuniete hlavné okno a všetky otvorené pomocné okná súčasne späť na primárny monitor bez prerušenia živých prenosov.

### Prekrytia ovládania zobrazenia
V pravom dolnom rohu každej dlaždice fotoaparátu (vždy viditeľné alebo po umiestnení kurzora myši, v závislosti od nastavení používateľského rozhrania) sa nachádza **jednotný segmentovaný panel akcií** (s nastaviteľnou priehľadnosťou pozadia), ktorý obsahuje až šesť ovládacích prvkov. V ľavom hornom rohu je možné zobraziť aj stav pripojenia a **odznak dekódovania GPU/CPU** (s voliteľným ovládačom a odhadovanými podrobnosťami o VRAM).

1. **Ikona fotoaparátu (snímka)**: Zachytí snímku JPEG v prirodzenom rozlíšení (kvalita 98) priamo z dekodéra a na 1 sekundu bliká oranžovo (`#ff7a00`).
2. **Ikona prehrávania (Archive)**: Otvorí `PlaybackWindow` pre danú kameru počnúc nakonfigurovaným posunom prevíjania dozadu (*Nastavenia → Prehrávanie*).
3. **Ikona zakrivenej šípky (rýchle prehrávanie / miniprehrávač)**: Prehrá posledných 30 minút priamo vo vnútri dlaždice fotoaparátu bez opustenia živého náhľadu.
   * **Ovládacie prvky**: Prehrať/Pozastaviť, časová pečiatka a relatívny posun (napr. `-12:34`), interaktívny posúvač časovej osi so zelenomodrými záznamovými segmentmi, prepínač rýchlosti (`1x`, `2x`, `4x`) a tlačidlo zatvorenia (`✕`).
   * **Zoom & Pan**: Plne interaktívne priblíženie a posúvanie stredným kliknutím fungujú v miniprehrávači.
4. **Ikona 1:1 (natívna mierka)**: Zobrazuje video pixel po pixeli v jeho natívnom rozlíšení bez roztiahnutia (ak je aktívne, zvýraznené svetlozelenou farbou).
5. **Ikona lupy (interaktívne priblíženie)**: Potiahnutím obdĺžnika digitálne priblížite oblasť:
   * **Proporcionálne priblíženie**: Podržaním **Shift** počas ťahania uzamknete pomer strán 16:9.
   * **Posunúť priblíženie**: Podržte **stredné tlačidlo myši** a ťahaním posúvajte zväčšený obrázok (naživo, archív a miniprehrávač).
   * **Resetovať**: Kliknutím na lupu mínus s červeným okrajom sa vrátite na celú snímku.
6. **Ikona so štyrmi šípkami (ovládanie PTZ)**: Zobrazuje sa len na kanáloch s podporou PTZ (automaticky testované cez ISAPI `PTZCtrlProxy` / `PTZCtrl`; zostane viditeľné, ak sa schopnosti nedajú určiť). Dá sa deaktivovať na rekordér alebo na kameru. Kliknutím prepnete pad PTZ na obrazovke:
   * **8-smerový D-pad**: Stlačením a podržaním posúvate/nakláňate/posúvate diagonálne; uvoľniť zastaviť.
   * **Prepínač rýchlosti (v strede)**: `1–7` (predvolené `4`). Kliknite ľavým tlačidlom rýchlejšie, kliknite pravým tlačidlom pomalšie.
   * **+ / −**: Optické priblíženie/oddialenie pri držaní.
   * **Potiahnite rukoväť a tlačidlo Zatvoriť**: Potiahnutím rukoväte v rohu premiestnite podložku (dvojitým kliknutím resetujete). Kliknutím na kruhové tlačidlo zatvorenia (`×`) v pravom hornom rohu zastavíte pohyb, skryjete panel a vrátite zameranie klávesnice do výrezu.
   * **Klávesnica**: Klávesy so šípkami sa posúvajú/nakláňajú, keď sú držané na celej obrazovke, v rozložení 1x1 alebo keď je otvorený panel PTZ (`Esc` zatvorí panel v zobrazení mriežky). Pohyb sa automaticky zastaví pri strate zaostrenia, prepnutí zdroja alebo opustení celej obrazovky.

---

## 5. Rozloženia obrazovky, Predvoľby a Panel s nástrojmi

Spravujte uložené rozloženia na karte **Predvoľby** (ikona hviezdičky):
* **Vytvoriť nové predvoľby**: Pridajte vlastné rozloženia s ľubovoľným počtom stĺpcov/riadkov (napr. 2x2, 3x3, 4x4).
* **Vlastná farba odznaku a režim dekódovania**: Priraďte vlastnú farbu odznaku a prepíšte **Dekódovanie videa (`Default` / `GPU` / `CPU`)** pre každé rozloženie.
* **Priradenie a výmena kamier**: Presuňte kamery z *Recorder Cameras* alebo *Camera Search* do ľubovoľného výrezu (alebo vyberte dlaždicu a kliknite na **+**). Presuňte jeden výrez na druhý, aby ste ich vymenili, alebo kliknite pravým tlačidlom myši na **Zameniť výrezy**.

### Ovládanie hornej lišty nástrojov
1. **Zavrieť okno (červené ✕)**: Výzva na potvrdenie ukončenia.
2. **Pin Bar**: Uzamkne viditeľnú hornú lištu alebo povolí automatické skrytie.
3. **Celá obrazovka**: Prepína režim celej obrazovky.
4. **Minimize**: Minimalizuje okno a obnoví jeho predchádzajúci stav.
5. **MOŽNOSTI**: Otvorí ľavý bočný panel (rekordéry, rozloženia, skupiny, nastavenia, import/export, protokol zmien, informácie).
6. **NOVÉ OKNO**: Otvorí pomocné okno s viacerými monitormi.
7. **SEARCH**: Otvorí vyhľadávanie fotoaparátu (`Ctrl+F` / `Ctrl+S`).
8. **STAV NVR**: Otvorenie zeleného alebo pulzujúceho červeného indikátora zdravia `NvrStatusDialog`.
9. **ARCHÍV**: Otvorí okno archívu prehrávania.
10. **MANUAL**: Otvorí toto okno dokumentácie.
11. **STATS**: Prepína ľavý panel systémových štatistík.
12. **Zamknúť mriežku (visiaci zámok)**: Uzamkne rozmery mriežky proti náhodným zmenám.
13. **Tlačidlá veľkosti mriežky (1x1 až 9x9)**: Prepína medzi 1 a 81 súčasnými dlaždicami.
14. **Viac možností (Hamburger Menu)**: Otvorí `Layout & Grid Tools`.
15. **Tlačidlá predvoľby/zobrazenia a skupiny**: Dynamicky vykreslené tlačidlá rozloženia a skupiny.

### Nástroje na rozloženie a mriežku (`ToolsWindow`)
Obnovená `ToolsWindow` zobrazuje hlavičku aktívneho zobrazenia, podporuje celú obrazovku pre pomocné okná a zatvára sa pomocou `Esc`:
1. **Odomknutie panela nástrojov**: Bezpečnostný prepínač zabraňujúci náhodným úpravám.
2. **Vlastné delenie mriežky (`F2` / Hold)**: Stlačte a podržte tlačidlo veľkosti mriežky alebo ho vyberte a stlačte **`F2`**, aby ste ho preprogramovali na vlastné asymetrické rozdelenie (napr. `2x3`, `1x4`).
3. **Pomer geometrie**: Vynúti geometriu mriežky **16:9** alebo **4:3**.
4. **Video Fit & Reset viewports**: Integrovaný volič `Stretch` / `Fit` / `Fill` a tlačidlo **Reset viewports**.
5. **Režim dekódovania podľa rozloženia**: Prepínajte aktívne rozloženie medzi *Predvolené*, *GPU* a *CPU*.
6. **Operácie uzamknutia mriežky a bunky**: Synchronizované prepínanie uzamknutia mriežky, **Zlúčiť zvýraznené bunky** a **Rozdeliť vybratú bunku**.

### Skupiny rozloženia, skladacie dokovacie boxy a objednávanie drag-and-drop
Redizajnovaný editor **Skupiny rozloženia** obsahuje rozloženie v dvoch stĺpcoch s **živým náhľadom horného panela**, usporiadaním presúvaním myšou, oddeľovačmi a jasnými prepínačmi **Skryté / Iba skupina / Na paneli**.

#### Vytváranie, premenovávanie a odstraňovanie skupín
1. Otvorte Možnosti (**{ICON:options}**) a vyberte **Skupiny rozloženia** (nižšie **Predvoľby**).
2. Zadajte názov do **Názov novej skupiny...** a kliknite na **Vytvoriť skupinu** (alebo stlačte **Enter**).
3. Kliknutím na pole s názvom skupiny ju premenujte a potvrďte **Enter**.
4. Ikona koša odstráni iba skupinu (rozloženia zostanú nedotknuté). **Rozpustiť skupinu** odstráni všetky skupiny naraz.

#### Priradenie rozložení a „Zobraziť aj ako nezoskupené“
* Akékoľvek rozloženie (**Custom**, **NVR View** alebo **NVR Grid**) môže patriť do jednej alebo viacerých skupín.
* Ak povolíte možnosť **Zobraziť aj ako nezoskupené**, na hornom paneli zostane okrem členstva v skupine aj samostatné tlačidlo pre toto rozloženie.

#### Zbalené tlačidlo vs. rozbalené pole
* **Zbalené**: Zhoduje sa s výškou štandardného tlačidla zobrazenia, pričom názov skupiny sa zobrazuje veľkými písmenami (plus názov aktívneho zobrazenia pod ním, keď je aktívne zobrazenie členov).
* **Rozšírené**: Plynule sa animuje do ohraničeného kontajnera s ikonou špendlíka, šípkou zbalenia (`▾`) a tlačidlami pre všetky priradené zobrazenia.

#### Pripnutie a „Predvolene zbalené“ ({ICON:pin})
* **Pripnuté vertikálne (vypnuté)**: Zostane rozbalené, kým ho ručne nezbalíte.
* **Predvolene zbalené (zapnuté)**: Automaticky sa zbalí, keď kliknete mimo, presuniete sa z horného panela, skryjete horný panel alebo rozbalíte inú skupinu s automatickým zbalením.

#### Usporiadanie drag-and-drop a oddeľovače zlomov riadkov (`↵`)
* Presuňte dlaždice vodorovne v **poradí horného panela**, aby ste usporiadali nezoskupené zobrazenia, skupiny a oddeľovače.
* Kliknutím na **Pridať oddeľovač** vložíte značku `↵ New line` (rozdelí riadky pri rozbalení susedných skupín).
* Všetky zmeny sa naživo synchronizujú medzi hlavnými a pomocnými oknami bez prerušenia toku videa.

---

## 6. Panel systémových štatistík (Systémové štatistiky)

Vysúva sa z ľavého okraja živého náhľadu, aby ste mohli sledovať stav počítača a zaťaženie aplikácií:
* **Dvojriadkové grafy (celkový systém vs. KVision)**:
  * **CPU**: Celkové využitie procesora systému spolu s využitím procesora vlastným procesom KVision.
  * **GPU / VRAM**: Zaťaženie jadra grafickej karty a využitie VRAM (celkový systém vs. KVision), plus aktívne sloty GPU. Podporuje dedikované GPU (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) a **integrované GPU** (Intel `i915`/`xe`, AMD APU, Windows zdieľaná GPU pamäť).
  * **RAM**: Využitie pamäte `kvision` a podriadených procesov.
  * **Sieť**: Skutočná prichádzajúca bitová rýchlosť vo všetkých aktívnych živých, archívnych a sťahovacích reláciách.
* **Viacvláknové (`StatsWorker`)**: Zhromažďovanie údajov prebieha vo vyhradenom vlákne, aby sa predišlo poklesu snímok videa.
* **Pin Toggle**: Kliknutím na **Ponechať otvorené** (ikona špendlíka) uzamknete rozbalený panel.

---

## 7. Prehrávanie archívov

Otvorte pomocou ikony prehrávania/archívu na ľubovoľnom fotoaparáte alebo rekordéri a prezerajte si synchronizované nahrávky Hikvision na viacerých kanáloch.

### Časová os a ovládacie prvky:
* **Konfigurovateľný posun vzad**: Pri otvorení prehrávania archívu zo živého náhľadu sa posunie späť o posunutie nakonfigurované v časti *Nastavenia → Prehrávanie* (`playbackOffsetSeconds`).
* **Konfigurovateľné predvolené rozpätie časovej osi**: Nastavte predvolené trvanie viditeľnej časovej osi (`playbackTimelineHours`) v časti *Nastavenia → Prehrávanie*.
* **Pozastaviť veľké mriežky v archíve**: Povoľte `pauseLargeGridsOnArchive` (s prahom kamery) na pozastavenie ťažkých živých mriežok pri prezeraní archívnych záberov.
* **Navigácia a priblíženie**: Potiahnite časovú os doľava/doprava pomocou myši a plynulo približujte pomocou rolovacieho kolieska.
* **Skratky rýchleho priblíženia**: Okrúhle tlačidlá **1h**, **8h** a **24h** plus ikona **Stred (nitkový kríž)**.
* **Navigácia podľa dátumu**: **<** (previous day), **>** (nasledujúci deň), **Kalendár**, **Obnoviť** (vymaže vyrovnávaciu pamäť a opakované dopyty) a **Dnes**.
* **Skoky rýchlosti a videorekordéra**: **1x**, **2x**, **4x** rýchlosti prehrávania a tlačidlá skoku **15**, **45**, **60** sekúnd.
* **Panely dostupnosti a automatické sledovanie**: Farebné pruhy zobrazujú zaznamenané segmenty na disku. Červená prehrávacia hlava sa nepretržite sleduje a automaticky sa vycentruje pri ukončení zobrazenia (pozastavená pri ručnom ťahaní).

### Bočný panel Archive Camera
Uvádza zoznam všetkých aktívnych (nezakázaných) kanálov naprieč nakonfigurovanými rekordérmi:
* **Add & Swap (Drag & Drop alebo Click)**: Kliknite na kanál (alebo jeho tlačidlo **+**) alebo ho presuňte na ľubovoľný hráčsky slot bez prerušenia bežiacich hráčov. Presuňte hráčov medzi slotmi, aby ste ich vymenili.
* **Kontextová ponuka**: Kliknutím pravým tlačidlom myši na slot prepnete hlavný/vedľajší prúd alebo zatvoríte prehrávač.

---

## 8. Sťahovanie nahrávok (Downloader)

Exportujte vybrané rozsahy nahrávok priamo do MP4 z okna Playback Archive:
1. Kliknite na ikonu sťahovania (šípka nadol) fotoaparátu.
2. Vyberte časový rozsah začiatku a konca.
3. Vyberte cieľovú cestu.
4. Kliknite na **Stiahnuť**.

### Pokročilé funkcie sťahovania:
* **Sekvenčné sťahovanie segmentov (1 GB časti)**: Automaticky rozdeľuje dlhé rozsahy na ~1 GB segmenty a sťahuje/remuxuje ich postupne prostredníctvom dočasných `.pspart` súborov do `.mp4`.
* **Priebežné dešifrovanie (Stream Encryption BETA)**: Rekordéry s nakonfigurovaným `streamKey` automaticky dešifrujú a prehrajú súbory `.mp4`.
* **Custom Temporary Download Folder (`Default` / `Custom`)**: Vyberte si vyhradený adresár pre dočasné `.pspart` súbory v *Nastaveniach → Ukladanie* – ideálne pre USB disky, NAS zdieľania alebo cloudové synchronizované priečinky.
* **Vizualizácia celkového postupu**: Zobrazuje aktuálny priebeh dielu aj celkové percento vo všetkých segmentoch.
* **Čistenie IP názvu súboru**: Automaticky odstráni adresy IP rekordéra z názvov súborov videa a snímok (napr. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Rozšírené nastavenia a prispôsobenie v okne Možnosti

Bočný panel Možnosti je usporiadaný do prehľadných hlavných kariet a podzáložiek (*Podrobnosti zobrazenia* a *Nástroje rozloženia a mriežky* sa kontextovo otvárajú kliknutím pravým tlačidlom myši alebo hamburgerovou ponukou):

### 1. Záznamníky (ikona servera)
Úplný správca pripojenia Hikvision NVR/DVR vrátane portov SDK/HTTP/RTSP, kľúča Stream, prepínania PTZ, obnovenia rozloženia a správy kamery s neaktívnym prepínaním kanálov (pozri časť 3).

### 2. Predvoľby / zobrazenia (ikona hviezdičky)
Vytvorte uložené rozloženia mriežky, zmeňte ich poradie pomocou **presúvania**, prepínajte viditeľnosť horného panela, vyberte **farbu odznaku** a prepíšte **Dekódovanie videa (`Default` / `GPU` / `CPU`)** na rozloženie.

#### 2a. Skupiny rozloženia (v časti Predvoľby)
Dvojstĺpcový editor so živým náhľadom horného panela: zbaliteľné orámované skupiny, **Predvolene zbalené** / predvolené hodnoty špendlíka, **Zalomenie riadku** (`↵`) oddeľovače, prepínanie *Skryté / Iba skupina / Na pruhu* a zoradenie presúvaním myšou (pozri časť 5).

### 3. Nastavenia (ikona ozubeného kolieska)
* **Všeobecné**:
  * **Povoliť spustenie viacerých inštancií aplikácie** (predvolene režim jednej inštancie).
  * **Limit pomocného okna** (`0–3`).
  * **Zapamätajte si polohy okien, monitory a otvorené okná po reštarte** (`rememberWindowPlacement`).
  * **Zapamätajte si načítaný pohľad v pomocných oknách po reštarte** (`rememberAuxiliaryLayouts`).
  * **Obnoviť pozície okien na predvolené** — presunie hlavné okno a všetky otvorené pomocné okná späť na primárny monitor bez prerušenia živých prenosov.
  * **Generujte úplné diagnostické protokoly** (`kvision_diagnostic.log`) — tiež prepínateľné naživo bez reštartu z webového používateľského rozhrania.
  * **Automatická kontrola aktualizácií** (každých 12 hodín), **Stlmenie pulzujúcej žiary aktualizácie** a **Vlastný kanál aktualizácie** (`updateChannel`).
* **Camera Station**:
  * **Zabránenie spánku počítača, keď je otvorený KVision** (predvolene povolené).
  * **Zabránenie stmavnutiu obrazovky a šetrič obrazovky, keď je otvorený KVision** (v predvolenom nastavení povolené; v systéme Linux automaticky znova získa inhibítory D-Bus, ak sa služby desktopu spustia neskoro alebo sa reštartujú).
  * **Spustiť KVision na celej obrazovke, keď sa prihlásim** (Linux XDG sa automaticky spustí mimo Flatpak; kľúč databázy Registry systému Windows `HKCU\...\Run`; predvolene vypnuté).
* **Zvuk**:
  * **Úplne zakázať zvuk**.
  * **Pri maximalizácii fotoaparátu na celú obrazovku sa zvuk nezapne**.
* **Monitorovanie stavu NVR (`NvrMonitoring`)**:
  * Jednotlivé prepínače pre chyby offline/prihlásenia, preťaženie procesora (>85 %), hardvérové chyby rekordéra, chyby HDD, nenaformátované disky a plné disky bez prepisovania slučky.
* **Prehrávanie**:
  * Predvolený posun vzad (`playbackOffsetSeconds`), predvolené rozpätie časovej osi (`playbackTimelineHours`) a **Pozastavenie živého zobrazenia na veľkých mriežkach, keď je otvorený archív** (`pauseLargeGridsOnArchive` + prah).
* **Ukladanie**:
  * Predvolená cesta k snímkam, predvolená cesta k nahrávkam a **Dočasný priečinok na stiahnutie (`Default` / `Custom`)** pre súbory `.pspart`.
* **Konfigurácia systémových médií (FFmpeg)**:
  * Globálne predvolené možnosti FFmpeg pre nové kamery (odporúčané: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) a tlačidlo **Aktualizovať všetky kamery**.
  * > [!TIP]
  * > Na starších konfiguráciách zmeňte `-analyzeduration 0` na `-analyzeduration 100000` (0,1 s), aby sa kamery bez zvukových stôp nezastavili počas 5-sekundového časového limitu FFmpeg.
  * `-fflags nobuffer` znižuje latenciu, ale môže sa zadrhávať na nestabilných linkách; `-flags low_delay` zrýchľuje vykresľovanie, ale pri rýchlom pohybe môže rozmazávať prúdy snímok B.
  * Ak chcete túto dlaždicu vylúčiť z hromadných aktualizácií, začiarknite políčko **"Ignorovať globálne nastavenia FFmpeg"** v samostatnom dialógovom okne Nastavenia výrezu.
* **Jazyk**: Predvolený systém plus **22 ďalších jazykov** (celkom 23 miestnych nastavení).

#### 3a. Používateľské rozhranie (v časti Nastavenia)
* **Nastavenia kontextovej ponuky (9 prepínačov)**: Povoliť ponuku po kliknutí pravým tlačidlom myši, Povoliť výmenu výrezov, Povoliť *Odstrániť kameru*, Povoliť *Premenovať*, Povoliť zmenu nastavení výrezu, Povoliť *Výber streamu*, Povoliť zmenu pomeru strán výrezu (*Prispôsobenie videa*), Povoliť zlúčenie a rozdelenie výrezov a Povoliť *Pridať kameru*.
* **Video Fit**: Globálny režim `Stretch` / `Fit` / `Fill` a tlačidlo **Resetovať výrezy**.
* **Prekrytia výrezu**: Stav kanála (vľavo hore), informácie o kamere (vľavo dole), **podrobnosti o dekódovaní v odznaku**, ovládacie ikony iba pri umiestnení kurzora myši, informačné polia iba pri umiestnení kurzora myši, **veľkosť písma odznaku výrezu (`viewportBadgeFontSize`)** a **priehľadnosť pozadia panela akcií a hlasitosti (`0%–100%`)**.
* **Správanie hornej lišty a okna**: Predvolene zobrazovať hornú lištu, **výška spúšťača po umiestnení kurzora myši (px)**, **skrytie oneskorenia (ms)**, **priehľadnosť pozadia horného pruhu (`0%–100%`)**, skrytie kurzora myši na celú obrazovku a **zakázanie animácie priblíženia výrezu**.

#### 3b. Dekódovanie a kvalita (v časti Nastavenia)
Hardvérová akcelerácia je **prísne voliteľná** — KVision predvolene používa dekódovanie CPU:
* **Dekódovanie videa (GPU / CPU)**:
  * Globálny režim: `CPU` (predvolené) alebo `Auto (GPU)`.
  * Automatické rozloženie prahovej hodnoty kamery (`maxGpuStreams`) a zdieľaný súbežný **limit slotu GPU (`1–64`, `maxGpuSlots`)** vo všetkých oknách (živé zmeny sa vyrovnajú plynulo po 300 ms).
  * **Priorita celej obrazovky** a automatická **ochrana VRAM / RAM** (NVML, Linux DRM sysfs, Windows DXGI) s 30-sekundovým ističom vodiča a indikátorom stavu `VRAM limit`.
  * **Povoliť dekódovanie GPU v pomocných oknách** a **Zobraziť podrobnosti o dekódovaní v odznaku výrezu**.
  * Prepíše podľa rozloženia (*Predvolené / GPU / CPU*).
* **Profil výkonu (slabý hardvér)** (nezávislý od dekódovania CPU/GPU):
  * **Normal (Full)**: Natívne rozlíšenie, plynulé škálovanie, neobmedzené FPS (predvolené).
  * **Eco (Smooth)**: Konfigurovateľný limit FPS mriežky (`5 / 8 / 10 / 12 / 15`), preskakovanie B-snímok, inteligentné zmenšenie tokov širších ako `960 px` na `640 px` (ponechávajúc bežné podtoky nedotknuté) a vypnuté vyhladzovanie mriežky.
  * **Ultra-Eco (kľúčové snímky)**: Kľúčové snímky len na mriežkach s viac ako 4 kamerami.
  * Plná natívna kvalita a FPS sa automaticky obnovia na celej obrazovke, v režime 1:1 a pri rýchlom prehrávaní.
* **Pozastaviť dekódovanie a vykresľovanie videa, keď je okno minimalizované**: Pozastavenie pre jednotlivé okná vo Windows, X11 a Wayland/KWin pri zachovaní pripojenia RTSP.
* **Global Camera Stream**: Prepínajte všetky *Automatické* kamery globálne medzi `Auto`, `Main stream` a `Sub-stream` (manuálne pripnuté kamery si ponechávajú svoj výber).

#### 3c. Diaľkové ovládanie — LAN WebUI (v časti Nastavenia)
Vstavaný webový ovládací panel lokálnej siete (**v predvolenom nastavení zakázaný**):
* **Protokol a zabezpečenie**: Predvolené je **HTTPS (TLS 1.2+)** s automaticky vygenerovaným certifikátom s vlastným podpisom (alebo vlastným `.crt`/`.key`), overením HTTP Digest, konfigurovateľným názvom pracovnej stanice a portom (predvolené `8787`).
* **Možnosti webového rozhrania**:
  * Ovládanie jednotlivých okien pre hlavné a každé pomocné okno (prepínač rozloženia, celá obrazovka, otváranie/zatváranie pomocných okien, 3-sekundové prekrytie **Identifikácia monitorov**, prepínače umiestnenia/zobrazenia, resetovanie pozícií okna).
  * **Živá ukážka mriežky**: Podporuje až `9×9` (81 kamier), snímky na požiadanie so zachovaním pomeru strán a `Video fit` a prepínač **Skryť odznaky**.
  * Vzdialený GPU/CPU, limity slotov, výkonnostný profil, veľkosť písma odznaku, prekrytie a ovládacie prvky kontextovej ponuky.
  * Dvojriadkové štatistické grafy v reálnom čase (CPU/GPU/VRAM/RAM/sieť).
  * **Modálny stav NVR** (podrobnosti o chybe, stlmenie každého rekordéra, *Skontrolovať teraz*).
  * **Správca zálohovania (`ConfigBackup`) & Export/Import**: Objaví `backups/` a `KVision.conf.bak`, vytvorí nové zálohy (`0600`), podporuje lokálne obnovenie a import na strane hostiteľa s **povinnou bezpečnostnou zálohou** a **dvojitým potvrdením**. Sťahovanie vyžaduje **HTTPS** a ponúka **žiadne heslá** (redigovanie hesiel WebUI/hash, hesiel NVR, `streamKey` a poverení URL RTSP) alebo **úplné** (po bezpečnostnom upozornení).
  * Živé **Prepínanie diagnostického protokolovania** a sťahovanie protokolov, **Zobrazovač protokolov auditu** len na čítanie, kontrola aktualizácií a vzdialený reštart.
* **Kontrola prístupu IP (iba počítač/CLI, predvolené odmietnutie)**: Štandardne povoľuje súkromné siete LAN (RFC 1918) a localhost. Podporuje jednotlivé IP adresy, podsiete CIDR a rozsahy IPv4 (zoznam blokovaných vždy prepíše zoznam povolených), tester IP naživo, varovania pre verejné/zástupné karty a nedávno zablokované adresy IP jediným kliknutím *+ Povoliť*.
* **30-dňový denník auditu (`remote_audit.jsonl`)**: Trvalý denník prihlásení, uzamknutia, blokovaných adries IP, udalostí servera a akcií webového rozhrania iba pre vlastníka s filtrovaním kategórií (*Všetky / Prihlásenia / Akcie / Blokované*) a vyhľadávaním. Uchovanie (predvolené `30` dni, rozsah `1–3650`) je zámerne upraviteľné iba cez `KVision.conf` alebo CLI.

### 4. Import / Export (ikona zálohy)
Preneste kompletné konfigurácie (`KVision.conf` / `KVision.ini`) medzi Linuxom a Windows s automatickou dezinfekciou cesty, nekompatibilným vyčistením cesty priečinka/certifikátu TLS, bezpečnostnou zálohou pred importom a informáciami o aktívnej ceste konfiguračného súboru.

### 5. Denník zmien (dokument/ikona hodín)
Interaktívna história verzií KVision, nové funkcie a opravy chýb.

### 6. Informácie (ikona informácií)
Informácie o verzii, autorské poďakovanie, pôvodný kredit `cctv-viewer`, odkazy na GitHub/podporu a odkazy na užitočné skripty úložiska pod `tools/`.

---

## 10. Klávesové skratky a ovládanie myšou

### Klávesové skratky:
| Kláves / skratka | Akcia |
|---|---|
| **F** / **F11** | Prepnúť režim celej obrazovky. |
| **M** | Stlmiť / zapnúť zvuk (aktívna kamera so zvukom). |
| **Priestor** | Prehrať / Pozastaviť v okne Archív prehrávania. |
| **Alt + 1** až **Alt + 9** | Prepnite na index prednastavenia/rozloženia 1 až 9. |
| **Alt + šípka doľava** | Prepnutie na predchádzajúcu predvoľbu/rozloženie. |
| **Alt + šípka doprava** | Prepnúť na ďalšiu predvoľbu/rozloženie. |
| **Šípky (hore/dole/vľavo/vpravo)** | Prechádzajte aktívnym výberom medzi výrezmi kamery. |
| **Shift + šípky** | Vyberte viacero susediacich výrezov (napr. na zlúčenie buniek). |
| **Ctrl + F** / **Ctrl + S** | Otvorte / prepnite vyhľadávanie fotoaparátu. |
| **Ctrl + N** | Otvorte nové pomocné okno. |
| **Ctrl + Q** | Ukončite KVision (s výzvou na potvrdenie). |
| **F2** | Upravte vlastné rozdelenie mriežky v *Nástrojoch rozloženia a mriežky*. |
| ***+** / ***-** | Optické priblíženie/oddialenie (kamery Hikvision s podporou PTZ). |
| **Klávesy so šípkami** (celá obrazovka / 1x1 / otvorený panel PTZ) | Posúvanie/nakláňanie PTZ kamier Hikvision pri držaní; uvoľniť zastaviť. |
| **Shift** (presunúť okraj) | Uzamknite pomer strán 16:9 počas interaktívneho priblíženia. |
| **Esc** | Ukončite celú obrazovku / zrušte aktívne dialógy, zatvorte PTZ panel, *Možnosti/Nastavenia*, *Fotoaparáty rekordéra* alebo *Nástroje rozloženia a mriežky*. |

### Interakcia myši:
* **Ľavé tlačidlo myši**:
  * **Dvakrát kliknite** na dlaždicu fotoaparátu, aby ste ju maximalizovali na celú obrazovku; opätovným dvojitým kliknutím obnovíte mriežku.
  * Potiahnite časovú os v archíve prehrávania pre plynulú navigáciu.
* **Stredné tlačidlo myši (kliknutie kolieskom a ťahanie)**:
  * Posúvajte digitálne priblížené video (naživo, archív a miniprehrávač).
* **Pravé tlačidlo myši (kontextová ponuka)**:
  * Otvorí rýchle akcie pre kliknutú dlaždicu (odstránenie, premenovanie, pridanie kamery, výber hlavného/vedľajšieho prúdu, pomer strán, zlúčenie/rozdelenie, nastavenia výrezu).
* **Rolovacie koliesko myši**:
  * Priblížte časovú os v archíve prehrávania.

---

## 11. Vytváranie snímok a konfigurácia cesty

Zachyťte vysokokvalitné snímky z ľubovoľného výrezu v režime Live View alebo Playback Archive.

### Vytváranie snímok:
1. Kliknite na prekrytie ikony kamery v pravom dolnom rohu ľubovoľného výrezu.
2. Snímka sa uloží ako JPEG (kvalita 98 – prakticky bezstratová).
3. Ikona fotoaparátu na potvrdenie bliká oranžovo (`#ff7a00`) na 1 sekundu.
4. **Plné rozlíšenie**: Snímky archívu sa zachytávajú v plnom natívnom rozlíšení dekodéra streamu bez ohľadu na veľkosť dlaždíc alebo mierku zobrazenia.

### Ukladanie konfigurácií cesty:
1. Prejdite na **Nastavenia** (ikona ozubeného kolieska).
2. V časti **Ukladanie** nakonfigurujte:
   * **Predvolená cesta k snímkam**: Priečinok pre snímky (predvolený je priečinok Obrázky OS, napr. `Pictures/CCTV`).
   * **Predvolená cesta k nahrávkam**: Priečinok pre stiahnuté klipy MP4 (predvolený priečinok Videá OS, napr. `Videos/CCTV`).
   * **Priečinok dočasného sťahovania (`Default` / `Custom`)**: Priečinok pre dočasné súbory `.pspart` vytvorené počas exportov MP4.
3. Kliknutím na `...` sa otvorí výber priečinka natívneho operačného systému.
4. **Správanie tlačidla prehliadača**: Otvorí sa na nakonfigurovanej ceste, ak existuje; inak sa vráti späť do vášho domovského adresára.

### Nastavenia používateľského rozhrania (UI):
1. Prejdite na **Nastavenia → Používateľské rozhranie**.
2. Prispôsobte prekrytia dlaždíc a čitateľnosť:
   * **Zobraziť stav kanála v ľavom hornom rohu** (predvolene povolené).
   * **Zobraziť informácie o fotoaparáte v ľavom dolnom rohu** (predvolene povolené).
   * **Zobraziť podrobnosti o dekódovaní v odznaku výrezu** (predvolene vypnuté) – zobrazuje ovládač GPU/CPU a odhadovanú VRAM.
   * **Zobraziť ovládacie ikony iba pri umiestnení kurzora myši** (predvolene povolené).
   * **Zobraziť informačné polia iba pri umiestnení kurzora myši** (predvolene vypnuté).
   * **Veľkosť písma odznaku Viewport** a **Priehľadnosť pozadia panela akcií a hlasitosti** (`0%–100%`).

---

## 12. Bezhlavé diaľkové ovládanie CLI a kontrola verzie (SSH / konzola)

KVision obsahuje režim bezhlavej konzoly, ktorý beží **bez servera na zobrazenie pracovnej plochy (`DISPLAY` / Wayland)**, vďaka čomu je ideálny na správu pracovnej stanice s kamerou cez SSH. Komunikuje s inštanciou bežiaceho desktopu cez lokálny IPC soket (`kvision-ctl-<hash>`) s rozsahom používateľa – v systéme Linux je `libPlayCtrl.so` lenivo načítaný, takže výstup stdout a `--json` neobsahuje žiadny šum `XOpenDisplay`.

### Základné príkazy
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

### Bežné možnosti

* `-c, --config <path>` — zacieľte na vlastný súbor `KVision.conf` / `KVision.ini`.
* `--demo` — zacieľte na izolovanú inštanciu režimu `--demo`.
* `--json` — výstup strojovo čitateľného JSON (funguje čisto s `jq`).
* `--require-running` — ukončite s chybou, ak nie je spustená žiadna zodpovedajúca inštancia KVision.
* `-u, --user <name>` — Používateľské meno HTTP Digest.
* `--password-prompt` / `--password-stdin` — zadajte heslo bezpečne bez toho, aby ste ho nechali v histórii shellu alebo `ps` (min. 8 znakov).
* `-p, --port <1024-65535>` — Port na počúvanie WebUI (predvolené `8787`).
* `--https` / `--http` — poskytovať cez TLS 1.2+ (predvolené) alebo obyčajný HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — použite vlastný certifikát/kľúčové súbory PEM alebo vygenerujte certifikát s automatickým podpisom.
* `--station-name <name>` — názov vlastnej pracovnej stanice zobrazený v hlavičke WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — prepína RFC 1918 LAN a localhost prístup.
* `--allow-ip <rules>` / `--block-ip <rules>` — Zoznam povolených a blokovaných rozsahov IP/CIDR/IPv4 (zoznam blokovaných vždy prepíše zoznam povolených).
* `--audit-retention <days>` — obdobie uchovávania denníka auditu (`1–3650` dní).

### Záložné a bezpečnostné poznámky offline

* **Keď KVision nebeží**, `kvision remote enable|config|disable` overí všetky vstupy a uloží ich offline do `KVision.conf` (vrátane Digest `passwordHash`), aby sa automaticky použili pri ďalšom spustení. Odovzdajte `--require-running` v automatizačných skriptoch, aby ste vyžadovali živú inštanciu.
* **Keď je spustený KVision**, aktualizácie sa aplikujú okamžite a synchronizujú sa naživo s *Nastavenia → Diaľkové ovládanie*, ak je otvorené okno Nastavenia.
* **Vlastníctvo používateľa**: Lokálny soket IPC je obmedzený na toho istého používateľa operačného systému, ktorý používa KVision na pracovnej ploche. Ak sa pripájate cez SSH ako `root`, spustite `sudo -u <desktop-user> kvision remote ...`.
* Funguje identicky so zabalenými binárnymi súbormi a súbormi `.AppImage` (použite úplnú cestu k `.AppImage`, ak nie je v `$PATH`).
