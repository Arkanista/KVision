# Uživatelský manuál pro KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Podpora KVision:** Pokud považujete tento software za užitečný a rádi jej používáte, můžete jeho vývoj podpořit tím, že [koupíte mi kávu](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Tento návod k použití byl automaticky přeložen a zformátován s pomocí umělé inteligence (AI).

**KVision** je pokročilá desktopová aplikace třídy VMS (Video Management System) navržená pro současné sledování živých video streamů (RTSP/ONVIF) a integraci s rekordéry Hikvision NVR/DVR (jak v režimu Live, tak v režimu archivu přehrávání).

Program byl optimalizován pro stabilitu, plynulý provoz (60 FPS) a minimální spotřebu systémových zdrojů.

---

## Obsah
1. [Popis akcí tlačítka](#1-description-of-button-actions)
2. [Instalace a spuštění](#2-installation-and-launching)
3. [Správa NVR/DVR rekordérů](#3-managing-nvrdvr-recorders)
4. [Živé zobrazení a překryvné výřezy](#4-live-view-and-viewport-overlays)
5. [Rozvržení obrazovky, předvolby a panel nástrojů](#5-screen-layouts-presets-and-toolbar)
6. [Panel statistiky systému (Statistika systému)](#6-system-statistics-panel-system-stats)
7. [Playback Archive Player](#7-playback-archive-player)
8. [Stahování nahrávek (Downloader)](#8-downloading-recordings-downloader)
9. [Pokročilá nastavení a přizpůsobení v okně Možnosti](#9-advanced-settings-and-customization-in-options-window)
10. [Klávesové zkratky a ovládání myší](#10-keyboard-shortcuts-and-mouse-controls)
11. [Pořizování snímků a konfigurace cesty](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI Remote Control & Version Inspection (SSH / Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Popis akcí tlačítek

Tato část popisuje význam všech ikon a tlačítek používaných v aplikaci.

### Horní lišta nástrojů
* {ICON:quit} **Zavřít okno**: Vyzve k potvrzení a ukončí aplikaci čistě.
* {ICON:pin} **Pin Bar**: Uzamyká rozbalenou horní lištu nebo umožňuje její automatické skrytí, když ukazatel opustí.
* {ICON:fullscreen} **Celá obrazovka**: Přepíná režim celé obrazovky pro aktivní okno.
* {ICON:minimize} **Minimalizovat**: Minimalizuje okno na systémovou lištu.
* {ICON:options} **Možnosti**: Otevře nebo zavře boční panel s vypalovačkami, rozvrženími, nastaveními a nástroji.
* {ICON:new_window} **Nové okno**: Otevře nezávislé pomocné okno pro sledování kamer na více monitorech.
* {ICON:search} **Vyhledávání kamery (`Ctrl+F` / `Ctrl+S`)**: Otevře rychlé vyhledávání kamery podle názvu nebo IP ve všech rekordérech a rozvrženích.
* {ICON:nvr_status} **Zdravotní stav NVR**: Zelený (OK) nebo pulzující červený indikátor (chyba) – kliknutím otevřete `NvrStatusDialog`.
* {ICON:archive} **Archiv**: Otevře okno Archiv přehrávání.
* {ICON:instructions} **Manual**: Otevře okno této uživatelské příručky.
* {ICON:stats} **Statistika**: Přepíná levý panel monitorování systému (CPU, RAM, GPU, VRAM, síť).
* {ICON:lock} **Uzamknout mřížku**: Zabraňuje náhodným úpravám nebo změně velikosti mřížky fotoaparátu.
* {ICON:hamburger} **Další možnosti**: Otevře pokročilé nástroje rozvržení a mřížky (poměr stran, dekódování, asymetrické slučování buněk).

### Překryvná pole zobrazení (fotoaparáty)
* {ICON:snapshot} **Snímek**: Zachycuje snímek JPEG v plném rozlišení přímo z dekodéru.
* {ICON:play} **Archiv kamery**: Otevře přehrávání archivu pro danou kameru s nakonfigurovaným posunem převíjení.
* {ICON:quick_play} **Rychlé přehrávání (minipřehrávač)**: Přehraje posledních 30 minut přímo na dlaždici fotoaparátu bez opuštění živého náhledu nebo otevření celého okna archivu.
* {ICON:grid_1x1} **Režim 1:1**: Zobrazuje video v nativním rozlišení pixelů bez roztažení.
* {ICON:zoom_in} **Přiblížit**: Umožňuje interaktivní přiblížení výřezu. Podržením `Shift` při tažení uzamknete poměr stran 16:9. Podržením a tažením prostředního tlačítka myši posunete zvětšený pohled.
* {ICON:zoom_out} **Resetovat zoom**: Ukončí digitální zoom a obnoví celý záběr fotoaparátu.
* {ICON:ptz} **Ovládání PTZ**: Otevírá na obrazovce osmisměrný D-pad, volič rychlosti (`1–7`), optický zoom (`+` / `−`), rukojeť přetažení a tlačítko zavřít (`×`) pro kamery Hikvision s podporou PTZ.
* {ICON:speaker_unmute} **Vypnout zvuk**: Označuje aktivní zvuk; kliknutím ztlumíte.
* {ICON:speaker_mute} **Zapnout zvuk**: Označuje ztlumený zvuk; kliknutím zvuk zrušíte.

### Okno archivu přehrávání

**Horní lišta:**
* {ICON:close} **Zavřít**: Zavře okno Archiv přehrávání.
* {ICON:pin} **Pin Bar**: Uzamyká rozbalenou horní lištu nebo umožňuje automatické skrytí.
* {ICON:fullscreen} **Celá obrazovka**: Přepíná režim celé obrazovky.
* {ICON:sidebar} **Zobrazit/Skrýt postranní panel**: Přepíná postranní panel seznamu kamer a rekordérů.
* {ICON:timeline_show} / {ICON:timeline_hide} **Zobrazit/skrýt časovou osu**: Přepíná spodní časovou osu a ovládací prvky navigace.
* {ICON:video_folder} **Složka Videa**: Otevře systémovou složku obsahující stažené klipy MP4.
* {ICON:photo_folder} **Složka Snapshots**: Otevře systémovou složku obsahující uložené snímky.
* Tlačítka mřížky `1x1`, `1x2`, `2x1`, `2x2`: Přepínání simultánního přehrávání mezi 1, 2 (horizontální/vertikální) nebo 4 kamerami.

**Spodní lišta a časová osa:**
* {ICON:prev_day} **Předchozí den**: Skočí na záznamy z předchozího dne.
* {ICON:calendar_select} **Výběr data (Kalendář)**: Otevře interaktivní kalendář pro výběr data.
* {ICON:next_day} **Další den**: Přeskočí na záznamy z následujícího dne.
* {ICON:today} **Dnes**: Skočí přímo zpět k dnešním nahrávkám.
* {ICON:refresh_recordings} **Obnovit záznamy**: Vymaže mezipaměť a znovu se dotáže záznamníku na dostupné segmenty.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zvětšení časové osy**: Nastaví viditelné rozpětí časové osy na 1 hodinu, 8 hodin nebo 24 hodin.
* {ICON:timeline_center} **Centrovat časovou osu**: Vycentruje zobrazení časové osy na aktuální přehrávací hlavě.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Rychlost přehrávání**: Přepíná mezi 1x, 2x a 4x rychlostí.
* {ICON:download} **Stáhnout**: Otevře nástroj pro export záznamu pro uložení klipu na disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Jump Back**: Přetočí zpět o 60, 45 nebo 15 sekund.
* {ICON:play} / {ICON:pause} **Přehrát / Pozastavit**: Spustí nebo pozastaví přehrávání archivu.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Přeskočit vpřed**: Přeskočí vpřed o 15, 45 nebo 60 sekund.

**Další ikony diagnostiky a ovládání:**
* {ICON:calendar} **Kalendář**: Akce související s kalendářem.
* {ICON:clock} **Čas**: Časová navigace a výběr rozsahu.
* {ICON:zoom} **Měřítko**: Přibližování zobrazení a časové osy.
* {ICON:timeline_toggle} **Přepínání časové osy**: Viditelnost a aktualizace časové osy.
* {ICON:trash} **Smazat**: Bezpečně odstraní nakonfigurované vypalovačky nebo rozvržení.
* {ICON:warning} **Upozornění**: Důležitá systémová upozornění a potvrzovací dialogy.

---

## 2. Instalace a spuštění

Předpřipravené balíčky pro všechny podporované platformy jsou publikovány na [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Instalační program:** Stáhněte a spusťte `KVision-windows-x64-setup.exe`.
* **Přenosné:** Rozbalte `KVision-windows-x64.zip` do libovolné složky a spusťte `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Chcete-li nainstalovat z předpřipraveného balíčku:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Tím se nainstaluje aplikace, spouštěč `.desktop` a knihovny Hikvision SDK pod `/usr/lib/kvision`.

### Debian / Ubuntu (předem vytvořený `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Vytvořte spustitelný soubor a spusťte (rozdílové aktualizace jsou podporovány prostřednictvím doprovodného souboru `.zsync`):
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

### Budování ze zdroje (Linux)
Pokud dáváte přednost ručnímu sestavení:

1. Nainstalujte závislosti sestavení a běhu. Na Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Konfigurace pomocí CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Kompilovat:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Instalovat:
   ```bash
   sudo cmake --install build
   ```

### Staví na Ubuntu / Debianu (a derivátech)

#### Možnost A: Rychlý instalační skript (doporučeno)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Možnost B: Ruční sestavení krok za krokem
1. Povolte úložiště `universe` (vyžadováno na Ubuntu 22.04 / 24.04 pro multimediální balíčky Qt5) a nainstalujte závislosti:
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
2. Nakonfigurujte a sestavte:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Instalovat:
   ```bash
   sudo cmake --install build
   ```

### Spouštění a užitečné příznaky CLI
Spusťte KVision z nabídky aplikace nebo spuštěním:
```bash
kvision
```

Běžné příznaky spuštění:
* `--full-screen` — okamžité spuštění v celoobrazovkovém režimu (používá se také automatickým spuštěním přihlášení).
* `-c, --config <path>` — použijte vlastní konfigurační soubor `KVision.conf` / `KVision.ini`.
* `--verbose` — tisk podrobných diagnostických protokolů do konzole (`[PTZ]`, GPU, WebUI atd.).
* `--demo` — spusťte izolovaný demo režim s virtuálními kamerami a simulací PTZ (nedotýká se vaší skutečné konfigurace).
* `--auxiliary` — interní příznak používaný při vytváření pomocných oken s více monitory.

Bezhlavé příkazy CLI (`kvision version`, `kvision status`, `kvision remote ...`), které běží bez zobrazovacího serveru, jsou popsány v [Sekce 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Odstraňování problémů: Živé zobrazení a videostreamy (Ubuntu / Debian)

#### Kamery jsou detekovány, ale dlaždice zobrazují černou obrazovku nebo vykřičník
1. **Chybí pluginy QtMultimedia na Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Bez `libqt5multimedia5-plugins` nemůže Qt Quick `VideoOutput` vykreslit dekódované snímky.

2. **Přenosový protokol RTSP (blokováno UDP):**
   Většina směrovačů (zejména s přesměrováním NAT/portů) a mnoho rekordérů Hikvision blokuje pakety UDP. Otevřete **Recorders**, upravte vypalovačku a přepněte **RTSP Transport** z `Auto` nebo `UDP` na **`TCP`**.

3. **Je vyžadována úplná instalace (`sudo cmake --install build`):**
   Nespouštějte KVision přímo z `build/` bez instalace. `sudo cmake --install build` zkopíruje knihovny Hikvision SDK do `/usr/lib/x86_64-linux-gnu/kvision`, což je vyžadováno pro přehrávání archivu.

4. **Otestujte stream RTSP mimo KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Pokud `ffplay` hraje správně s `-rtsp_transport tcp`, zatímco KVision zobrazuje černou obrazovku, nainstalujte `libqt5multimedia5-plugins`.

5. **Otestujte lokálně pomocí vestavěného simulátoru NVR:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Přidejte záznamník do KVision pomocí IP `127.0.0.1`, HTTP portu `17080`, RTSP portu `17554`, uživatele `admin`, hesla `12345` a transportu `TCP`, poté klikněte na **Detekovat kamery** a uložte. Pokud se objeví testovací grafy s živými hodinami, KVision funguje správně a problém spočívá v nastavení sítě nebo fyzického NVR.

### Odstraňování problémů s měřítkem displeje (KDE Plasma)

Od verze 2.4.4 KVision automaticky detekuje a aplikuje dílčí škálování plochy (125 %, 145 %, 150 %) nakonfigurované v KDE Plasma.

#### Nativní podpora Wayland
Pro optimální škálování a výkon pod Wayland nainstalujte `qt5-wayland` (Arch / Manjaro / CachyOS) nebo `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Ruční přepsání měřítka
Vynucení konkrétního měřítka (např. **150 %**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Správa rekordérů NVR/DVR

Konfigurace rekordéru Hikvision:
1. Otevřete postranní panel možností a vyberte kartu **Záznamníky** (ikona serveru).
2. Zadejte nastavení připojení zařízení:
   * **IP adresa**: Síťová adresa rekordéru.
   * **SDK Port**: Port Hikvision SDK (výchozí `8000`).
   * **Port HTTP/ISAPI**: Port HTTP/ISAPI pro zjišťování kamer a kontroly schopností PTZ (výchozí `80`).
   * **RTSP Port**: Port pro streamování videa RTSP (výchozí `554`).
   * **RTSP Transport**: `TCP`, `UDP` nebo `Auto` (doporučuje se `TCP`).
   * **Uživatelské jméno**: Uživatelské jméno záznamníku (např. `admin`).
   * **Heslo**: Heslo k rekordéru.
   * **Klíč streamu (BETA, volitelný)**: U rekordérů s povoleným *Šifrování streamu* Hikvision zadejte ověřovací kód, v němž se rozlišují velká a malá písmena (obsahuje přepínač zobrazit/skrýt). Umožňuje dešifrování AES-128 pro živé zobrazení (prostřednictvím SDK), přehrávání archivu, miniatury a dešifrované stahování MP4 za běhu. Protože šifrované video je dekódováno na CPU místo na GPU, ponechte toto pole prázdné pro nešifrované rekordéry.
   * **Zakázat přepínání PTZ**: Skryje ovládací prvky PTZ pro všechny kanály na tomto rekordéru (užitečné pro analogové DVR s pevnými kamerami).
3. Klikněte na **Připojit** (nebo **Uložit**).
4. KVision automaticky detekuje aktivní kamery (kanály) a přidá je do seznamu záznamníků.
5. **Barevně odlišené akce a obnovení rozvržení NVR**: Tlačítka akcí záznamové karty jsou barevně odlišena pro rychlé skenování. Pokud bylo přednastavené rozvržení mřížky rekordéru smazáno, kliknutím na **Obnovit rozvržení NVR** jej znovu vytvořte (automaticky deaktivováno, pokud rozvržení již existuje, včetně skrytých).
6. **Okno seznamu kamer (`NvrCamerasWindow`)**: Kliknutím na ikonu monitoru na kartě záznamníku otevřete dlaždicový seznam kamer. Odtud můžete:
   * **Generovat miniatury**: Načte snímky pozadí z dílčích streamů, abyste mohli rychle rozpoznat kamery.
   * **Zakázat neaktivní kanály NVR/DVR**: Použijte přepínače pro jednotlivé kanály nebo hromadné (*Vybrat/zrušit výběr všech*, *Zobrazit zakázané kanály*). Deaktivované kanály jsou vynechány z postranního panelu Archiv (přeskočení zbytečných dotazů na uchovávání a pohyb), Vyhledávání fotoaparátu, generování dávkových miniatur, *Přidat všechny kanály* a přednastavená velikost mřížky NVR při zachování vlastních názvů při opětovném zjišťování.
   * **Zakázat PTZ na kameru**: Rychlé přepnutí pro skrytí ovládacích prvků PTZ pro jednotlivý kanál.
   * **Přizpůsobení videa podle kamery (`Fill` / `Fit` / `Stretch`)**: Ikona přepínání jedné dlaždice a hromadná akce pro vybrané kamery.
   * **Přiřazení kamer (Drag & Drop nebo Click & Assign)**: Přetáhněte libovolnou dlaždici kamery přímo do výřezu nebo vyberte výřez a klikněte na zelené tlačítko **+**.
   * **Přejmenovat kamery lokálně**: Kliknutím na ikonu tužky přiřadíte místní alias bez změny samotného NVR (kliknutím na **Resetovat** obnovíte výchozí název).
7. **Tečka stavu přihlášení k SDK**:
   * **Zelená (PŘIHLÁŠENO)**: Aktivní relace Hikvision SDK (potřebná pro PTZ, přehrávání archivu a stahování).
   * **Červená (NEPŘIHLÁŠENO)**: Žádná aktivní relace SDK. Nešifrované živé přenosy RTSP stále fungují nezávisle (šifrované kanály `streamKey` vyžadují sadu SDK).
8. **Sledování stavu NVR (`NvrStatusDialog`)**: KVision zjišťuje rekordéry na pozadí kvůli chybám offline/přihlášení, přetížení CPU (>85 %), hardwarových poruchách, HDD/S.M.A.R.T. chyby, neformátované disky a plné disky bez přepisování smyčky. Stav je přístupný z horní lišty a webového uživatelského rozhraní, s vypnutím výstrahy pro jednotlivé rekordéry a ruční **Zkontrolovat**.
9. **Odstranění rekordéru**: Klikněte na ikonu červeného koše a dokončete potvrzení ve dvou krocích (*Potvrdit odstranění NVR* -> *Upozornění!*). KVision se odhlásí, odstraní záznamník z konfigurace a vyčistí jeho automaticky generované přednastavené mřížky.

---

## 4. Živé zobrazení a překrytí výřezů

Hlavní okno vykresluje živé video streamy:
* **Camera Grid**: Zobrazuje současně streamy RTSP nebo přímé streamy Hikvision SDK.
* **Výběr kvality streamu**: Klikněte pravým tlačítkem na dlaždici a vyberte **Hlavní tok** (nejvyšší kvalita) nebo **Podřízený tok** (nižší šířka pásma a zatížení). Všechny *Automatické* kamery můžete také globálně přepnout v *Nastavení → Dekódování a kvalita*.
* **Přizpůsobení videa a poměr stran (`Stretch` / `Fit` / `Fill`)**: Ovládejte, jak kanály kamery vyplňují jejich dlaždice na třech úrovních:
  * **Globálně** v *Nastavení → Uživatelské rozhraní* a *Nástroje rozvržení a mřížky*.
  * **Na kameru** v *Fotoaparátech se záznamem*.
  * **Na výřez** pomocí podnabídky **Poměr stran**, *Nastavení výřezu* nebo *Nástroje rozvržení a mřížky* (s tlačítkem **Resetovat výřezy** pro vymazání ručního přepsání výřezů, aniž by to ovlivnilo nastavení kamery na úrovni rekordéru), po kliknutí pravým tlačítkem myši.
* **Camera Search (`Ctrl+F` / `Ctrl+S`)**: Vyhledávání ve všech rekordérech a rozvrženích podle názvu nebo IP. Kliknutím na výsledek přejdete na jeho zobrazení a zvýrazníte dlaždici; výsledek můžete také přetáhnout přímo do libovolného výřezu.
* **Rychlé přepnutí na celou obrazovku (dvojité kliknutí)**: Poklepáním na libovolnou dlaždici kamery ji maximalizujete na celou obrazovku; znovu dvojitým kliknutím obnovíte mřížku.
* **Automatické skrytí horní lišty**: Připne nebo automaticky skryje horní lištu (konfigurovatelná výška spouštění v px, skrytí zpoždění v ms a průhlednost pozadí v *Nastavení → Uživatelské rozhraní*).
* **Multi-Monitor & Auxiliary Windows**: Otevřete nezávislá pomocná okna pomocí `Ctrl+N` nebo **Nového okna** (limit `0–3`). KVision si pamatuje cílový monitor každého okna (podle sériového čísla, názvu výstupu, modelu nebo indexu – včetně Linux Wayland / KDE KWin / GNOME), normální rozměry, polohu, stav (`windowed`/`maximized`/`fullscreen`), seznam otevřených pomocných oken a poslední načtené rozvržení každého pomocného okna po restartech. Kliknutím na **Resetovat pozice oken na výchozí** přesunete hlavní okno a všechna otevřená pomocná okna zpět na primární monitor současně bez přerušení živého vysílání.

### Překrytí ovládacích prvků pohledu
V pravém dolním rohu každé dlaždice fotoaparátu (vždy viditelné nebo při umístění kurzoru, v závislosti na nastavení uživatelského rozhraní) se nachází **jednotný segmentovaný panel akcí** (s nastavitelnou průhledností pozadí) obsahující až šest ovládacích prvků. V levém horním rohu lze také zobrazit stav připojení a **odznak dekódování GPU/CPU** (s volitelným ovladačem a odhadovanými detaily VRAM).

1. **Ikona fotoaparátu (snímek)**: Zachycuje snímek JPEG v nativním rozlišení (kvalita 98) přímo z dekodéru a bliká oranžově (`#ff7a00`) po dobu 1 sekundy.
2. **Ikona přehrávání (Archiv)**: Otevře `PlaybackWindow` pro danou kameru počínaje nakonfigurovaným posunem převíjení (*Nastavení → Přehrávání*).
3. **Ikona zakřivené šipky (Rychlé přehrávání / Minipřehrávač)**: Přehraje posledních 30 minut přímo na dlaždici fotoaparátu bez opuštění živého náhledu.
   * **Ovládací prvky**: Přehrát/Pozastavit, časové razítko a relativní posunutí (např. `-12:34`), interaktivní posuvník časové osy se zelenomodrými záznamovými segmenty, přepínání rychlosti (`1x`, `2x`, `4x`) a tlačítko Zavřít (`✕`).
   * **Přiblížení a posouvání**: V minipřehrávači funguje plně interaktivní přiblížení a posouvání prostředním kliknutím.
4. **Ikona 1:1 (Nativní měřítko)**: Zobrazuje video pixel po pixelu v jeho nativním rozlišení bez roztahování (při aktivaci je zvýrazněno jasně modrozelenou barvou).
5. **Ikona lupy (interaktivní zoom)**: Přetažením obdélníku digitálně přiblížíte oblast:
   * **Proporcionální zoom**: Podržením **Shift** při tažení uzamknete poměr stran 16:9.
   * **Posouvání přiblížení**: Podržte **prostřední tlačítko myši** a tažením posouvejte zvětšený obrázek (živě, archiv a minipřehrávač).
   * **Resetovat**: Kliknutím na červeně ohraničenou mínusovou lupu se vrátíte na celý snímek.
6. **Ikona se čtyřmi šipkami (ovládání PTZ)**: Zobrazuje se pouze u kanálů s podporou PTZ (automaticky testováno pomocí ISAPI `PTZCtrlProxy` / `PTZCtrl`; zůstane viditelné, pokud nelze schopnosti určit). Lze deaktivovat pro každý záznamník nebo kameru. Kliknutím přepnete pad PTZ na obrazovce:
   * **8směrný D-pad**: Stisknutím a podržením se posunete/nakloníte/pohybujete diagonálně; uvolnit zastavit.
   * **Volič rychlosti (uprostřed)**: `1–7` (výchozí `4`). Klikněte levým tlačítkem rychleji, pravým tlačítkem pomaleji.
   * **+ / −**: Optické přiblížení/oddálení při držení.
   * **Přetáhněte rukojeť a tlačítko Zavřít**: Přetažením rohové rukojeti přemístěte podložku (dvojitým kliknutím resetujete). Kliknutím na kruhové tlačítko zavření (`×`) v pravém horním rohu zastavíte pohyb, skryjete podložku a vrátíte zaměření klávesnice do výřezu.
   * **Klávesnice**: Klávesy se šipkami posouvají/naklánějí, když je držíte v režimu celé obrazovky, rozložení 1x1 nebo když je otevřená podložka PTZ (`Esc` zavře pad v zobrazení mřížky). Pohyb se automaticky zastaví při ztrátě zaostření, přepnutí zdroje nebo opuštění celé obrazovky.

---

## 5. Rozvržení obrazovky, Předvolby a Panel nástrojů

Spravujte uložená rozvržení na kartě **Předvolby** (ikona hvězdičky):
* **Vytvořit nové předvolby**: Přidejte vlastní rozvržení s libovolným počtem sloupců/řádků (např. 2x2, 3x3, 4x4).
* **Vlastní barva odznaku a režim dekódování**: Přiřaďte vlastní barvu odznaku a přepište **Dekódování videa (`Default` / `GPU` / `CPU`)** podle rozvržení.
* **Přiřazení a výměna kamer**: Přetáhněte kamery z *Recorder Cameras* nebo *Camera Search* do libovolného výřezu (nebo vyberte dlaždici a klikněte na **+**). Přetažením jednoho výřezu na jiný je zaměňte, nebo klikněte pravým tlačítkem na **Zaměnit výřezy**.

### Ovládací prvky horní lišty nástrojů
1. **Zavřít okno (červené ✕)**: Vyzve k potvrzení ukončení.
2. **Pin Bar**: Uzamkne viditelnou horní lištu nebo povolí automatické skrytí.
3. **Celá obrazovka**: Přepíná režim celé obrazovky.
4. **Minimize**: Minimalizuje okno a obnoví jeho předchozí stav.
5. **MOŽNOSTI**: Otevře levý boční panel (záznamníky, rozvržení, skupiny, nastavení, import/export, protokol změn, informace).
6. **NOVÉ OKNO**: Otevře pomocné okno pro více monitorů.
7. **SEARCH**: Otevře vyhledávání fotoaparátu (`Ctrl+F` / `Ctrl+S`).
8. **STAV NVR**: Otevření zeleného nebo pulzujícího červeného indikátoru zdraví `NvrStatusDialog`.
9. **ARCHIV**: Otevře okno Archiv přehrávání.
10. **MANUAL**: Otevře toto okno dokumentace.
11. **STATS**: Přepíná levý panel System Statistics.
12. **Lock Grid (Padlock)**: Uzamyká rozměry mřížky proti náhodným změnám.
13. **Tlačítka velikosti mřížky (1x1 až 9x9)**: Přepíná mezi 1 a 81 současnými dlaždicemi.
14. **Další možnosti (Hamburger Menu)**: Otevře `Layout & Grid Tools`.
15. **Tlačítka předvoleb / zobrazení a skupiny**: Dynamicky vykreslovaná tlačítka rozložení a skupin.

### Nástroje pro rozvržení a mřížku (`ToolsWindow`)
Aktualizované `ToolsWindow` zobrazuje záhlaví aktivního zobrazení, podporuje celou obrazovku pro pomocná okna a zavře se pomocí `Esc`:
1. **Odemknout panel nástrojů**: Bezpečnostní přepínač zabraňující náhodným úpravám.
2. **Custom Grid Division (`F2` / Hold)**: Stiskněte a podržte tlačítko velikosti mřížky nebo jej vyberte a stiskněte **`F2`** pro přeprogramování na vlastní asymetrické rozdělení (např. `2x3`, `1x4`).
3. **Poměr geometrie**: Vynutí **16:9** nebo **4:3** geometrii mřížky.
4. **Video Fit & Reset viewports**: Integrovaný volič `Stretch` / `Fit` / `Fill` a tlačítko **Reset viewports**.
5. **Režim dekódování podle rozvržení**: Přepínání aktivního rozvržení mezi *Výchozí*, *GPU* a *CPU*.
6. **Operace uzamčení mřížky a buňky**: Synchronizovaný přepínač uzamčení mřížky, **Sloučit zvýrazněné buňky** a **Rozdělit vybranou buňku**.

### Skupiny rozložení, skládací dokovací boxy a řazení drag-and-drop
Přepracovaný editor **Skupiny rozvržení** nabízí rozvržení se dvěma sloupci s **živým náhledem horní lišty**, řazením přetažením, oddělovači a jasnými přepínači **Skrytý / Pouze skupina / Zapnuto**.

#### Vytváření, přejmenování a mazání skupin
1. Otevřete Možnosti (**{ICON:options}**) a vyberte **Skupiny rozvržení** (pod **Předvolby**).
2. Do pole **Název nové skupiny...** zadejte název a klikněte na **Vytvořit skupinu** (nebo stiskněte **Enter**).
3. Kliknutím na pole názvu skupiny ji přejmenujte a potvrďte **Enter**.
4. Ikona koše odstraní pouze skupinu (rozvržení zůstane nedotčeno). **Rozpustit skupinu** odstraní všechny skupiny najednou.

#### Přiřazení rozvržení a "Zobrazit také jako neseskupené"
* Jakékoli rozvržení (**Vlastní**, **NVR View** nebo **NVR Grid**) může patřit do jedné nebo více skupin.
* Zapnutím možnosti **Zobrazit také jako neseskupené** zůstane kromě členství ve skupině nezávislé tlačítko pro toto rozvržení na horní liště.

#### Sbalené tlačítko vs. rozbalený rámeček
* **Sbaleno**: Shoduje se s výškou tlačítka standardního zobrazení a zobrazuje název skupiny velkými písmeny (plus název aktivního zobrazení pod ním, když je aktivní zobrazení členů).
* **Expanded**: Plynule se animuje do ohraničeného kontejneru s ikonou špendlíku, šipkou sbalení (`▾`) a tlačítky pro všechna přiřazená zobrazení.

#### Připnutí a „ve výchozím nastavení sbaleno“ ({ICON:pin})
* **Připnuto vertikálně (vypnuto)**: Zůstane roztažené, dokud jej ručně nesbalíte.
* **Sbaleno ve výchozím nastavení (zapnuto)**: Automaticky se sbalí, když kliknete mimo, přesunete se z horní lišty, skryjete horní lištu nebo rozbalíte jinou automaticky sbalenou skupinu.

#### Řazení drag-and-drop a oddělovače přerušení řádků (`↵`)
* Přetažením dlaždic vodorovně v **pořadí horní lišty** uspořádáte neseskupené pohledy, skupiny a oddělovače.
* Kliknutím na **Přidat oddělovač** vložte značku `↵ New line` (při rozbalení sousedních skupin rozdělí řádky).
* Všechny změny se živě synchronizují mezi hlavními a pomocnými okny bez přerušení toku videa.

---

## 6. Panel statistiky systému (Statistika systému)

Vysune se z levého okraje živého náhledu pro sledování stavu počítače a zatížení aplikací:
* **Dvouřádkové grafy (celkový systém vs. KVision)**:
  * **CPU**: Celkové využití CPU systému spolu s využitím CPU vlastním procesem KVision.
  * **GPU / VRAM**: Zatížení jádra grafické karty a využití VRAM (celkový systém vs. KVision), plus aktivní sloty GPU. Podporuje vyhrazené GPU (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) a **integrované GPU** (Intel `i915`/`xe`, AMD APU, sdílená paměť GPU Windows).
  * **RAM**: Využití paměti `kvision` a podřízených procesů.
  * **Síť**: Skutečná příchozí přenosová rychlost ve všech aktivních živých, archivních a stahovacích relacích.
* **Vícevláknové (`StatsWorker`)**: Shromažďování dat probíhá ve vyhrazeném vláknu, aby se zabránilo poklesu snímků videa.
* **Pin Toggle**: Kliknutím na **Ponechat otevřené** (ikona špendlíku) uzamknete rozbalený panel.

---

## 7. Přehrávání Archiv Player

Otevřete pomocí ikony přehrávání/archiv na libovolné kameře nebo rekordéru a prohlédněte si synchronizované nahrávky Hikvision napříč více kanály.

### Časová osa a ovládací prvky:
* **Konfigurovatelný posun vzad**: Otevření přehrávání archivu z živého náhledu přeskočí zpět o posunutí nakonfigurované v *Nastavení → Přehrávání* (`playbackOffsetSeconds`).
* **Konfigurovatelné výchozí časové rozpětí**: Nastavte výchozí viditelnou dobu trvání časové osy (`playbackTimelineHours`) v *Nastavení → Přehrávání*.
* **Pozastavit velké mřížky v archivu**: Povolte `pauseLargeGridsOnArchive` (s prahem kamery) pro pozastavení těžkých živých mřížek při prohlížení archivních záběrů.
* **Navigace a zoom**: Přetáhněte časovou osu doleva/doprava pomocí myši a plynule přibližujte pomocí rolovacího kolečka.
* **Zkratky rychlého přiblížení**: Kulatá tlačítka **1h**, **8h** a **24h** plus ikona **Střed (nitkový kříž)**.
* **Navigace podle data**: **<** (previous day), **>** (následující den), **Kalendář**, **Obnovit** (vymaže mezipaměť a opakované dotazy) a **Dnes**.
* **Skoky rychlosti a videorekordéru**: **1x**, **2x**, **4x** rychlosti přehrávání a tlačítka skoku **15**, **45**, **60** sekund.
* **Sloupce dostupnosti a automatické sledování**: Barevné pruhy zobrazují zaznamenané segmenty na disku. Červená přehrávací hlava je nepřetržitě sledována a automaticky se vycentruje při ukončení zobrazení (pozastaveno při ručním přetahování).

### Postranní panel archivační kamery
Zobrazí seznam všech aktivních (nezakázaných) kanálů napříč nakonfigurovanými rekordéry:
* **Add & Swap (Drag & Drop nebo Click)**: Klikněte na kanál (nebo jeho tlačítko **+**) nebo jej přetáhněte do libovolného slotu hráče, aniž byste přerušili běžící hráče. Přetáhněte hráče mezi sloty a vyměňte je.
* **Kontextová nabídka**: Kliknutím pravým tlačítkem na slot přepnete hlavní/podřízený stream nebo zavřete přehrávač.

---

## 8. Stahování nahrávek (Downloader)

Export vybraných rozsahů nahrávek přímo do MP4 z okna Playback Archive:
1. Klikněte na ikonu stahování (šipka dolů) pro fotoaparát.
2. Vyberte počáteční a koncový časový rozsah.
3. Vyberte cílovou cestu.
4. Klikněte na **Stáhnout**.

### Pokročilé funkce stahování:
* **Sekvenční stahování segmentů (části 1 GB)**: Automaticky rozděluje dlouhé rozsahy na segmenty ~1 GB a stahuje je/remuxuje je postupně prostřednictvím dočasných `.pspart` souborů do `.mp4`.
* **Dešifrování za běhu (BETA šifrování streamu)**: Záznamníky s nakonfigurovaným `streamKey` automaticky dešifrují a vydávají přehrávatelné `.mp4` soubory.
* **Vlastní dočasná složka ke stažení (`Default` / `Custom`)**: Vyberte vyhrazený adresář pro dočasné soubory `.pspart` v *Nastavení → Ukládání* – ideální pro jednotky USB, sdílené složky NAS nebo složky synchronizované s cloudem.
* **Vizualizace celkového postupu**: Zobrazuje aktuální postup dílu i celkové procento napříč všemi segmenty.
* **Filename IP Cleaning**: Automaticky odstraňuje IP adresy rekordéru z názvů souborů videa a snímků (např. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Pokročilá nastavení a přizpůsobení v okně Možnosti

Postranní panel Možnosti je uspořádán do přehledných hlavních záložek a podzáložek (*Viewport Details* a *Layout & Grid Tools* se otevírají kontextově kliknutím pravým tlačítkem nebo hamburgerovou nabídkou):

### 1. Záznamníky (ikona serveru)
Kompletní správce připojení Hikvision NVR/DVR včetně portů SDK/HTTP/RTSP, Stream Key, přepínání PTZ, obnovení rozvržení a správy kamery s neaktivním přepínáním kanálů (viz část 3).

### 2. Předvolby / zobrazení (ikona hvězdičky)
Vytvořte uložená rozvržení mřížky, změňte pořadí pomocí **přetažení**, přepněte viditelnost horní lišty, vyberte **barvu odznaku** a přepište **Dekódování videa (`Default` / `GPU` / `CPU`)** pro každé rozvržení.

#### 2a. Skupiny rozložení (v části Předvolby)
Dvousloupcový editor s živým náhledem horního pruhu: sbalitelné orámované skupiny, **Sbaleno ve výchozím nastavení** / výchozí nastavení špendlíku, **Zalomení řádku** (`↵`) oddělovače, přepínání *Skryté / Pouze skupina / Na pruhu* a řazení přetažením (viz část 5).

### 3. Nastavení (ikona ozubeného kola)
* **Obecné**:
  * **Povolit spuštění více instancí aplikací** (ve výchozím nastavení režim jedné instance).
  * **Limit pomocného okna** (`0–3`).
  * **Zapamatujte si pozice oken, monitory a otevřená okna po restartu** (`rememberWindowPlacement`).
  * **Zapamatujte si načtený pohled v pomocných oknech po restartu** (`rememberAuxiliaryLayouts`).
  * **Resetovat pozice oken na výchozí** – přesune hlavní okno a všechna otevřená pomocná okna zpět na primární monitor bez přerušení živého vysílání.
  * **Generujte úplné protokoly diagnostiky** (`kvision_diagnostic.log`) — lze také přepínat živě bez restartu z webového rozhraní.
  * **Automaticky kontrolovat aktualizace** (každých 12 hodin), **Ztlumit pulzující záři aktualizace** a **Vlastní kanál aktualizací** (`updateChannel`).
* **Camera Station**:
  * **Zabránění spánku počítače při otevřeném KVision** (ve výchozím nastavení povoleno).
  * **Zabraňte zatemnění obrazovky a spořiči obrazovky při otevřeném KVision** (ve výchozím nastavení povoleno; v systému Linux automaticky znovu získá inhibitory D-Bus, pokud se služby desktopu spustí pozdě nebo se restartují).
  * **Spustit KVision na celou obrazovku, když se přihlásím** (Linux XDG autostart mimo Flatpak; klíč registru Windows `HKCU\...\Run`; ve výchozím nastavení zakázáno).
* **Zvuk**:
  * **Zcela zakázat zvuk**.
  * **Maximalizace fotoaparátu na celou obrazovku nezapne zvuk**.
* **Sledování stavu NVR (`NvrMonitoring`)**:
  * Individuální přepínání pro chyby offline/přihlášení, přetížení CPU (>85 %), hardwarové poruchy rekordéru, chyby HDD, neformátované disky a plné disky bez přepisování smyčky.
* **Přehrávání**:
  * Výchozí posun převíjení (`playbackOffsetSeconds`), výchozí rozsah časové osy (`playbackTimelineHours`) a **Pozastavení živého zobrazení na velkých mřížkách, když je otevřený archiv** (`pauseLargeGridsOnArchive` + práh).
* **Úspora**:
  * Výchozí cesta ke snímkům, výchozí cesta k nahrávkám a **Složka dočasného stahování (`Default` / `Custom`)** pro soubory `.pspart`.
* **Konfigurace systémových médií (FFmpeg)**:
  * Globální výchozí možnosti FFmpeg pro nové kamery (doporučeno: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) a tlačítko **Aktualizovat všechny kamery**.
  * > [!TIP]
  * > Na starších konfiguracích změňte `-analyzeduration 0` na `-analyzeduration 100000` (0,1 s), aby se kamery bez zvukových stop nezastavily po 5sekundový časový limit FFmpeg.
  * `-fflags nobuffer` snižuje latenci, ale může koktat na nestabilních linkách; `-flags low_delay` zrychluje vykreslování, ale při rychlém pohybu může rozmazávat toky B-snímků.
  * Zaškrtněte **"Ignorovat globální nastavení FFmpeg"** v jednotlivém dialogovém okně Nastavení výřezu, abyste danou dlaždici vyloučili z hromadných aktualizací.
* **Jazyk**: Výchozí nastavení systému plus **22 dalších jazyků** (celkem 23 národních prostředí).

#### 3a. Uživatelské rozhraní (v části Nastavení)
* **Nastavení kontextové nabídky (9 přepínačů)**: Povolit nabídku po kliknutí pravým tlačítkem, Povolit výměnu výřezů, Povolit *Odebrat kameru*, Povolit *Přejmenovat*, Povolit změnu nastavení výřezu, Povolit *Výběr streamu*, Povolit změnu poměru stran výřezu (*Přizpůsobit video*), Povolit sloučení a rozdělení výřezů a Povolit *Přidat kameru*.
* **Video Fit**: Globální režim `Stretch` / `Fit` / `Fill` a tlačítko **Resetovat výřezy**.
* **Překryvné vrstvy ve výřezu**: Stav kanálu (vlevo nahoře), informace o kameře (vlevo dole), **detaily dekódování v odznaku**, ovládací ikony pouze při umístění kurzoru, informační pole pouze při umístění kurzoru, **velikost písma odznaku výřezu (`viewportBadgeFontSize`)** a **průhlednost pozadí pruhu akcí a hlasitosti (`0%–100%`)**.
* **Horní lišta a chování okna**: Ve výchozím nastavení zobrazovat horní lištu, **výška spouštěče po najetí myší (px)**, **skrýt zpoždění (ms)**, **průhlednost pozadí horní lišty (`0%–100%`)**, skrýt kurzor myši na celou obrazovku a **zakázat animaci přiblížení výřezu**.

#### 3b. Dekódování a kvalita (v části Nastavení)
Hardwarová akcelerace je **přísně volitelná** — KVision výchozí dekódování CPU:
* **Dekódování videa (GPU / CPU)**:
  * Globální režim: `CPU` (výchozí) nebo `Auto (GPU)`.
  * Automatické rozvržení prahové hodnoty kamery (`maxGpuStreams`) a sdílený souběžný **limit slotu GPU (`1–64`, `maxGpuSlots`)** ve všech oknech (živé změny se plynule vyvažují po 300 ms).
  * **Priorita celé obrazovky** a automatická **ochrana VRAM / RAM** (NVML, Linux DRM sysfs, Windows DXGI) s 30sekundovým jističem ovladače a indikátorem stavu `VRAM limit`.
  * **Povolit dekódování GPU v pomocných oknech** a **Zobrazit podrobnosti o dekódování ve výřezu**.
  * Přepisy podle rozvržení (*Výchozí / GPU / CPU*).
* **Profil výkonu (slabý hardware)** (nezávislý na dekódování CPU/GPU):
  * **Normální (Full)**: Nativní rozlišení, plynulé škálování, neomezené FPS (výchozí).
  * **Eco (Smooth)**: Konfigurovatelná mřížka FPS cap (`5 / 8 / 10 / 12 / 15`), přeskakování B-snímků, inteligentní downscaling toků širších než `960 px` na `640 px` (běžné dílčí toky zůstávají nedotčené) a deaktivované vyhlazování mřížky.
  * **Ultra-Eco (klíčové snímky)**: Klíčové snímky pouze na mřížkách s více než 4 kamerami.
  * Plná nativní kvalita a FPS se automaticky obnoví na celou obrazovku, režim 1:1 a rychlé přehrávání.
* **Pozastavení dekódování a vykreslování videa, když je okno minimalizováno**: Pozastavení pro jednotlivá okna ve Windows, X11 a Wayland/KWin při zachování připojení RTSP.
* **Global Camera Stream**: Přepínejte všechny *Automatické* kamery globálně mezi `Auto`, `Main stream` a `Sub-stream` (manuálně připnuté kamery si ponechávají svůj výběr).

#### 3c. Dálkové ovládání — LAN WebUI (v Nastavení)
Vestavěný webový ovládací panel místní sítě (**ve výchozím nastavení vypnuto**):
* **Protokol a zabezpečení**: Výchozí hodnota je **HTTPS (TLS 1.2+)** s automaticky vygenerovaným certifikátem s vlastním podpisem (nebo vlastním `.crt`/`.key`), ověřováním HTTP Digest, konfigurovatelným názvem pracovní stanice a portem (výchozí `8787`).
* **Schopnosti webového rozhraní**:
  * Ovládání jednotlivých oken pro hlavní a každé pomocné okno (přepínač rozvržení, celá obrazovka, otevření/zavření pomocných oken, 3sekundové překrytí **Identifikace monitorů**, přepínání umístění/zobrazení perzistence, resetování pozic okna).
  * **Živý náhled mřížky**: Podporuje až `9×9` (81 kamer), snímky na vyžádání se zachováním poměru stran a `Video fit` a přepínač **Skrýt odznaky**.
  * Vzdálený GPU/CPU, limity slotů, výkonnostní profil, velikost písma odznaku, překryvné prvky a ovládací prvky kontextové nabídky.
  * Dvouřádkové statistické grafy v reálném čase (CPU/GPU/VRAM/RAM/síť).
  * **Modální stav NVR** (podrobnosti o chybě, ztlumení pro jednotlivé rekordéry, *Zkontrolovat nyní*).
  * **Správce záloh (`ConfigBackup`) & Export/Import**: Zjistí `backups/` a `KVision.conf.bak`, vytvoří nové zálohy (`0600`), podporuje místní obnovu a import na straně hostitele s **povinnou bezpečnostní zálohou** a **dvojím potvrzením**. Stahování vyžaduje **HTTPS** a nabízí **žádná hesla** (redigování hesel WebUI/hashe, hesel NVR, `streamKey` a přihlašovacích údajů URL RTSP) nebo **plné** (po bezpečnostním varování).
  * Živé **Přepínání diagnostického protokolování** a stahování protokolu, **Prohlížeč protokolu auditu** pouze pro čtení, kontrola aktualizací a vzdálený restart.
* **Řízení přístupu IP (pouze počítač/CLI, výchozí odepřeno)**: Ve výchozím nastavení umožňuje privátní sítě LAN (RFC 1918) a localhost. Podporuje jednotlivé IP adresy, podsítě CIDR a rozsahy IPv4 (seznam blokovaných vždy přepíše seznam povolených), živý tester IP, varování veřejnosti/zástupných karet a nedávno zablokované adresy IP jediným kliknutím *+ Povolit*.
* **30denní protokol auditu (`remote_audit.jsonl`)**: Trvalý protokol přihlášení, uzamčení, blokovaných IP adres, událostí serveru a akcí webového rozhraní pouze pro vlastníka s filtrováním kategorií (*Vše / Přihlášení / Akce / Blokováno*) a vyhledáváním. Uchování (výchozí `30` dny, rozsah `1–3650`) je záměrně upravitelné pouze prostřednictvím `KVision.conf` nebo CLI.

### 4. Import / Export (ikona zálohy)
Přeneste kompletní konfigurace (`KVision.conf` / `KVision.ini`) mezi Linuxem a Windows s automatickou dezinfekcí cest, nekompatibilním vyčištěním cesty ke složce/certifikátu TLS, bezpečnostní zálohou před importem a informací o cestě k aktivnímu konfiguračnímu souboru.

### 5. Protokol změn (Ikona dokumentu/hodin)
Interaktivní historie vydání verzí KVision, nové funkce a opravy chyb.

### 6. O (ikona informací)
Informace o verzi, poděkování autorů, původní poděkování `cctv-viewer`, odkazy na GitHub/podporu a odkazy na užitečné skripty úložiště pod `tools/`.

---

## 10. Klávesové zkratky a ovládání myší

### Klávesové zkratky:
| Klávesa / zkratka | Akce |
|---|---|
| **F** / **F11** | Přepnout režim celé obrazovky. |
| **M** | Ztlumit / zapnout zvuk (aktivní kamera se zvukem). |
| **Plocha** | Přehrát / Pozastavit v okně Archiv přehrávání. |
| **Alt + 1** až **Alt + 9** | Přepněte na předvolbu/index rozvržení 1 až 9. |
| **Alt + šipka doleva** | Přepnout na předchozí předvolbu/rozvržení. |
| **Alt + šipka vpravo** | Přepnout na další předvolbu/rozvržení. |
| **Šipky (nahoru/dolů/vlevo/vpravo)** | Procházejte aktivní výběr mezi výřezy kamery. |
| **Shift + klávesy se šipkami** | Vyberte více sousedních výřezů (např. pro sloučení buněk). |
| **Ctrl + F** / **Ctrl + S** | Otevřít / přepnout Vyhledávání fotoaparátu. |
| **Ctrl + N** | Otevřete nové pomocné okno. |
| **Ctrl + Q** | Ukončete KVision (s výzvou k potvrzení). |
| **F2** | Upravte vlastní rozdělení mřížky v *Nástrojích rozvržení a mřížky*. |
| ***+** / ***-** | Optické přiblížení/oddálení (kamery Hikvision s podporou PTZ). |
| **Šipky** (celá obrazovka / 1x1 / otevřený pad PTZ) | Kamery Hikvision s možností otáčení/naklápění PTZ při držení; uvolnit zastavit. |
| **Shift** (přetáhněte rámeček) | Uzamkněte poměr stran 16:9 během interaktivního zoomu. |
| **Esc** | Ukončete celou obrazovku / zrušte aktivní dialogy, zavřete PTZ pad, *Options/Settings*, *Recorder Cameras* nebo *Layout & Grid Tools*. |

### Interakce s myší:
* **Levé tlačítko myši**:
  * **Dvakrát klikněte** na dlaždici fotoaparátu, abyste ji maximalizovali na celou obrazovku; znovu dvojitým kliknutím obnovíte mřížku.
  * Přetáhněte časovou osu v archivu přehrávání pro plynulou navigaci.
* **Střední tlačítko myši (kliknutí kolečkem a tažení)**:
  * Posouvejte digitálně zvětšené video (živě, archiv a minipřehrávač).
* **Pravé tlačítko myši (kontextová nabídka)**:
  * Otevře rychlé akce pro dlaždici, na kterou jste klikli (odebrat, přejmenovat, přidat kameru, výběr hlavního/podřízeného toku, poměr stran, sloučení/rozdělení, nastavení výřezu).
* **Rolovací kolečko myši**:
  * Přibližte časovou osu v archivu přehrávání.

---

## 11. Pořizování snímků a konfigurace cesty

Zachyťte vysoce kvalitní snímky z libovolného výřezu v živém náhledu nebo archivu přehrávání.

### Pořizování snímků:
1. Klikněte na překryvnou ikonu kamery v pravém dolním rohu libovolného výřezu.
2. Snímek je uložen jako JPEG (kvalita 98 — prakticky bezeztrátový).
3. Ikona fotoaparátu zabliká oranžově (`#ff7a00`) po dobu 1 sekundy pro potvrzení.
4. **Plné rozlišení**: Snímky archivu jsou pořizovány v plném nativním rozlišení dekodéru streamu bez ohledu na velikost dlaždice nebo měřítko zobrazení.

### Ukládání konfigurací cest:
1. Přejděte do **Nastavení** (ikona ozubeného kola).
2. V části **Ukládání** nakonfigurujte:
   * **Výchozí cesta snímků**: Složka pro snímky (výchozí je složka Obrázky OS, např. `Pictures/CCTV`).
   * **Výchozí cesta k nahrávkám**: Složka pro stažené klipy MP4 (výchozí složka OS Videos, např. `Videos/CCTV`).
   * **Složka pro dočasné stažení (`Default` / `Custom`)**: Složka pro dočasné soubory `.pspart` vytvořené během exportu MP4.
3. Kliknutím na `...` se otevře výběr složky nativního OS.
4. **Chování tlačítka prohlížeče**: Otevře se na nakonfigurované cestě, pokud existuje; jinak se vrátí zpět do vašeho domovského adresáře.

### Nastavení uživatelského rozhraní (UI):
1. Přejděte do **Nastavení → Uživatelské rozhraní**.
2. Přizpůsobte překrytí dlaždic a čitelnost:
   * **V levém horním rohu zobrazit stav kanálu** (výchozí povoleno).
   * **Zobrazit informace o fotoaparátu v levém dolním rohu** (výchozí povoleno).
   * **Zobrazit podrobnosti o dekódování v odznaku výřezu** (výchozí vypnuto) – zobrazí ovladač GPU/CPU a odhadovanou VRAM.
   * **Zobrazit ovládací ikony pouze při umístění kurzoru** (výchozí povoleno).
   * **Zobrazovat informační pole pouze při najetí myší** (výchozí vypnuto).
   * **Velikost písma odznaku Viewport** a **Průhlednost pozadí pruhu akcí a hlasitosti** (`0%–100%`).

---

## 12. Bezhlavé dálkové ovládání CLI a kontrola verze (SSH / konzole)

KVision obsahuje režim bezhlavé konzoly, který běží **bez desktopového zobrazovacího serveru (`DISPLAY` / Wayland)**, takže je ideální pro správu pracovní stanice s kamerou přes SSH. Komunikuje s běžící instancí desktopu přes uživatelsky vymezený lokální IPC soket (`kvision-ctl-<hash>`) — v Linuxu je `libPlayCtrl.so` líně načten, takže výstup stdout a `--json` neobsahuje žádný `XOpenDisplay` šum.

### Základní příkazy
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

### Společné možnosti

* `-c, --config <path>` — zacílit na vlastní soubor `KVision.conf` / `KVision.ini`.
* `--demo` — cíl na izolovanou instanci režimu `--demo`.
* `--json` — výstup strojově čitelného JSON (funguje čistě s `jq`).
* `--require-running` — ukončení s chybou, pokud není spuštěna žádná odpovídající instance KVision.
* `-u, --user <name>` — Uživatelské jméno HTTP Digest.
* `--password-prompt` / `--password-stdin` — zadejte heslo bezpečně, aniž byste jej nechali v historii shellu nebo `ps` (min. 8 znaků).
* `-p, --port <1024-65535>` — Naslouchací port WebUI (výchozí `8787`).
* `--https` / `--http` – poskytovat přes TLS 1.2+ (výchozí) nebo prostý HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — použijte vlastní soubory certifikátů/klíčů PEM nebo znovu vytvořte certifikát s automatickým podpisem.
* `--station-name <name>` — název vlastní pracovní stanice zobrazený v záhlaví WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — přepíná RFC 1918 LAN a localhost přístup.
* `--allow-ip <rules>` / `--block-ip <rules>` — Seznam povolených a blokovaných v rozsahu IP/CIDR/IPv4 (seznam blokovaných vždy přepíše seznam povolených).
* `--audit-retention <days>` — období uchování protokolu auditu (`1–3650` dnů).

### Záložní a bezpečnostní poznámky offline

* **Když KVision neběží**, `kvision remote enable|config|disable` ověří všechny vstupy a uloží je offline do `KVision.conf` (včetně Digestu `passwordHash`), aby se automaticky použily při příštím spuštění. Chcete-li vyžadovat živou instanci, předejte `--require-running` v automatizačních skriptech.
* **Když běží KVision**, aktualizace se použijí okamžitě a synchronizují se živě do *Nastavení → Vzdálené ovládání*, pokud je otevřené okno Nastavení.
* **Vlastnictví uživatele**: Místní soket IPC je omezen na stejného uživatele operačního systému, který používá KVision na ploše. Pokud se připojujete přes SSH jako `root`, spusťte `sudo -u <desktop-user> kvision remote ...`.
* Funguje identicky se zabalenými binárními soubory a soubory `.AppImage` (použijte úplnou cestu k `.AppImage`, pokud není v `$PATH`).
