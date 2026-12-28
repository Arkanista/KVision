# Manual de utilizare pentru KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Suport KVision:** Dacă găsiți acest software util și vă face plăcere să îl utilizați, puteți sprijini dezvoltarea lui [cumpărându-mi o cafea](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Acest manual de instrucțiuni a fost tradus și formatat automat cu ajutorul Inteligenței Artificiale (AI).

**KVision** este o aplicație desktop avansată de clasă VMS (Video Management System) concepută pentru vizionarea simultană a fluxurilor video live (RTSP/ONVIF) și integrarea cu înregistratoarele Hikvision NVR/DVR (atât în modul Live, cât și în modul arhivare Redare).

Programul a fost optimizat pentru stabilitate, funcționare lină (60 FPS) și consum minim de resurse de sistem.

---

## Cuprins
1. [Descrierea acțiunilor butoanelor](#1-description-of-button-actions)
2. [Instalare și lansare](#2-installation-and-launching)
3. [Gestionarea înregistratoarelor NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Suprapuneri Live View și Viewport](#4-live-view-and-viewport-overlays)
5. [Aspecte de ecran, presetări și bară de instrumente](#5-screen-layouts-presets-and-toolbar)
6. [Panoul de statistici de sistem (statistici de sistem)](#6-system-statistics-panel-system-stats)
7. [Player arhivă redare](#7-playback-archive-player)
8. [Descărcare înregistrări (Descărcare)](#8-downloading-recordings-downloader)
9. [Setări avansate și personalizare în fereastra Opțiuni](#9-advanced-settings-and-customization-in-options-window)
10. [Comenzi rapide de la tastatură și comenzi ale mouse-ului](#10-keyboard-shortcuts-and-mouse-controls)
11. [Realizarea de instantanee și configurarea căii](#11-taking-snapshots-and-path-configuration)
12. [Comandă de la distanță CLI fără cap și inspecție versiuni (SSH / Consolă)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Descrierea acțiunilor butoanelor

Această secțiune descrie semnificația tuturor pictogramelor și butoanelor utilizate în aplicație.

### Bara de instrumente de sus
* {ICON:quit} **Închide fereastra**: solicită confirmare și iese curat din aplicație.
* {ICON:pin} **Pin Bar**: Blocează bara de sus extinsă sau îi permite să se ascundă automat când indicatorul pleacă.
* {ICON:fullscreen} **Ecran complet**: Comută modul ecran complet pentru fereastra activă.
* {ICON:minimize} **Minimizare**: Minimizează fereastra la bara de activități a sistemului.
* {ICON:options} **Opțiuni**: deschide sau închide panoul lateral cu recordere, machete, setări și instrumente.
* {ICON:new_window} **Fereastră nouă**: Deschide o fereastră auxiliară independentă pentru vizualizarea camerei cu mai multe monitoare.
* {ICON:search} **Căutare cameră (`Ctrl+F` / `Ctrl+S`)**: deschide căutarea rapidă a camerei după nume sau IP în toate aparatele de înregistrare și machete.
* {ICON:nvr_status} **Stare de sănătate a NVR**: indicator de monitorizare verde (OK) sau roșu intermitent (eroare) - faceți clic pentru a deschide `NvrStatusDialog`.
* {ICON:archive} **Arhivă**: Deschide fereastra Arhivă de redare.
* {ICON:instructions} **Manual**: Deschide această fereastră de manual de utilizare.
* {ICON:stats} **Statistici**: Comută panoul de monitorizare a sistemului din stânga (CPU, RAM, GPU, VRAM, Rețea).
* {ICON:lock} **Blocare grilă**: previne editarea sau redimensionarea accidentală a grilei camerei.
* {ICON:hamburger} **Mai multe opțiuni**: deschide instrumente avansate de aspect și grilă (raport aspect, decodare, îmbinare asimetrică a celulelor).

### Suprapuneri pentru fereastra de vizualizare (Camere)
* {ICON:snapshot} **Instantaneu**: Captează un cadru JPEG cu rezoluție completă direct din decodor.
* {ICON:play} **Arhiva camerei**: Deschide redarea arhivei pentru camera respectivă cu decalajul de derulare configurat.
* {ICON:quick_play} **Redare rapidă (mini-player)**: Redă ultimele 30 de minute direct în interiorul camerei fără a părăsi Live View sau a deschide fereastra completă a arhivei.
* {ICON:grid_1x1} **Mod 1:1**: afișează videoclipul la rezoluția sa nativă de pixeli, fără întindere.
* {ICON:zoom_in} **Zoom In**: Activează zoom-ul interactiv pentru marcaj. Țineți apăsat `Shift` în timp ce trageți pentru a bloca un raport de 16:9. Țineți apăsat și trageți butonul din mijloc al mouse-ului pentru a deplasa vizualizarea mărită.
* {ICON:zoom_out} **Resetează zoom**: iese din zoom digital și restabilește cadrul complet al camerei.
* {ICON:ptz} **Control PTZ**: Deschide D-pad cu 8 direcții de pe ecran, selector de viteză (`1–7`), zoom optic (`+` / `−`), mâner de tragere și butonul de închidere (`×`) pentru camerele Hikvision compatibile cu PTZ.
* {ICON:speaker_unmute} **Mute Audio**: indică sunetul activ; faceți clic pentru a dezactiva sunetul.
* {ICON:speaker_mute} **Activează sunetul**: indică sunetul dezactivat; faceți clic pentru a activa sunetul.

### Fereastra Arhivă Redare

**Bara de sus:**
* {ICON:close} **Închidere**: Închide fereastra Arhiva Redare.
* {ICON:pin} **Pin Bar**: blochează bara de sus extinsă sau permite ascunderea automată.
* {ICON:fullscreen} **Ecran complet**: Comută modul ecran complet.
* {ICON:sidebar} **Afișare/Ascunde bara laterală**: Comută bara laterală a camerei și a listei de înregistratoare.
* {ICON:timeline_show} / {ICON:timeline_hide} **Afișare/Ascunde cronologia**: Comută între cronologia de jos și comenzile de navigare.
* {ICON:video_folder} **Folder Videos**: Deschide folderul de sistem care conține clipuri MP4 descărcate.
* {ICON:photo_folder} **Snapshots Folder**: Deschide folderul de sistem care conține instantanee salvate.
* Butoanele grilă `1x1`, `1x2`, `2x1`, `2x2`: Comutați redarea simultană între 1, 2 (orizontal/vertical) sau 4 camere.

**Bara de jos și cronologie:**
* {ICON:prev_day} **Ziua anterioară**: trece la înregistrările din ziua precedentă.
* {ICON:calendar_select} **Selector de date (Calendar)**: Deschide un calendar interactiv pentru a alege o dată.
* {ICON:next_day} **Ziua următoare**: trece la înregistrările din ziua următoare.
* {ICON:today} **Astăzi**: trece direct înapoi la înregistrările de astăzi.
* {ICON:refresh_recordings} **Reîmprospătează înregistrările**: șterge memoria cache și interogează din nou reportofonul pentru segmentele disponibile.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Mărire cronologie**: setează intervalul de cronologie vizibil la 1 oră, 8 ore sau 24 de ore.
* {ICON:timeline_center} **Centrare cronologie**: Centrează vizualizarea cronologiei pe capul de redare curent.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Viteza de redare**: Comută între viteza de 1x, 2x și 4x.
* {ICON:download} **Descărcare**: Deschide instrumentul de export de înregistrare pentru a salva un clip pe disc.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Salt înapoi**: derulează înapoi cu 60, 45 sau 15 secunde.
* {ICON:play} / {ICON:pause} **Redare/Pauză**: Pornește sau întrerupe redarea arhivei.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Sări înainte**: trece înainte cu 15, 45 sau 60 de secunde.

**Alte pictograme de diagnosticare și control:**
* {ICON:calendar} **Calendar**: acțiuni legate de calendar.
* {ICON:clock} **Ora**: navigare în timp și selectare interval.
* {ICON:zoom} **Scală**: mărirea vizualizărilor și cronologiei.
* {ICON:timeline_toggle} **Comutare cronologie**: vizibilitate și reîmprospătare cronologie.
* {ICON:trash} **Șterge**: elimină în siguranță recorderele sau layout-urile configurate.
* {ICON:warning} **Avertisment**: notificări importante de sistem și dialoguri de confirmare.

---

## 2. Instalare și Lansare

Pachetele prefabricate pentru toate platformele acceptate sunt publicate pe [Versiuni GitHub](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installer:** Descărcați și rulați `KVision-windows-x64-setup.exe`.
* **Portabil:** Extrageți `KVision-windows-x64.zip` în orice folder și rulați `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Pentru a instala din pachetul pre-construit:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Aceasta instalează aplicația, lansatorul `.desktop` și bibliotecile Hikvision SDK sub `/usr/lib/kvision`.

### Debian / Ubuntu (`.deb` preconstruit)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux portabil (AppImage)
Faceți executabil și rulați (actualizările delta sunt acceptate prin fișierul `.zsync` însoțitor):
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

### Construire din sursă (Linux)
Dacă preferați să construiți manual:

1. Instalați dependențe de build și runtime. Pe Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configurați cu CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compila:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Instala:
   ```bash
   sudo cmake --install build
   ```

### Construind pe Ubuntu / Debian (și derivate)

#### Opțiunea A: Script de instalare rapidă (recomandat)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opțiunea B: Construire manuală pas cu pas
1. Activați depozitul `universe` (necesar pe Ubuntu 22.04 / 24.04 pentru pachetele multimedia Qt5) și instalați dependențe:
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
2. Configurați și construiți:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Instala:
   ```bash
   sudo cmake --install build
   ```

### Lansare și steaguri CLI utile
Lansați KVision din meniul aplicației sau rulând:
```bash
kvision
```

Semnale comune de pornire:
* `--full-screen` — porniți imediat în modul ecran complet (utilizat și de pornire automată de conectare).
* `-c, --config <path>` — utilizați un fișier de configurare personalizat `KVision.conf` / `KVision.ini`.
* `--verbose` — imprimă jurnalele de diagnosticare detaliate pe consolă (`[PTZ]`, GPU, WebUI etc.).
* `--demo` — lansați modul Demo izolat cu camere virtuale și simulare PTZ (nu atinge configurația dvs. reală).
* `--auxiliary` — steag intern folosit la generarea ferestrelor auxiliare cu mai multe monitoare.

Comenzile CLI fără cap (`kvision version`, `kvision status`, `kvision remote ...`) care rulează fără un server de afișare sunt documentate în [Secțiunea 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Depanare: Vizualizare live și fluxuri video (Ubuntu / Debian)

#### Camerele sunt detectate, dar plăcile arată un ecran negru sau un semn de exclamare
1. **Lipsesc pluginuri QtMultimedia pe Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Fără `libqt5multimedia5-plugins`, Qt Quick `VideoOutput` nu poate reda cadre decodificate.

2. **Protocol de transport RTSP (UDP blocat):**
   Majoritatea routerelor (în special cu NAT/port forwarding) și multe recordere Hikvision blochează pachetele UDP. Deschideți **Recorders**, editați reportofonul și comutați **RTSP Transport** de la `Auto` sau `UDP` la **`TCP`**.

3. **Este necesară instalarea completă (`sudo cmake --install build`):**
   Nu rulați KVision direct din `build/` fără a instala. `sudo cmake --install build` copiează bibliotecile Hikvision SDK în `/usr/lib/x86_64-linux-gnu/kvision`, care este necesar pentru redarea arhivei.

4. **Testează fluxul RTSP în afara KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Dacă `ffplay` joacă corect cu `-rtsp_transport tcp` în timp ce KVision afișează un ecran negru, instalați `libqt5multimedia5-plugins`.

5. **Testează local cu simulatorul NVR încorporat:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Adăugați un recorder în KVision folosind IP `127.0.0.1`, portul HTTP `17080`, portul RTSP `17554`, utilizator `admin`, parola `12345` și transport `TCP`, apoi faceți clic pe **Detectați camere** și salvați. Dacă apar diagrame de testare cu ceasuri live, KVision funcționează corect și problema constă în setările de rețea sau NVR fizic.

### Depanarea la scalarea afișajului (KDE Plasma)

Începând cu v2.4.4, KVision detectează și aplică automat scalarea fracționată a desktopului (125%, 145%, 150%) configurată în KDE Plasma.

#### Asistență nativă Wayland
Pentru scalare și performanță optime în Wayland, instalați `qt5-wayland` (Arch / Manjaro / CachyOS) sau `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Modificare manuală a scalei
Pentru a forța un anumit factor de scară (de exemplu, **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Gestionarea înregistratoarelor NVR/DVR

Pentru a configura un recorder Hikvision:
1. Deschideți panoul de opțiuni lateral și selectați fila **Înregistrare** (pictograma server).
2. Introduceți setările de conectare a dispozitivului:
   * **Adresă IP**: Adresa rețelei recorderului.
   * **Port SDK**: port SDK Hikvision (`8000` implicit).
   * **Port HTTP/ISAPI**: port HTTP/ISAPI pentru descoperirea camerei și verificarea capacității PTZ (implicit `80`).
   * **Port RTSP**: port de streaming video RTSP (`554` implicit).
   * **Transport RTSP**: `TCP`, `UDP` sau `Auto` (se recomandă `TCP`).
   * **Nume de utilizator**: Nume de utilizator pentru înregistrare (de exemplu, `admin`).
   * **Parolă**: parola înregistrator.
   * **Cheie Stream (BETA, opțional)**: Pentru recordere cu Hikvision *Stream Encryption* activată, introduceți codul de verificare care ține cont de majuscule și minuscule (include o comutare de afișare/ascundere). Permite decriptarea AES-128 pentru vizualizare live (prin SDK), redare arhivă, miniaturi și descărcări MP4 decriptate din mers. Deoarece videoclipul criptat este decodat pe CPU și nu pe GPU, lăsați acest câmp necompletat pentru recorderele necriptate.
   * **Dezactivați comutatorul PTZ**: ascunde controalele PTZ pentru toate canalele de pe acest recorder (util pentru DVR-urile analogice cu camere fixe).
3. Faceți clic pe **Conectați** (sau pe **Salvați**).
4. KVision detectează automat camerele active (canale) și le adaugă la lista de înregistratoare.
5. **Acțiuni cu coduri de culoare și restabilire aspectul NVR**: butoanele de acțiune ale cardului de înregistrare sunt codificate cu culori pentru scanare rapidă. Dacă aspectul de grilă prestabilit al unui reportofon a fost șters, faceți clic pe **Restaurează aspectul NVR** pentru al recrea (dezactivat automat când există deja un aspect, inclusiv cele ascunse).
6. **Fereastră Listă camere (`NvrCamerasWindow`)**: Faceți clic pe pictograma monitorului de pe un card de înregistrare pentru a deschide lista cu camere foto. De aici puteți:
   * **Generează miniaturi**: preia instantanee de fundal din sub-streamuri, astfel încât să poți recunoaște rapid camerele.
   * **Dezactivați canalele NVR/DVR inactive**: utilizați comutarile pe canal sau în bloc (*Selectați/dezelegeți toate*, *Afișați canalele dezactivate*). Canalele dezactivate sunt omise din bara laterală Arhivă (sărirea interogărilor inutile privind reținerea și mișcarea), Căutarea camerei, generarea de miniaturi în loturi, *Adăugați toate canalele* și dimensionarea presetată a grilei NVR, păstrând în același timp numele personalizate pe parcursul redescoperirii.
   * **Dezactivați PTZ per cameră**: Comutare rapidă pentru a ascunde comenzile PTZ pentru un canal individual.
   * **Potrivire video pe cameră (`Fill` / `Fit` / `Stretch`)**: pictogramă de comutare cu o singură panou și acțiune în bloc pentru camerele selectate.
   * **Atribuiți camere (glisați și plasați sau faceți clic și atribuiți)**: trageți orice țiglă de cameră direct într-o fereastră de vizualizare sau selectați o fereastră de vizualizare și faceți clic pe butonul verde **+**.
   * **Redenumiți local camerele**: faceți clic pe pictograma creion pentru a atribui un alias local fără a modifica NVR-ul în sine (faceți clic pe **Reset** pentru a restabili numele implicit).
7. **Punctul de stare de conectare SDK**:
   * **Verde (LOGG IN)**: sesiune Hikvision SDK activă (necesară pentru PTZ, redare arhivă și descărcări).
   * **Roșu (NU CONECTAT)**: Nicio sesiune SDK activă. Fluxurile live RTSP necriptate funcționează în continuare independent (canalele `streamKey` criptate necesită SDK).
8. **Monitorizarea stării de sănătate a NVR (`NvrStatusDialog`)**: KVision interogează înregistratoarele în fundal pentru erori offline/de conectare, supraîncărcare CPU (>85%), defecțiuni hardware, HDD/S.M.A.R.T. erori, unități neformatate și unități complete fără suprascriere în buclă. Starea este accesibilă din bara de sus și din WebUI, cu dezactivarea alertelor pentru fiecare înregistrator și manual **Verificați acum**.
9. **Eliminarea unui recorder**: faceți clic pe pictograma roșie de gunoi și finalizați confirmarea în doi pași (*Confirmați ștergerea NVR* -> *Avertisment!*). KVision se deconectează, elimină reportofonul din configurare și curăță grilele prestabilite generate automat.

---

## 4. Live View și Viewport Overlays

Fereastra principală redă fluxuri video live:
* **Camera Grid**: Afișează fluxurile RTSP sau fluxurile directe Hikvision SDK simultan.
* **Selectarea calității fluxului**: faceți clic dreapta pe o țiglă pentru a alege **Stream principal** (calitate cea mai înaltă) sau **Stream secundar** (lățime de bandă și încărcare mai mici). De asemenea, puteți comuta toate camerele *Auto* la nivel global în *Setări → Decodare și calitate*.
* **Potrivire video și raport de aspect (`Stretch` / `Fit` / `Fill`)**: controlați modul în care fluxurile camerei își umple plăcile la trei niveluri:
  * **La nivel global** în *Setări → Interfață utilizator* și *Instrumente pentru aspect și grilă*.
  * **Pe cameră** în *Camere cu înregistrare*.
  * **Per fereastră de vizualizare** prin clic dreapta submeniul **Raport de aspect**, *Setări pentru vizualizare* sau *Instrumente pentru aspect și grilă* (cu un buton **Resetați ferestrele de vizualizare** pentru a șterge suprascrierile manuale ale ferestrelor de vizualizare fără a afecta setările camerei la nivel de înregistrator).
* **Căutare cameră (`Ctrl+F` / `Ctrl+S`)**: Căutați în toate aparatele de înregistrare și machete după nume sau IP. Făcând clic pe un rezultat, trece la vizualizarea acestuia și evidențiază țiglă; de asemenea, puteți trage un rezultat direct în orice fereastră de vizualizare.
* **Comutare rapidă pe tot ecranul (dublu clic)**: faceți dublu clic pe orice dală a camerei pentru a o maximiza la ecran complet; faceți dublu clic din nou pentru a restabili grila.
* **Ascunde automată a barei de sus**: Fixați sau ascundeți automat bara de sus (înălțimea declanșatorului configurabilă în px, întârzierea ascunde în ms și transparența fundalului în *Setări → Interfața utilizatorului*).
* **Multi-Monitor & Auxiliary Windows**: deschideți ferestre auxiliare independente prin `Ctrl+N` sau **New Window** (limită `0–3`). KVision își amintește monitorul țintă al fiecărei ferestre (potrivit cu numărul de serie, numele ieșirii, modelul sau indexul - inclusiv Linux Wayland / KDE KWin / GNOME), dimensiunile normale, poziția, starea (`windowed`/`maximized`/`fullscreen`), lista ferestrelor auxiliare deschise și ultimul aspect încărcat al fiecărei ferestre auxiliare după reporniri. Făcând clic pe **Resetează pozițiile ferestrelor la valorile implicite**, fereastra principală și toate ferestrele auxiliare deschise sunt mutate înapoi la monitorul principal simultan, fără a întrerupe fluxurile live.

### Suprapuneri de control pentru fereastra de vizualizare
În colțul din dreapta jos al fiecărei casete foto (întotdeauna vizibilă sau la trecerea cursorului, în funcție de setările interfeței de utilizare) se află o **bară de acțiuni segmentată unificată** (cu transparență de fundal reglabilă) care conține până la șase comenzi. Colțul din stânga sus poate afișa, de asemenea, starea conexiunii și o **insignă de decodare GPU/CPU** (cu driver opțional și detalii VRAM estimate).

1. **pictogramă cameră (instantaneu)**: captează un cadru JPEG cu rezoluție nativă (calitate 98) direct din decodor și clipește portocaliu (`#ff7a00`) timp de 1 secundă.
2. ** Pictogramă Redare (Arhivă)**: Deschide `PlaybackWindow` pentru acea cameră începând cu decalajul de derulare configurat (*Setări → Redare*).
3. ** Pictogramă săgeată curbă (Redare rapidă / Mini-player)**: Redă ultimele 30 de minute direct în interiorul casetei camerei fără a părăsi Live View.
   * **Comenzi**: Redare/Pauză, marcaj de timp și decalaj relativ (de exemplu, `-12:34`), glisor interactiv cronologic cu segmente de înregistrare verde, comutare viteză (`1x`, `2x`, `4x`) și butonul de închidere (`✕`).
   * **Zoom & Pan**: zoom-ul complet interactiv și panoul cu clic mijlociu funcționează în interiorul mini-playerului.
4. ** Pictogramă 1:1 (Scală nativă)**: Afișează videoclipul pixel pentru pixel la rezoluția sa nativă, fără a se întinde (evidențiat cu culoarea verde galbenă când este activ).
5. **pictogramă lupă (zoom interactiv)**: trageți un dreptunghi pentru a mări digital o regiune:
   * **Zoom proporțional**: Țineți apăsat **Shift** în timp ce trageți pentru a bloca un raport de aspect de 16:9.
   * **Pan Zoom**: Țineți apăsat **butonul din mijloc al mouse-ului** și trageți pentru a deplasa în jurul imaginii mărite (Live, Archive și Mini-player).
   * **Resetați**: faceți clic pe lupa minus cu margine roșie pentru a reveni la cadru complet.
6. **pictogramă cu patru săgeți (control PTZ)**: afișată numai pe canalele compatibile cu PTZ (sondare automată prin ISAPI `PTZCtrlProxy` / `PTZCtrl`; rămâne vizibilă dacă capabilitățile nu pot fi determinate). Poate fi dezactivat pentru fiecare recorder sau pentru fiecare cameră. Faceți clic pentru a comuta pe panoul PTZ de pe ecran:
   * **D-pad cu 8 direcții**: țineți apăsat pentru a deplasa/înclina/deplasa în diagonală; eliberați pentru a opri.
   * **Selector de viteză (centru)**: `1–7` (implicit `4`). Faceți clic stânga mai repede, faceți clic dreapta mai lent.
   * **+ / −**: Mărire optic înainte/micșorare în timp ce țineți apăsat.
   * **Trageți mânerul și butonul Închidere**: trageți mânerul mânerului de colț pentru a repoziționa pad-ul (fă dublu clic pentru a reseta). Faceți clic pe butonul de închidere circulară (`×`) din colțul din dreapta sus pentru a opri mișcarea, a ascunde pad-ul și a readuce focalizarea tastaturii în fereastra de vizualizare.
   * **Tastatură**: tastele săgeți deplasează/înclină când sunt ținute pe ecran complet, aspect 1x1 sau când panoul PTZ este deschis (`Esc` închide panoul în vizualizarea grilă). Mișcarea se oprește automat la pierderea focalizării, la comutarea sursei sau la ieșirea din ecranul complet.

---

## 5. Aspecte de ecran, presetări și bară de instrumente

Gestionați aspectele salvate în fila **Presetări** (pictograma stea):
* **Creați noi presetări**: adăugați aspecte personalizate cu orice număr de coloane/rânduri (de exemplu, 2x2, 3x3, 4x4).
* **Culoare personalizată a insignei și mod de decodare**: atribuiți o culoare personalizată a insignei și înlocuiți **Decodarea video (`Default` / `GPU` / `CPU`)** pentru fiecare aspect.
* **Atribuiți și schimbați camerele**: trageți camerele din *Camere de înregistrare* sau din *Căutare camere* în orice fereastră de vizualizare (sau selectați o placă și faceți clic pe **+**). Trageți o fereastră de vizualizare pe alta pentru a le schimba sau folosiți clic dreapta pe **Schimbați ferestrele de vizualizare**.

### Comenzile din partea de sus a barei de instrumente
1. **Închide fereastra (roșu ✕)**: solicită confirmarea ieșirii.
2. **Pin Bar**: blochează bara de sus vizibilă sau activează ascunderea automată.
3. **Ecran complet**: Comută modul ecran complet.
4. **Minimizează**: Minimizează fereastra și restabilește starea anterioară.
5. **OPȚIUNI**: Deschide panoul din partea stângă (înregistrare, machete, grupuri, setări, import/export, jurnal de modificări, despre).
6. **FERASTRĂ NOUĂ**: Deschide o fereastră auxiliară cu mai multe monitoare.
7. **CĂUTARE**: deschide Căutarea camerei (`Ctrl+F` / `Ctrl+S`).
8. **STARE NVR**: Indicatorul de sănătate verde sau roșu intermitent se deschide `NvrStatusDialog`.
9. **ARHIVĂ**: Deschide fereastra Arhivă de redare.
10. **MANUAL**: Deschide această fereastră de documentație.
11. **STATS**: Comută panoul din stânga Statistici de sistem.
12. **Lock Grid (Lacăt)**: Blocează dimensiunile grilei împotriva modificărilor accidentale.
13. **Butoane pentru dimensiunea grilei (1x1 până la 9x9)**: Comută între 1 și 81 de plăci simultan.
14. **Mai multe opțiuni (Meniul Hamburger)**: Deschide `Layout & Grid Tools`.
15. **Butoane Presetate / Vizualizare și Grupare**: Aspect redate dinamic și butoane de grup.

### Instrumente de aspect și grilă (`ToolsWindow`)
`ToolsWindow` reîmprospătat arată antetul vizualizării active, acceptă ecran complet pentru ferestrele auxiliare și se închide cu `Esc`:
1. **Deblocați panoul de instrumente**: comutator de siguranță care împiedică editările accidentale.
2. **Diviziune personalizată a rețelei (`F2` / Menține)**: țineți apăsat un buton de dimensiune a rețelei sau selectați-l și apăsați **`F2`** pentru a-l reprograma cu o împărțire asimetrică personalizată (de exemplu, `2x3`, `1x4`).
3. **Raport geometrie**: Forță **16:9** sau **4:3** geometrie grilă.
4. **Vizualizările de potrivire și resetare video**: selector integrat `Stretch` / `Fit` / `Fill` și butonul **Resetați ferestrele de vizualizare**.
5. **Mod de decodare per aspect**: comutați aspectul activ între *Implicit*, *GPU* și *CPU*.
6. **Blocarea rețelei și operațiunile cu celule**: comutare sincronizată de blocare a rețelei, **Imbinare celule evidențiate** și **Divizați celula selectată**.

### Grupuri de aspect, casete de andocare pliabile și comandă prin glisare și plasare
Editorul **Grupuri de aspect** reproiectat are un aspect pe două coloane cu o **previzualizare live în bara de sus**, ordonare prin glisare și plasare, separatoare și comută clar **Ascuns / Numai grup / Pe bară**.

#### Crearea, redenumirea și ștergerea grupurilor
1. Deschideți Opțiuni (**{ICON:options}**) și selectați **Grupuri de aspect** (sub **Presetări**).
2. Introduceți un nume în **Nume nou grup...** și faceți clic pe **Creați grup** (sau apăsați pe **Enter**).
3. Faceți clic pe câmpul numelui grupului pentru al redenumi și confirmați cu **Enter**.
4. Pictograma coș de gunoi șterge doar grupul (aspectele rămân intacte). **Dizolvare grup** elimină toate grupurile simultan.

#### Atribuirea aspectelor și „Afișați și ca negrupat”
* Orice aspect (**Personalizat**, **Vizualizare NVR** sau **Grilă NVR**) poate aparține unuia sau mai multor grupuri.
* Activarea **Afișați și ca negrupat** păstrează un buton independent pentru acel aspect pe bara de sus, pe lângă apartenența la grup.

#### Buton restrâns vs. Cutie extinsă
* **Restrâns**: se potrivește cu înălțimea unui buton de vizualizare standard, afișând numele grupului în majuscule (plus numele vizualizării active dedesubt când o vizualizare de membru este activă).
* **Extins**: se animează ușor într-un container mărginit cu o pictogramă știft, săgeată restrânge (`▾`) și butoane pentru toate vizualizările atribuite.

#### Fixare și „Restrâns în mod prestabilit” ({ICON:pin})
* **Fixat vertical (dezactivat)**: rămâne extins până când este restrâns manual.
* **Restrâns în mod prestabilit (activat)**: se restrânge automat când dați clic în exterior, când se deplasează din bara de sus, se ascunde bara de sus sau se extinde un alt grup cu restrângere automată.

#### Comandă prin glisare și plasare și separatoare de întrerupere de linie (`↵`)
* Trageți plăcile orizontal în **ordinea barei de sus** pentru a aranja vizualizările, grupurile și separatoarele negrupate.
* Faceți clic pe **Adăugați separator** pentru a insera un marcator `↵ New line` (împarte rândurile când grupurile adiacente sunt extinse).
* Toate modificările se sincronizează în direct între ferestrele principale și auxiliare fără a întrerupe fluxurile video.

---

## 6. Panoul de statistici de sistem (statistici de sistem)

Glisează din marginea stângă a Live View pentru a monitoriza starea computerului și încărcarea aplicațiilor:
* **Diagrame cu două linii (Total System vs. KVision)**:
  * **CPU**: Utilizarea generală a procesorului de sistem alături de utilizarea procesorului propriu KVision.
  * **GPU / VRAM**: încărcarea nucleului plăcii grafice și utilizarea VRAM (sistem total față de KVision), plus sloturi GPU active. Acceptă GPU-uri dedicate (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) și **GPU-uri integrate** (Intel `i915`/`xe`, AMD APU, memorie GPU partajată Windows).
  * **RAM**: utilizarea memoriei `kvision` și a proceselor secundare.
  * **Rețea**: rata de biți de intrare reală în toate sesiunile active live, de arhivare și de descărcare.
* **Multithread (`StatsWorker`)**: Colectarea datelor rulează pe un fir dedicat pentru a evita scăderea cadrelor video.
* **Comutare PIN**: dați clic pe **Păstrați deschis** (pictograma PIN) pentru a bloca panoul extins.

---

## 7. Redare Arhivă Player

Deschideți prin pictograma de redare/arhivă de pe orice cameră sau recorder pentru a revizui înregistrările Hikvision sincronizate pe mai multe canale.

### Cronologie și comenzi:
* **Decalaj de derulare configurabil**: Deschiderea redării arhivei din Vizualizare live trece înapoi cu decalajul configurat în *Setări → Redare* (`playbackOffsetSeconds`).
* **Interval cronologic implicit configurabil**: setați durata implicită a cronologiei vizibile (`playbackTimelineHours`) în *Setări → Redare*.
* **Întrerupeți grilele mari în arhivă**: activați `pauseLargeGridsOnArchive` (cu un prag de cameră) pentru a întrerupe grilele live grele în timp ce examinați materialul din arhivă.
* **Navigație și zoom**: trageți cronologia stânga/dreapta cu mouse-ul și măriți ușor cu rotița de defilare.
* **Comenzi rapide de mărire rapidă**: butoane rotunde **1h**, **8h** și **24h** plus pictograma **Centru (în cruce)**.
* **Navigarea prin dată**: **<** (previous day), **>** (a doua zi), **Calendar**, **Reîmprospătare** (șterge memoria cache și re-interogări) și **Astăzi**.
* **Sărituri de viteză și VCR**: **1x**, **2x**, **4x** viteze de redare și butoane de salt **15**, **45**, **60** secunde.
* **Bare de disponibilitate și urmărire automată**: barele colorate arată segmentele înregistrate pe disc. Capul de redare roșu este urmărit continuu și se centrează automat la ieșirea din vizualizare (în pauză în timp ce trageți manual).

### Arhivați Bara laterală a camerei
Enumeră toate canalele active (nedezactivate) din înregistratoarele configurate:
* **Adăugați și schimbați (glisați și plasați sau faceți clic)**: faceți clic pe un canal (sau pe butonul **+** al acestuia) sau trageți-l pe orice slot de jucător fără a întrerupe jucătorii care rulează. Trageți jucătorii între sloturi pentru a le schimba.
* **Meniu contextual**: faceți clic dreapta pe un slot pentru a comuta fluxul principal/substream sau pentru a închide playerul.

---

## 8. Descărcarea înregistrărilor (Descărcare)

Exportați intervalele de înregistrare selectate direct în MP4 din fereastra Arhivă de redare:
1. Faceți clic pe pictograma de descărcare (săgeata în jos) pentru cameră.
2. Selectați intervalul de timp de început și de sfârșit.
3. Alegeți calea de destinație.
4. Faceți clic pe **Descărcați**.

### Funcții avansate de descărcare:
* **Descărcare secvenţială a segmentelor (părţi de 1 GB)**: împarte automat intervalele lungi în segmente de ~1 GB şi le descarcă/remuxează secvenţial prin fişiere temporare `.pspart` în `.mp4`.
* **Decriptare rapidă (Stream Encryption BETA)**: Înregistratoarele cu un `streamKey` configurat decriptează automat și scot fișiere redabile `.mp4`.
* **Dosar de descărcare temporară personalizat (`Default` / `Custom`)**: alegeți un director dedicat pentru fișierele temporare `.pspart` în *Setări → Salvare* — ideal pentru unități USB, partajări NAS sau foldere sincronizate în cloud.
* **Vizualizarea progresului general**: afișează atât progresul piesei curente, cât și procentul total pe toate segmentele.
* **Filename IP Cleaning**: elimină automat adresele IP ale recorderului din numele fișierelor video și instantanee (de exemplu, `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Setări avansate și personalizare în fereastra Opțiuni

Bara laterală Opțiuni este organizată în file principale și subfile clare (*Detalii vizualizare* și *Instrumente pentru aspect și grilă* se deschid contextual prin clic dreapta sau meniul hamburger):

### 1. Recordere (pictogramă server)
Manager complet de conexiune Hikvision NVR/DVR, inclusiv porturi SDK/HTTP/RTSP, Stream Key, comutare PTZ, restaurare aspect și gestionarea camerei cu comutare inactivă a canalului (vezi Secțiunea 3).

### 2. Presetări/Vizualizări (pictogramă stea)
Creați machete de grilă salvate, reordonați prin **glisare și plasare**, comutați vizibilitatea barei de sus, alegeți o **culoare pentru insignă** și înlocuiți **Decodarea video (`Default` / `GPU` / `CPU`)** pentru fiecare aspect.

#### 2a. Grupuri de aspect (sub Presetări)
Editor cu două coloane cu previzualizare live a barei de sus: grupuri încadrate pliabile, **Restrâns implicit** / setări implicite de fixare, separatoare **Linie break** (`↵`), comută *Hidden / Numai grup / Pe bară* și ordonare prin glisare și plasare (consultați Secțiunea 5).

### 3. Setări (pictograma roată)
* **General**:
  * **Permite rularea mai multor instanțe de aplicație** (modul cu o singură instanță în mod implicit).
  * **Limita ferestrei auxiliare** (`0–3`).
  * **Amintiți-vă pozițiile ferestrelor, monitoarele și ferestrele deschise după repornire** (`rememberWindowPlacement`).
  * **Amintiți-vă vizualizarea încărcată în ferestrele auxiliare după repornire** (`rememberAuxiliaryLayouts`).
  * **Resetează pozițiile ferestrelor la valorile implicite** — mută fereastra principală și toate ferestrele auxiliare deschise înapoi pe monitorul principal fără a întrerupe fluxurile live.
  * **Generează jurnalele de diagnosticare complete** (`kvision_diagnostic.log`) - de asemenea, se poate comuta în direct fără repornire din WebUI.
  * **Verificați automat actualizările** (la fiecare 12 ore), **Strălucire de actualizare intermitentă** și **Canal de actualizare personalizat** (`updateChannel`).
* **Camer Station**:
  * **Preveniți repausul computerului în timp ce KVision este deschis** (activat implicit).
  * **Preveniți golirea ecranului și economizorul de ecran în timp ce KVision este deschis** (activat în mod implicit; pe Linux, redobândește automat inhibitorii D-Bus dacă serviciile desktop pornesc târziu sau repornesc).
  * **Porniți KVision pe ecran complet când mă conectez** (pornire automată Linux XDG în afara Flatpak; cheie de registry Windows `HKCU\...\Run`; dezactivată implicit).
* **Audio**:
  * **Dezactivați complet audio**.
  * **Maximizarea camerei la ecran complet nu activează sunetul**.
* **Monitorizarea stării NVR (`NvrMonitoring`)**:
  * Comutări individuale pentru erori offline/conectare, supraîncărcare CPU (>85%), defecțiuni hardware ale înregistratorului, erori HDD, unități neformatate și unități complete fără suprascriere în buclă.
* **Redare**:
  * Deplasarea implicită la derulare înapoi (`playbackOffsetSeconds`), intervalul de cronologie prestabilit (`playbackTimelineHours`) și **Întrerupeți vizualizarea live pe grile mari când arhiva este deschisă** (`pauseLargeGridsOnArchive` + prag).
* **Salvare**:
  * Calea implicită pentru instantanee, calea implicită pentru înregistrări și **Dosar de descărcare temporară (`Default` / `Custom`)** pentru fișierele `.pspart`.
* **Configurație media de sistem (FFmpeg)**:
  * Opțiuni FFmpeg globale implicite pentru camerele noi (recomandat: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) și butonul **Actualizați toate camerele**.
  * > [!SFAT]
  * > În configurațiile mai vechi, schimbați `-analyzeduration 0` în `-analyzeduration 100000` (0.1s), astfel încât camerele fără piste audio să nu se blocheze pentru timpul de expirare de 5 secunde al FFmpeg.
  * `-fflags nobuffer` scade latența, dar poate bâlbâi pe legături instabile; `-flags low_delay` accelerează redarea, dar poate păta fluxurile de cadru B în mișcare rapidă.
  * Bifați **„Ignorați setările globale FFmpeg”** într-o casetă de dialog individuală Setări Viewport pentru a exclude acea țiglă din actualizările în bloc.
* **Limba**: sistem prestabilit plus **22 de limbi suplimentare** (23 de limbi în total).

#### 3a. Interfață cu utilizatorul (sub Setări)
* **Setări meniului contextual (9 comutări)**: Activați meniul de clic dreapta, Permiteți schimbarea ferestrelor de vizualizare, Activați *Eliminați camera*, Activați *Redenumiți*, Permiteți modificarea setărilor ferestrei de vizualizare, Activați *Selectarea fluxului*, Permiteți modificarea raportului de aspect al ferestrei de vizualizare (*Potrivire video*), Activați îmbinarea și împărțirea ferestrelor de vizualizare și Activați *Adăugați camera*.
* **Video Fit**: mod global `Stretch` / `Fit` / `Fill` și buton **Reset viewports**.
* **Suprapuneri pentru fereastra de vizualizare**: starea canalului (stânga sus), informații despre cameră (stânga jos), **detalii de decodare în insignă**, pictograme de control numai la trecerea cursorului, câmpuri de informații numai la trecerea cursorului, **dimensiunea fontului insignei vizualizare (`viewportBadgeFontSize`)** și **transparența fundalului barei de acțiuni și volum (`0%–100%`)**.
* **Bara de sus și comportamentul ferestrei**: afișați bara de sus în mod prestabilit, **înălțimea declanșatorului de trecere cu mouse-ul (px)**, **întârzierea ascunde (ms)**, **transparența fundalului barei de sus (`0%–100%`)**, ascundeți cursorul mouse-ului pe ecran complet și **dezactivați animația de mărire a ferestrei de vizualizare**.

#### 3b. Decodare și calitate (sub Setări)
Accelerarea hardware este **strict opt-in** — KVision folosește implicit decodarea CPU:
* **Decodare video (GPU / CPU)**:
  * Modul global: `CPU` (implicit) sau `Auto (GPU)`.
  * Pragul camerei cu aspect automat (`maxGpuStreams`) și **limită de slot GPU (`1–64`, `maxGpuSlots`)** partajată în toate ferestrele (modificările live se reechilibrează fără probleme după 300 ms).
  * **Prioritate pe tot ecranul** și **protecție automată de siguranță VRAM/RAM** (NVML, Linux DRM sysfs, Windows DXGI) cu un întrerupător de circuit al driverului de 30 de secunde și indicator de stare `VRAM limit`.
  * **Permite decodarea GPU în ferestrele auxiliare** și **Afișează detaliile decodării în insigna de vizualizare**.
  * Anulări per layout (*Implicit / GPU / CPU*).
* **Profil de performanță (hardware slab)** (independent de decodarea CPU/GPU):
  * **Normal (Complet)**: rezoluție nativă, scalare lină, FPS nelimitat (implicit).
  * **Eco (Smooth)**: Limită configurabilă FPS al grilei (`5 / 8 / 10 / 12 / 15`), omiterea cadrelor B, reducerea inteligentă a fluxurilor mai largi decât `960 px` la `640 px` (lăsând sub-fluxurile obișnuite neatinse) și netezirea grilei dezactivată.
  * **Ultra-Eco (cadre cheie)**: cadre cheie numai pe grile cu mai mult de 4 camere.
  * Calitatea nativă completă și FPS-ul se restaurează automat pe tot ecranul, modul 1:1 și redare rapidă.
* **Întrerupeți decodificarea și redarea video atunci când fereastra este minimizată**: pauză per fereastră în Windows, X11 și Wayland/KWin, menținând conexiunile RTSP vii.
* **Global Camera Stream**: Comutați la nivel global toate camerele *Automate* între `Auto`, `Main stream` și `Sub-stream` (camere fixate manual își păstrează alegerea).

#### 3c. Telecomanda — LAN WebUI (sub Setări)
Panou de control web pentru rețeaua locală încorporat (**dezactivat implicit**):
* **Protocol și securitate**: implicit la **HTTPS (TLS 1.2+)** cu un certificat auto-generat (sau `.crt`/`.key` personalizat), autentificare HTTP Digest, nume configurabil de stație de lucru și port (implicit `8787`).
* **Capacitățile WebUI**:
  * Comenzi pe fereastră pentru fereastra principală și pentru fiecare fereastră auxiliară (comutator de aspect, ecran complet, deschidere/închidere ferestre auxiliare, suprapunere **Identificare monitoare** de 3 secunde, comutatoare de persistență de plasare/vizualizare, resetare poziții ferestrelor).
  * **Previzualizare grilă live**: acceptă până la `9×9` (81 de camere), instantanee la cerere care păstrează raportul de aspect și `Video fit` și o comutare **Ascunde insignele**.
  * GPU/CPU la distanță, limitele sloturilor, profilul de performanță, dimensiunea fontului insignei, suprapunerea și comenzile meniului contextual.
  * Diagrame statistice în timp real cu două linii (CPU/GPU/VRAM/RAM/rețea).
  * **Modal de stare NVR** (detalii despre eroare, sunet pentru fiecare înregistrator, *Verificați acum*).
  * **Manager de backup (`ConfigBackup`) și export/import**: descoperă `backups/` și `KVision.conf.bak`, creează copii de rezervă noi (`0600`), acceptă restaurarea și importul local de la gazdă cu o **backup de siguranță obligatoriu** și **confirmare dublă**. Descărcările necesită **HTTPS** și oferă **fără parole** (redacția parolelor/hash-urilor WebUI, a parolelor NVR, `streamKey` și acreditările URL RTSP) sau **complet** (după un avertisment de securitate).
  * Live **Comutare jurnal de diagnosticare** și descărcare jurnal, numai citire **Vizualizator jurnal de audit**, verificare actualizări și repornire de la distanță.
* **Control acces IP (doar desktop/CLI, Default-Deny)**: Permite rețele LAN private (RFC 1918) și localhost în mod implicit. Acceptă IP-uri individuale, subrețele CIDR și intervale IPv4 (lista de blocare înlocuiește întotdeauna lista de permise), un tester IP live, avertismente publice/wildcard și IP-uri blocate recent cu un singur clic *+ Permite*.
* **Jurnal de audit de 30 de zile (`remote_audit.jsonl`)**: jurnal persistent exclusiv de proprietar al autentificărilor, blocărilor, adreselor IP blocate, evenimentelor de server și acțiunilor WebUI cu filtrare prin categorii (*Toate / Autentificări / Acțiuni / Blocat*) și căutare. Păstrarea (implicit `30` zile, intervalul `1–3650`) poate fi editată intenționat numai prin `KVision.conf` sau CLI.

### 4. Import / Export (pictogramă Backup)
Transferați configurații complete (`KVision.conf` / `KVision.ini`) între Linux și Windows cu dezinfectare automată a căii, curățare incompatibilă a folderului/calei certificat TLS, o copie de siguranță de siguranță înainte de import și informații active despre calea fișierului de configurare.

### 5. Jurnal de modificări (pictogramă document/ceas)
Istoricul de lansări interactiv al versiunilor KVision, funcții noi și remedieri de erori.

### 6. Despre (pictograma Info)
Informații despre versiune, credite pentru autor, credit original `cctv-viewer`, linkuri GitHub/asistență și linkuri către scripturi utile de depozit sub `tools/`.

---

## 10. Comenzi rapide de la tastatură și comenzi ale mouse-ului

### Comenzi rapide de la tastatură:
| Tastă / Comandă rapidă | Acţiune |
|---|---|
| **F** / **F11** | Comutați modul Ecran complet. |
| **M** | Dezactivați / dezactivați sunetul (camera activă cu sunet). |
| **Spaţiu** | Redare/Pauză în fereastra Arhiva redare. |
| **Alt + 1** până la **Alt + 9** | Comutați la indexul presetat/aspect de la 1 la 9. |
| **Alt + Săgeată la stânga** | Comutați la presetarea/dispunerea anterioară. |
| **Alt + Săgeată dreapta** | Comutați la următoarea presetare/aspect. |
| **Tastele săgeți (sus/jos/stânga/dreapta)** | Navigați prin selecția activă între ferestrele de vizualizare ale camerei. |
| **Shift + tastele săgeți** | Selectați mai multe ferestre de vizualizare adiacente (de exemplu, pentru îmbinarea celulelor). |
| **Ctrl + F** / **Ctrl + S** | Deschideți / comutați Căutarea camerei. |
| **Ctrl + N** | Deschideți o nouă fereastră auxiliară. |
| **Ctrl + Q** | Părăsiți KVision (cu solicitare de confirmare). |
| **F2** | Editați diviziunea personalizată a grilei în *Layout & Grid Tools*. |
| ***+** / **-** | Zoom optic in/out (camere Hikvision compatibile PTZ). |
| **Tastele săgeți** (ecran complet / 1x1 / PTZ pad deschis) | Pan / tilt PTZ-capable Hikvision cameras while held; eliberați pentru a opri. |
| **Shift** (trageți marcajul) | Blocați raportul de aspect 16:9 în timpul zoomului interactiv. |
| **Esc** | Ieșiți pe ecran complet / închideți dialogurile active, închideți panoul PTZ, *Opțiuni/Setări*, *Camere de înregistrare* sau *Instrumente pentru aspect și grilă*. |

### Interacțiunea cu mouse-ul:
* **Butonul stâng al mouse-ului**:
  * **Faceți dublu clic** pe o placă de cameră pentru a o maximiza la ecran complet; faceți dublu clic din nou pentru a restabili grila.
  * Trageți cronologia în Arhiva de redare pentru o navigare fluidă.
* **Butonul din mijloc al mouse-ului (clic cu roată și trage)**:
  * Panorama video cu zoom digital (Live, Archive și Mini-player).
* **Buton dreapta al mouse-ului (Meniu contextual)**:
  * Deschide acțiuni rapide pentru țigla pe care ați făcut clic (elimină, redenumește, adaugă cameră, selecție flux principal/sub, raport de aspect, îmbinare/divizare, setări pentru fereastra de vizualizare).
* **Rotiță de defilare a mouse-ului**:
  * Măriți cronologia din Arhiva de redare.

---

## 11. Realizarea de instantanee și configurarea căii

Capturați instantanee de înaltă calitate din orice fereastră de vizualizare în Live View sau Playback Archive.

### Realizarea de instantanee:
1. Faceți clic pe suprapunerea pictogramei camerei din colțul din dreapta jos al oricărei ferestre de vizualizare.
2. Cadrul este salvat ca JPEG (calitate 98 - practic fără pierderi).
3. Pictograma camerei clipește portocaliu (`#ff7a00`) timp de 1 secundă pentru confirmare.
4. **Rezoluție completă**: instantaneele de arhivă sunt capturate la rezoluția completă a decodorului nativ a fluxului, indiferent de dimensiunea panoului sau de scalarea afișajului.

### Salvarea configurațiilor căilor:
1. Accesați **Setări** (pictograma roată).
2. Sub **Salvare**, configurați:
   * **Cale implicită pentru instantanee**: dosar pentru instantanee (implicit în dosarul Imagini SO, de exemplu, `Pictures/CCTV`).
   * **Calea implicită pentru înregistrări**: dosar pentru clipurile MP4 descărcate (implicit în folderul OS Video, de exemplu, `Videos/CCTV`).
   * **Dosar de descărcare temporară (`Default` / `Custom`)**: dosar pentru fișierele temporare `.pspart` create în timpul exporturilor MP4.
3. Făcând clic pe `...`, se deschide selectorul de foldere native ale sistemului de operare.
4. **Browser Button Behavior**: Se deschide la calea configurată dacă există; în caz contrar, revine în directorul dvs. de acasă.

### Setări interfețe cu utilizatorul (UI):
1. Accesați **Setări → Interfață utilizator**.
2. Personalizați suprapunerile de plăci și lizibilitatea:
   * **Afișează starea canalului în colțul din stânga sus** (activat implicit).
   * **Afișați informațiile despre cameră în colțul din stânga jos** (activat implicit).
   * **Afișați detaliile de decodare în insigna de vizualizare** (dezactivat implicit) — arată driverul GPU/CPU și VRAM estimat.
   * **Afișați pictogramele de control numai când treceți cu mouse-ul** (activat implicit).
   * **Afișați câmpurile de informații numai când treceți cu mouse-ul** (dezactivat implicit).
   * **Dimensiunea fontului insigna Viewport** și **Transparența fundalului barei de acțiuni și volum** (`0%–100%`).

---

## 12. Telecomandă CLI fără cap și inspecție versiuni (SSH / Consolă)

KVision include un mod de consolă fără cap care rulează **fără un server de afișare desktop (`DISPLAY` / Wayland)**, ceea ce îl face ideal pentru gestionarea unei stații de lucru cu cameră prin SSH. Comunică cu instanța de desktop care rulează printr-un socket IPC local la nivel de utilizator (`kvision-ctl-<hash>`) — pe Linux, `libPlayCtrl.so` este încărcat leneș, astfel încât stdout și ieșirea `--json` nu conțin zgomot `XOpenDisplay`.

### Comenzi de bază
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

### Opțiuni comune

* `-c, --config <path>` — vizați un fișier personalizat `KVision.conf` / `KVision.ini`.
* `--demo` — vizați o instanță izolată a modului `--demo`.
* `--json` — scoate JSON care poate fi citit de mașină (funcționează curat cu `jq`).
* `--require-running` — ieșiți cu o eroare dacă nu rulează nicio instanță KVision corespunzătoare.
* `-u, --user <name>` — Nume de utilizator HTTP Digest.
* `--password-prompt` / `--password-stdin` — introduceți parola în siguranță, fără a o lăsa în istoricul shell-ului sau `ps` (min 8 caractere).
* `-p, --port <1024-65535>` — port de ascultare WebUI (implicit `8787`).
* `--https` / `--http` — difuzează prin TLS 1.2+ (implicit) sau HTTP simplu.
* `--cert <path>` / `--key <path>` / `--regen-cert` — utilizați certificatul PEM personalizat/fișierele cheie sau regenerați certificatul autosemnat.
* `--station-name <name>` — numele personalizat al stației de lucru afișat în antetul WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — comută RFC 1918 LAN și accesul localhost.
* `--allow-ip <rules>` / `--block-ip <rules>` — Lista de permise și lista de blocare în intervalul IP/CIDR/IPv4 (lista de blocare înlocuiește întotdeauna lista de permise).
* `--audit-retention <days>` — perioada de păstrare a jurnalului de audit (`1–3650` zile).

### Note de rezervă și securitate offline

* **Când KVision nu rulează**, `kvision remote enable|config|disable` validează toate intrările și le salvează offline în `KVision.conf` (inclusiv Rezumatul `passwordHash`), astfel încât să se aplice automat la următoarea pornire. Introduceți `--require-running` în scripturile de automatizare pentru a solicita o instanță live.
* **Când KVision rulează**, actualizările se aplică imediat și se sincronizează în direct la *Setări → Telecomandă* dacă fereastra Setări este deschisă.
* **Proprietatea utilizatorului**: Socket-ul IPC local este limitat la același utilizator de sistem de operare care rulează KVision pe desktop. Dacă vă conectați prin SSH ca `root`, rulați `sudo -u <desktop-user> kvision remote ...`.
* Funcționează identic cu fișierele binare împachetate și `.AppImage` (utilizați calea completă către `.AppImage` dacă nu este în `$PATH`).
