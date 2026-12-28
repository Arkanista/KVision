# Manuale utente per KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Supporta KVision:** Se trovi utile questo software e ti piace usarlo, puoi supportarne lo sviluppo [offrendomi un caffè](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Questo manuale di istruzioni è stato tradotto e formattato automaticamente con l'assistenza dell'Intelligenza Artificiale (AI).

**KVision** è un'applicazione desktop avanzata di classe VMS (Video Management System) progettata per la visualizzazione simultanea di flussi video live (RTSP/ONVIF) e l'integrazione con registratori NVR/DVR Hikvision (sia in modalità Live che in modalità archivio di riproduzione).

Il programma è stato ottimizzato per stabilità, funzionamento regolare (60 FPS) e consumo minimo di risorse di sistema.

---

## Sommario
1. [Descrizione delle azioni dei pulsanti](#1-description-of-button-actions)
2. [Installazione e avvio](#2-installation-and-launching)
3. [Gestione dei registratori NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Sovrapposizioni Live View e Viewport](#4-live-view-and-viewport-overlays)
5. [Layout dello schermo, preimpostazioni e barra degli strumenti](#5-screen-layouts-presets-and-toolbar)
6. [Pannello Statistiche di sistema (Statistiche di sistema)](#6-system-statistics-panel-system-stats)
7. [Lettore archivio riproduzione](#7-playback-archive-player)
8. [Download delle registrazioni (Downloader)](#8-downloading-recordings-downloader)
9. [Impostazioni avanzate e personalizzazione nella finestra Opzioni](#9-advanced-settings-and-customization-in-options-window)
10. [Scorciatoie da tastiera e controlli del mouse](#10-keyboard-shortcuts-and-mouse-controls)
11. [Scattare istantanee e configurazione del percorso](#11-taking-snapshots-and-path-configuration)
12. [Controllo remoto CLI headless e ispezione versione (SSH/Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Descrizione delle azioni dei pulsanti

Questa sezione descrive il significato di tutte le icone e i pulsanti utilizzati nell'applicazione.

### Barra degli strumenti superiore
* {ICON:quit} **Chiudi finestra**: richiede conferma e chiude l'applicazione in modo pulito.
* {ICON:pin} **Barra bloccata**: Blocca la barra superiore espansa o le consente di nascondersi automaticamente quando il puntatore esce.
* {ICON:fullscreen} **Schermo intero**: attiva/disattiva la modalità a schermo intero per la finestra attiva.
* {ICON:minimize} **Riduci a icona**: riduce a icona la finestra sulla barra delle applicazioni di sistema.
* {ICON:options} **Opzioni**: apre o chiude il pannello laterale con registratori, layout, impostazioni e strumenti.
* {ICON:new_window} **Nuova finestra**: Apre una finestra ausiliaria indipendente per la visualizzazione di telecamere multi-monitor.
* {ICON:search} **Ricerca telecamera (`Ctrl+F` / `Ctrl+S`)**: Apre la ricerca rapida delle telecamere per nome o IP su tutti i registratori e layout.
* {ICON:nvr_status} **Stato di integrità dell'NVR**: indicatore di monitoraggio verde (OK) o rosso lampeggiante (errore): fare clic per aprire `NvrStatusDialog`.
* {ICON:archive} **Archivio**: Apre la finestra Archivio di riproduzione.
* {ICON:instructions} **Manuale**: Apre questa finestra del manuale utente.
* {ICON:stats} **Statistiche**: attiva/disattiva il pannello di monitoraggio del sistema sinistro (CPU, RAM, GPU, VRAM, Rete).
* {ICON:lock} **Blocca griglia**: Impedisce la modifica o il ridimensionamento accidentale della griglia della telecamera.
* {ICON:hamburger} **Altre opzioni**: apre gli strumenti avanzati di layout e griglia (proporzioni, decodifica, unione di celle asimmetriche).

### Sovrapposizioni viewport (telecamere)
* {ICON:snapshot} **Istantanea**: Cattura un fotogramma JPEG a piena risoluzione direttamente dal decoder.
* {ICON:play} **Archivio telecamera**: Apre la riproduzione dell'archivio per quella telecamera con l'offset di riavvolgimento configurato.
* {ICON:quick_play} **Riproduzione rapida (mini-lettore)**: riproduce gli ultimi 30 minuti direttamente all'interno del riquadro della fotocamera senza uscire dalla visualizzazione dal vivo o aprire la finestra dell'archivio completo.
* {ICON:grid_1x1} **Modalità 1:1**: Visualizza il video alla risoluzione pixel nativa senza allungamento.
* {ICON:zoom_in} **Zoom avanti**: abilita lo zoom di selezione interattivo. Tieni premuto `Shift` mentre trascini per bloccare un rapporto 16:9. Tieni premuto e trascina il pulsante centrale del mouse per eseguire la panoramica della vista ingrandita.
* {ICON:zoom_out} **Reimposta zoom**: Esce dallo zoom digitale e ripristina l'inquadratura completa della fotocamera.
* {ICON:ptz} **Controllo PTZ**: Apre il D-pad a 8 direzioni sullo schermo, il selettore di velocità (`1–7`), lo zoom ottico (`+` / `−`), la maniglia di trascinamento e il pulsante di chiusura (`×`) per le telecamere Hikvision con funzionalità PTZ.
* {ICON:speaker_unmute} **Disattiva audio**: indica l'audio attivo; fare clic per disattivare l'audio.
* {ICON:speaker_mute} **Audio disattivato**: indica l'audio disattivato; fare clic per riattivare l'audio.

### Finestra di archivio di riproduzione

**Barra superiore:**
* {ICON:close} **Chiudi**: Chiude la finestra Archivio riproduzione.
* {ICON:pin} **Pin Bar**: Blocca la barra superiore espansa o consente di nasconderla automaticamente.
* {ICON:fullscreen} **Schermo intero**: attiva/disattiva la modalità a schermo intero.
* {ICON:sidebar} **Mostra/Nascondi barra laterale**: attiva/disattiva la barra laterale dell'elenco delle telecamere e dei registratori.
* {ICON:timeline_show} / {ICON:timeline_hide} **Mostra/Nascondi sequenza temporale**: attiva/disattiva la sequenza temporale inferiore e i controlli di navigazione.
* {ICON:video_folder} **Cartella Video**: Apre la cartella di sistema contenente i clip MP4 scaricati.
* {ICON:photo_folder} **Cartella istantanee**: Apre la cartella di sistema contenente le istantanee salvate.
* Pulsanti della griglia `1x1`, `1x2`, `2x1`, `2x2`: commuta la riproduzione simultanea tra 1, 2 (orizzontale/verticale) o 4 telecamere.

**Barra inferiore e sequenza temporale:**
* {ICON:prev_day} **Giorno precedente**: Passa alle registrazioni del giorno precedente.
* {ICON:calendar_select} **Seleziona data (calendario)**: apre un calendario interattivo per scegliere una data.
* {ICON:next_day} **Giorno successivo**: Passa alle registrazioni del giorno successivo.
* {ICON:today} **Oggi**: torna direttamente alle registrazioni di oggi.
* {ICON:refresh_recordings} **Aggiorna registrazioni**: cancella la cache e interroga nuovamente il registratore per i segmenti disponibili.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zoom timeline**: imposta l'intervallo visibile della timeline su 1 ora, 8 ore o 24 ore.
* {ICON:timeline_center} **Centra timeline**: centra la visualizzazione della timeline sulla testina di riproduzione corrente.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Velocità di riproduzione**: commuta tra la velocità 1x, 2x e 4x.
* {ICON:download} **Download**: Apre lo strumento di esportazione della registrazione per salvare una clip su disco.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Salta indietro**: riavvolge di 60, 45 o 15 secondi.
* {ICON:play} / {ICON:pause} **Riproduci/Pausa**: Avvia o mette in pausa la riproduzione dell'archivio.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Salta avanti**: salta avanti di 15, 45 o 60 secondi.

**Altre icone di diagnostica e controllo:**
* {ICON:calendar} **Calendario**: azioni relative al calendario.
* {ICON:clock} **Ora**: navigazione temporale e selezione dell'intervallo.
* {ICON:zoom} **Scala**: zoom delle visualizzazioni e delle sequenze temporali.
* {ICON:timeline_toggle} **Attiva/disattiva timeline**: visibilità e aggiornamento della timeline.
* {ICON:trash} **Elimina**: rimuove in modo sicuro i registratori o i layout configurati.
* {ICON:warning} **Avviso**: avvisi importanti di sistema e finestre di dialogo di conferma.

---

## 2. Installazione e avvio

I pacchetti predefiniti per tutte le piattaforme supportate sono pubblicati su [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Finestre (x64)
* **Programma di installazione:** Scarica ed esegui `KVision-windows-x64-setup.exe`.
* **Portatile:** estrai `KVision-windows-x64.zip` in qualsiasi cartella ed esegui `kvision.exe`.

### Arch Linux/CachyOS/Manjaro (Pacman)
Per eseguire l'installazione dal pacchetto predefinito:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Questo installa l'applicazione, il launcher `.desktop` e le librerie Hikvision SDK in `/usr/lib/kvision`.

### Debian/Ubuntu (`.deb` precompilato)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora/RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux portatile (AppImage)
Rendi eseguibile ed esegui (aggiornamenti delta supportati tramite il file `.zsync` allegato):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux Flatpack
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Compilazione dal codice sorgente (Linux)
Se preferisci creare manualmente:

1. Installa le dipendenze di build e runtime. Su Arch Linux/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configura con CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compilare:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installare:
   ```bash
   sudo cmake --install build
   ```

### Basandosi su Ubuntu / Debian (e derivati)

#### Opzione A: script di installazione rapida (consigliato)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opzione B: creazione manuale passo dopo passo
1. Abilita il repository `universe` (richiesto su Ubuntu 22.04 / 24.04 per i pacchetti multimediali Qt5) e installa le dipendenze:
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
2. Configura e costruisci:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installare:
   ```bash
   sudo cmake --install build
   ```

### Avvio e utili flag CLI
Avvia KVision dal menu dell'applicazione o eseguendo:
```bash
kvision
```

Flag di avvio comuni:
* `--full-screen`: avvia immediatamente in modalità a schermo intero (utilizzato anche dall'avvio automatico del login).
* `-c, --config <path>`: utilizza un file di configurazione `KVision.conf` / `KVision.ini` personalizzato.
* `--verbose`: stampa i log diagnostici dettagliati sulla console (`[PTZ]`, GPU, WebUI, ecc.).
* `--demo`: avvia la modalità demo isolata con telecamere virtuali e simulazione PTZ (non tocca la configurazione reale).
* `--auxiliary`: flag interno utilizzato durante la generazione di finestre multi-monitor ausiliarie.

I comandi CLI headless (`kvision version`, `kvision status`, `kvision remote ...`) eseguiti senza un server di visualizzazione sono documentati nella [Sezione 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Risoluzione dei problemi: visualizzazione live e flussi video (Ubuntu/Debian)

#### Le telecamere vengono rilevate, ma i riquadri mostrano una schermata nera o un punto esclamativo
1. **Plugin QtMultimedia mancanti su Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Senza `libqt5multimedia5-plugins`, Qt Quick `VideoOutput` non può eseguire il rendering dei frame decodificati.

2. **Protocollo di trasporto RTSP (UDP bloccato):**
   La maggior parte dei router (soprattutto con NAT/port forwarding) e molti registratori Hikvision bloccano i pacchetti UDP. Apri **Registratori**, modifica il registratore e cambia il **Trasporto RTSP** da `Auto` o `UDP` a **`TCP`**.

3. **È richiesta l'installazione completa (`sudo cmake --install build`):**
   Non eseguire KVision direttamente da `build/` senza installarlo. `sudo cmake --install build` copia le librerie Hikvision SDK in `/usr/lib/x86_64-linux-gnu/kvision`, necessarie per la riproduzione dell'archivio.

4. **Prova il flusso RTSP fuori da KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Se `ffplay` viene riprodotto correttamente con `-rtsp_transport tcp` mentre KVision mostra una schermata nera, installare `libqt5multimedia5-plugins`.

5. **Testa localmente con il simulatore NVR integrato:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Aggiungi un registratore in KVision utilizzando IP `127.0.0.1`, porta HTTP `17080`, porta RTSP `17554`, utente `admin`, password `12345` e trasporto `TCP`, quindi fare clic su **Rileva telecamere** e salvare. Se vengono visualizzati grafici di test con orologi in tempo reale, KVision funziona correttamente e il problema risiede nelle impostazioni di rete o fisiche dell'NVR.

### Risoluzione dei problemi di ridimensionamento dello schermo (KDE Plasma)

Dalla versione 2.4.4, KVision rileva e applica automaticamente il ridimensionamento desktop frazionario (125%, 145%, 150%) configurato in KDE Plasma.

#### Supporto nativo Wayland
Per scalabilità e prestazioni ottimali con Wayland, installa `qt5-wayland` (Arch / Manjaro / CachyOS) o `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Override manuale del ridimensionamento
Per forzare un fattore di scala specifico (ad esempio, **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Gestione dei registratori NVR/DVR

Per configurare un registratore Hikvision:
1. Apri il pannello delle opzioni laterali e seleziona la scheda **Registratori** (icona del server).
2. Inserisci le impostazioni di connessione del dispositivo:
   * **Indirizzo IP**: indirizzo di rete del registratore.
   * **Porta SDK**: porta SDK Hikvision (predefinita `8000`).
   * **Porta HTTP/ISAPI**: porta HTTP/ISAPI per il rilevamento della telecamera e i controlli della capacità PTZ (impostazione predefinita `80`).
   * **Porta RTSP**: porta di streaming video RTSP (predefinita `554`).
   * **Trasporto RTSP**: `TCP`, `UDP` o `Auto` (si consiglia `TCP`).
   * **Nome utente**: nome utente del registratore (ad esempio `admin`).
   * **Password**: password del registratore.
   * **Stream Key (BETA, opzionale)**: per i registratori con Hikvision *Stream Encryption* abilitato, inserisci il codice di verifica con distinzione tra maiuscole e minuscole (include un interruttore mostra/nascondi). Abilita la decrittografia AES-128 per la visualizzazione live (tramite SDK), la riproduzione di archivi, le miniature e i download MP4 decrittografati al volo. Poiché il video crittografato viene decodificato sulla CPU anziché sulla GPU, lasciare vuoto questo campo per i registratori non crittografati.
   * **Disabilita attivazione/disattivazione PTZ**: nasconde i controlli PTZ per tutti i canali su questo registratore (utile per DVR analogici con telecamere fisse).
3. Fai clic su **Connetti** (o **Salva**).
4. KVision rileva automaticamente le telecamere (canali) attive e le aggiunge all'elenco dei registratori.
5. **Azioni codificate a colori e ripristino del layout NVR**: i pulsanti di azione della scheda del registratore sono codificati a colori per una scansione rapida. Se il layout della griglia preimpostato di un registratore è stato eliminato, fare clic su **Ripristina layout NVR** per ricrearlo (disabilitato automaticamente quando esiste già un layout, compresi quelli nascosti).
6. **Finestra Elenco telecamere (`NvrCamerasWindow`)**: fare clic sull'icona del monitor su una scheda del registratore per aprire l'elenco delle telecamere affiancato. Da qui puoi:
   * **Genera miniature**: recupera istantanee di sfondo dai flussi secondari in modo da poter riconoscere rapidamente le telecamere.
   * **Disabilita canali NVR/DVR inattivi**: utilizza i commutatori per canale o in blocco (*Seleziona/deseleziona tutto*, *Mostra canali disabilitati*). I canali disabilitati vengono omessi dalla barra laterale Archivio (saltando le query di conservazione e movimento non necessarie), Ricerca telecamera, generazione batch di miniature, *Aggiungi tutti i canali* e dimensionamento della griglia preimpostato NVR preservando i nomi personalizzati durante il nuovo rilevamento.
   * **Disabilita PTZ per telecamera**: interruttore rapido per nascondere i controlli PTZ per un singolo canale.
   * **Adattamento video per telecamera (`Fill` / `Fit` / `Stretch`)**: icona di attivazione/disattivazione di un riquadro singolo e azione collettiva per le telecamere selezionate.
   * **Assegna telecamere (trascina e rilascia o fai clic e assegna)**: trascina qualsiasi riquadro della telecamera direttamente su una finestra o seleziona una finestra e fai clic sul pulsante verde **+**.
   * **Rinomina le telecamere localmente**: fare clic sull'icona della matita per assegnare un alias locale senza modificare l'NVR stesso (fare clic su **Ripristina** per ripristinare il nome predefinito).
7. **Punto stato accesso SDK**:
   * **Verde (ACCESSO)**: sessione SDK Hikvision attiva (necessaria per PTZ, riproduzione archivio e download).
   * **Rosso (NON ACCESSO)**: nessuna sessione SDK attiva. Gli streaming live RTSP non crittografati continuano a funzionare in modo indipendente (i canali `streamKey` crittografati richiedono l'SDK).
8. **Monitoraggio dello stato di salute dell'NVR (`NvrStatusDialog`)**: KVision esegue il polling dei registratori in background per errori offline/login, sovraccarico della CPU (>85%), errori hardware, HDD/S.M.A.R.T. errori, unità non formattate e unità complete senza sovrascrittura del loop. Lo stato è accessibile dalla barra superiore e dall'interfaccia utente Web, con disattivazione degli avvisi per registratore e **Controlla ora** manuale.
9. **Rimozione di un registratore**: fare clic sull'icona rossa del cestino e completare la conferma in due passaggi (*Conferma eliminazione NVR* -> *Attenzione!*). KVision si disconnette, rimuove il registratore dalla configurazione e ripulisce le sue griglie preimpostate generate automaticamente.

---

## 4. Sovrapposizioni di visualizzazione live e viewport

La finestra principale esegue il rendering dei flussi video in diretta:
* **Griglia fotocamera**: visualizza simultaneamente i flussi RTSP o i flussi diretti dell'SDK Hikvision.
* **Selezione qualità streaming**: fai clic con il pulsante destro del mouse su un riquadro per scegliere **Stream principale** (qualità massima) o **Stream secondario** (larghezza di banda e carico inferiori). Puoi anche cambiare tutte le telecamere *Auto* a livello globale in *Impostazioni → Decodifica e qualità*.
* **Adattamento video e proporzioni (`Stretch` / `Fit` / `Fill`)**: controlla il modo in cui i feed della telecamera riempiono i riquadri a tre livelli:
  * **A livello globale** in *Impostazioni → Interfaccia utente* e *Strumenti layout e griglia*.
  * **Per telecamera** in *Videocamere del registratore*.
  * **Per viewport** tramite il sottomenu **Proporzioni** cliccando con il pulsante destro del mouse, *Impostazioni viewport* o *Strumenti layout e griglia* (con un pulsante **Reimposta viewport** per cancellare le sostituzioni manuali delle viewport senza influenzare le impostazioni della telecamera a livello di registratore).
* **Ricerca telecamera (`Ctrl+F` / `Ctrl+S`)**: ricerca in tutti i registratori e layout per nome o IP. Facendo clic su un risultato si passa alla sua visualizzazione ed evidenzia il riquadro; puoi anche trascinare un risultato direttamente su qualsiasi finestra.
* **Attivazione/disattivazione rapida schermo intero (doppio clic)**: fare doppio clic su qualsiasi riquadro della telecamera per ingrandirlo a schermo intero; fare nuovamente doppio clic per ripristinare la griglia.
* **Nascondi automaticamente la barra superiore**: blocca o nascondi automaticamente la barra superiore (altezza del trigger configurabile in px, nascondi ritardo in ms e trasparenza dello sfondo in *Impostazioni → Interfaccia utente*).
* **Monitor multipli e finestre ausiliarie**: apri finestre ausiliarie indipendenti tramite `Ctrl+N` o **Nuova finestra** (limite `0–3`). KVision ricorda il monitor di destinazione di ciascuna finestra (corrispondente a numero di serie, nome di output, modello o indice — inclusi Linux Wayland / KDE KWin / GNOME), dimensioni normali, posizione, stato (`windowed`/`maximized`/`fullscreen`), elenco delle finestre ausiliarie aperte e l'ultimo layout caricato di ciascuna finestra ausiliaria al riavvio. Facendo clic su **Ripristina le posizioni delle finestre ai valori predefiniti** si spostano contemporaneamente la finestra principale e tutte le finestre ausiliarie aperte sul monitor principale senza interrompere i flussi live.

### Sovrapposizioni di controllo della finestra
Nell'angolo in basso a destra di ogni riquadro della telecamera (sempre visibile o al passaggio del mouse, a seconda delle impostazioni dell'interfaccia utente) si trova una **barra delle azioni segmentata unificata** (con trasparenza dello sfondo regolabile) contenente fino a sei controlli. L'angolo in alto a sinistra può anche visualizzare lo stato della connessione e un **badge di decodifica GPU/CPU** (con driver opzionale e dettagli VRAM stimati).

1. **Icona della fotocamera (istantanea)**: cattura un fotogramma JPEG a risoluzione nativa (qualità 98) direttamente dal decoder e lampeggia in arancione (`#ff7a00`) per 1 secondo.
2. **Icona Riproduci (Archivio)**: Apre `PlaybackWindow` per quella telecamera a partire dall'offset di riavvolgimento configurato (*Impostazioni → Riproduzione*).
3. **Icona freccia curva (riproduzione rapida/mini-lettore)**: riproduce gli ultimi 30 minuti direttamente all'interno del riquadro della fotocamera senza uscire dalla Live View.
   * **Controlli**: Riproduci/Pausa, timestamp e relativo offset (ad es. `-12:34`), cursore interattivo della timeline con segmenti di registrazione verde acqua, interruttore di velocità (`1x`, `2x`, `4x`) e pulsante di chiusura (`✕`).
   * **Zoom e panoramica**: lo zoom con selezione completamente interattivo e la panoramica tramite clic centrale funzionano all'interno del mini-player.
4. **Icona 1:1 (scala nativa)**: visualizza il video pixel per pixel alla risoluzione nativa senza allungamento (evidenziato in verde acqua brillante quando attivo).
5. **Icona lente di ingrandimento (Zoom interattivo)**: trascina un rettangolo per ingrandire digitalmente una regione:
   * **Zoom proporzionale**: tieni premuto **Maiusc** mentre trascini per bloccare le proporzioni 16:9.
   * **Zoom panoramica**: tieni premuto il **pulsante centrale del mouse** e trascina per eseguire la panoramica dell'immagine ingrandita (Live, Archivio e Mini-player).
   * **Ripristina**: fare clic sulla lente d'ingrandimento meno bordata di rosso per tornare al fotogramma intero.
6. **Icona a quattro frecce (controllo PTZ)**: mostrata solo sui canali con funzionalità PTZ (rilevamento automatico tramite ISAPI `PTZCtrlProxy` / `PTZCtrl`; rimane visibile se non è possibile determinare le funzionalità). Può essere disabilitato per registratore o per telecamera. Fare clic per attivare/disattivare il pad PTZ sullo schermo:
   * **Dpad a 8 direzioni**: tieni premuto per eseguire la panoramica/inclinazione/spostamento diagonale; rilasciare per fermarsi.
   * **Selettore di velocità (centro)**: `1–7` (predefinito `4`). Fare clic con il tasto sinistro più velocemente, fare clic con il tasto destro più lentamente.
   * **+ / −**: zoom ottico avanti/indietro mentre viene tenuto premuto.
   * **Trascina la maniglia e il pulsante Chiudi**: trascina la maniglia dell'impugnatura angolare per riposizionare il pad (fai doppio clic per reimpostare). Fare clic sul pulsante circolare di chiusura (`×`) nell'angolo in alto a destra per interrompere il movimento, nascondere il pad e riportare il focus della tastiera nella finestra.
   * **Tastiera**: i tasti freccia consentono di eseguire la panoramica/l'inclinazione mentre vengono tenuti premuti a schermo intero, layout 1x1 o quando il pad PTZ è aperto (`Esc` chiude il pad nella vista griglia). Il movimento si interrompe automaticamente in caso di perdita della messa a fuoco, cambio sorgente o uscita dallo schermo intero.

---

## 5. Layout dello schermo, preimpostazioni e barra degli strumenti

Gestisci i layout salvati nella scheda **Preimpostazioni** (icona a stella):
* **Crea nuove preimpostazioni**: aggiungi layout personalizzati con qualsiasi numero di colonne/righe (ad esempio 2x2, 3x3, 4x4).
* **Colore badge personalizzato e modalità di decodifica**: assegna un colore badge personalizzato e sostituisci la **Decodifica video (`Default` / `GPU` / `CPU`)** per layout.
* **Assegna e scambia telecamere**: trascina le telecamere da *Registratore Telecamere* o *Ricerca telecamera* su qualsiasi finestra (o seleziona un riquadro e fai clic su **+**). Trascina una vista su un'altra per scambiarle oppure fai clic con il pulsante destro del mouse su **Scambia viste**.

### Controlli della barra degli strumenti superiore
1. **Chiudi finestra (rosso ✕)**: richiede la conferma dell'uscita.
2. **Barra fissa**: blocca la barra superiore visibile o consente di nasconderla automaticamente.
3. **Schermo intero**: attiva/disattiva la modalità a schermo intero.
4. **Riduci a icona**: riduce a icona la finestra e ripristina il suo stato precedente.
5. **OPZIONI**: Apre il pannello laterale sinistro (registratori, layout, gruppi, impostazioni, importazione/esportazione, registro modifiche, informazioni).
6. **NUOVA FINESTRA**: Apre una finestra ausiliaria multi-monitor.
7. **SEARCH**: Apre la ricerca telecamera (`Ctrl+F` / `Ctrl+S`).
8. **STATO NVR**: indicatore di stato verde o rosso pulsante in apertura `NvrStatusDialog`.
9. **ARCHIVE**: Apre la finestra Archivio di riproduzione.
10. **MANUALE**: Apre questa finestra di documentazione.
11. **STATS**: attiva/disattiva il pannello sinistro delle statistiche di sistema.
12. **Blocca griglia (lucchetto)**: blocca le dimensioni della griglia contro modifiche accidentali.
13. **Pulsanti dimensione griglia (da 1x1 a 9x9)**: passa da 1 a 81 riquadri simultanei.
14. **Altre opzioni (menu Hamburger)**: Apre `Layout & Grid Tools`.
15. **Pulsanti preimpostati/Visualizza e raggruppa**: layout e pulsanti di gruppo con rendering dinamico.

### Strumenti di layout e griglia (`ToolsWindow`)
Il `ToolsWindow` aggiornato mostra l'intestazione della vista attiva, supporta lo schermo intero per le finestre ausiliarie e si chiude con `Esc`:
1. **Sblocca riquadro strumenti**: attiva/disattiva la sicurezza che impedisce modifiche accidentali.
2. **Divisione griglia personalizzata (`F2` / Mantieni)**: tieni premuto il pulsante delle dimensioni della griglia o selezionalo e premi **`F2`** per riprogrammarlo con una divisione asimmetrica personalizzata (ad esempio `2x3`, `1x4`).
3. **Rapporto geometrico**: forza **16:9** o **4:3** geometria della griglia.
4. **Adatta e ripristina finestre video**: Selettore `Stretch` / `Fit` / `Fill` integrato e pulsante **Ripristina finestre**.
5. **Modalità di decodifica per layout**: cambia il layout attivo tra *Default*, *GPU* e *CPU*.
6. **Operazioni di blocco della griglia e delle celle**: attiva/disattiva il blocco della griglia sincronizzato, **Unisci celle evidenziate** e **Dividi cella selezionata**.

### Gruppi di layout, caselle dock pieghevoli e ordinamento tramite trascinamento
L'editor riprogettato di **Gruppi di layout** presenta un layout a due colonne con un'**anteprima in tempo reale nella barra superiore**, ordinamento con trascinamento della selezione, separatori e attiva/disattiva **Nascosto/Solo gruppo/Sulla barra**.

#### Creazione, ridenominazione ed eliminazione di gruppi
1. Apri Opzioni (**{ICON:options}**) e seleziona **Gruppi di layout** (sotto **Preimpostazioni**).
2. Digita un nome in **Nuovo nome gruppo...** e fai clic su **Crea gruppo** (o premi **Invio**).
3. Fare clic sul campo del nome del gruppo per rinominarlo e confermare con **Invio**.
4. L'icona del cestino elimina solo il gruppo (i layout rimangono intatti). **Sciogli gruppo** rimuove tutti i gruppi contemporaneamente.

#### Assegnazione di layout e "Mostra anche come non raggruppati"
* Qualsiasi layout (**Personalizzato**, **Vista NVR** o **Griglia NVR**) può appartenere a uno o più gruppi.
* L'abilitazione di **Mostra anche come non raggruppato** mantiene un pulsante indipendente per quel layout sulla barra superiore oltre all'appartenenza al gruppo.

#### Pulsante compresso e casella espansa
* **Compresso**: corrisponde all'altezza di un pulsante di visualizzazione standard, visualizzando il nome del gruppo in maiuscolo (più il nome della visualizzazione attiva sotto quando è attiva una visualizzazione membro).
* **Espanso**: si anima in modo fluido in un contenitore delimitato con un'icona a forma di puntina, una freccia di compressione (`▾`) e pulsanti per tutte le visualizzazioni assegnate.

#### Bloccato e "Compresso per impostazione predefinita" ({ICON:pin})
* **Appuntato verticalmente (disattivato)**: rimane espanso finché non viene compresso manualmente.
* **Compresso per impostazione predefinita (attivato)**: si comprime automaticamente quando si fa clic all'esterno, si sposta dalla barra superiore, si nasconde la barra superiore o si espande un altro gruppo con compressione automatica.

#### Ordinamento tramite trascinamento e separatori di interruzione di riga (`↵`)
* Trascina i riquadri orizzontalmente nell'**ordine della barra superiore** per organizzare visualizzazioni, gruppi e separatori non raggruppati.
* Fare clic su **Aggiungi separatore** per inserire un indicatore `↵ New line` (divide le righe quando i gruppi adiacenti vengono espansi).
* Tutte le modifiche vengono sincronizzate in tempo reale tra la finestra principale e quella ausiliaria senza interrompere i flussi video.

---

## 6. Pannello Statistiche di sistema (Statistiche di sistema)

Scorre dal bordo sinistro di Live View per monitorare lo stato del computer e il carico delle applicazioni:
* **Grafici a doppia linea (sistema totale rispetto a KVision)**:
  * **CPU**: utilizzo complessivo della CPU del sistema insieme all'utilizzo della CPU del processo stesso di KVision.
  * **GPU/VRAM**: carico del core della scheda grafica e utilizzo della VRAM (sistema totale rispetto a KVision), più slot GPU attivi. Supporta GPU dedicate (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) e **GPU integrate** (Intel `i915`/`xe`, AMD APU, memoria GPU condivisa di Windows).
  * **RAM**: utilizzo della memoria di `kvision` e processi secondari.
  * **Rete**: bitrate in entrata effettivo in tutte le sessioni live, di archivio e di download attive.
* **Multithread (`StatsWorker`)**: la raccolta dei dati viene eseguita su un thread dedicato per evitare perdite di fotogrammi video.
* **Attiva/disattiva blocco**: fai clic su **Mantieni aperto** (icona a forma di puntina) per bloccare il pannello espanso.

---

## 7. Lettore archivio di riproduzione

Apri tramite l'icona di riproduzione/archivia su qualsiasi fotocamera o registratore per rivedere le registrazioni Hikvision sincronizzate su più canali.

### Cronologia e controlli:
* **Offset riavvolgimento configurabile**: L'apertura della riproduzione dell'archivio dalla Vista dal vivo salta indietro in base all'offset configurato in *Impostazioni → Riproduzione* (`playbackOffsetSeconds`).
* **Intervallo della timeline predefinita configurabile**: imposta la durata della timeline visibile predefinita (`playbackTimelineHours`) in *Impostazioni → Riproduzione*.
* **Pausa griglie grandi in archivio**: abilita `pauseLargeGridsOnArchive` (con una soglia della telecamera) per mettere in pausa le griglie live pesanti durante la revisione dei filmati di archivio.
* **Navigazione e zoom**: trascina la timeline a sinistra/destra con il mouse e ingrandisci gradualmente con la rotella di scorrimento.
* **Scorciatoie per lo zoom rapido**: pulsanti rotondi **1h**, **8h** e **24h** più l'icona **Centro (mirino)**.
* **Navigazione data**: **<** (previous day), **>** (giorno successivo), **Calendario**, **Aggiorna** (svuota la cache ed esegue nuovamente la query) e **Oggi**.
* **Salti di velocità e videoregistratore**: velocità di riproduzione **1x**, **2x**, **4x** e pulsanti di salto di **15**, **45**, **60** secondi.
* **Barre di disponibilità e follow automatico**: le barre colorate mostrano i segmenti registrati sul disco. La testina di riproduzione rossa viene tracciata continuamente e si centra automaticamente quando si esce dalla visualizzazione (messa in pausa durante il trascinamento manuale).

### Barra laterale della fotocamera di archivio
Elenca tutti i canali attivi (non disabilitati) sui registratori configurati:
* **Aggiungi e scambia (trascina e rilascia o fai clic)**: fai clic su un canale (o sul suo pulsante **+**) o trascinalo su qualsiasi slot giocatore senza interrompere i giocatori in esecuzione. Trascina i giocatori tra gli slot per scambiarli.
* **Menu contestuale**: fai clic con il pulsante destro del mouse su uno slot per cambiare flusso principale/secondario o chiudere il lettore.

---

## 8. Download delle registrazioni (Downloader)

Esporta gli intervalli di registrazione selezionati direttamente su MP4 dalla finestra Archivio di riproduzione:
1. Fare clic sull'icona di download (freccia giù) per la fotocamera.
2. Seleziona l'intervallo di tempo di inizio e di fine.
3. Scegli il percorso di destinazione.
4. Fai clic su **Scarica**.

### Funzionalità di download avanzate:
* **Download sequenziale di segmenti (parti da 1 GB)**: divide automaticamente lunghi intervalli in segmenti da ~1 GB e li scarica/rimuove in sequenza tramite file temporanei `.pspart` in `.mp4`.
* **Decrittografia al volo (Stream Encryption BETA)**: i registratori con un `streamKey` configurato decodificano e riproducono automaticamente i file `.mp4` riproducibili.
* **Cartella di download temporaneo personalizzata (`Default` / `Custom`)**: scegli una directory dedicata per i file temporanei `.pspart` in *Impostazioni → Salvataggio*: ideale per unità USB, condivisioni NAS o cartelle sincronizzate sul cloud.
* **Visualizzazione dell'avanzamento complessivo**: visualizza sia l'avanzamento della parte corrente che la percentuale complessiva su tutti i segmenti.
* **Pulizia IP nome file**: rimuove automaticamente gli indirizzi IP del registratore dai nomi dei file di video e istantanee (ad esempio `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Impostazioni avanzate e personalizzazione nella finestra Opzioni

La barra laterale Opzioni è organizzata in chiare schede principali e sottoschede (*Dettagli finestra* e *Strumenti layout e griglia* si aprono contestualmente facendo clic con il pulsante destro del mouse o tramite il menu hamburger):

### 1. Registratori (icona del server)
Gestione completa della connessione NVR/DVR Hikvision che include porte SDK/HTTP/RTSP, chiave Stream, attivazione/disattivazione PTZ, ripristino del layout e gestione della telecamera con commutazione dei canali inattivi (vedere Sezione 3).

### 2. Preimpostazioni/Visualizzazioni (Icona Stella)
Crea layout di griglia salvati, riordina tramite **trascina e rilascia**, attiva/disattiva la visibilità della barra superiore, scegli un **colore badge** e sostituisci la **Decodifica video (`Default` / `GPU` / `CPU`)** per layout.

#### 2a. Gruppi di layout (sotto Predefiniti)
Editor a due colonne con anteprima live nella barra superiore: gruppi incorniciati comprimibili, **Compresso per impostazione predefinita** / impostazioni predefinite pin, **Interruzione di riga** (`↵`) separatori, *Nascosto / Solo gruppo / Sulla barra* attiva/disattiva e ordinamento drag-and-drop (vedere Sezione 5).

### 3. Impostazioni (icona dell'ingranaggio)
* **Generale**:
  * **Consenti l'esecuzione di più istanze dell'applicazione** (modalità a istanza singola per impostazione predefinita).
  * **Limite finestra ausiliaria** (`0–3`).
  * **Ricorda la posizione delle finestre, i monitor e le finestre aperte dopo il riavvio** (`rememberWindowPlacement`).
  * **Ricorda la vista caricata nelle finestre ausiliarie dopo il riavvio** (`rememberAuxiliaryLayouts`).
  * **Ripristina le posizioni predefinite delle finestre**: sposta la finestra principale e tutte le finestre ausiliarie aperte sul monitor principale senza interrompere i flussi live.
  * **Genera log diagnostici completi** (`kvision_diagnostic.log`) — attivabile anche in tempo reale senza riavvio dalla WebUI.
  * **Controlla automaticamente la presenza di aggiornamenti** (ogni 12 ore), **Silenziamento pulsante di aggiornamento disattivato** e **Canale di aggiornamento personalizzato** (`updateChannel`).
* **Stazione fotocamera**:
  * **Impedisci la sospensione del computer mentre KVision è aperto** (abilitato per impostazione predefinita).
  * **Previene l'oscuramento dello schermo e il salvaschermo mentre KVision è aperto** (abilitato per impostazione predefinita; su Linux, riacquisisce automaticamente gli inibitori D-Bus se i servizi desktop si avviano in ritardo o si riavviano).
  * **Avvia KVision a schermo intero quando accedo** (Linux XDG si avvia automaticamente all'esterno di Flatpak; chiave di registro di Windows `HKCU\...\Run`; disabilitata per impostazione predefinita).
* **Audio**:
  * **Disattiva completamente l'audio**.
  * **L'ingrandimento della fotocamera a schermo intero non riattiva l'audio**.
* **Monitoraggio dello stato dell'NVR (`NvrMonitoring`)**:
  * Commuta individualmente per errori offline/login, sovraccarico della CPU (>85%), errori hardware del registratore, errori HDD, unità non formattate e unità complete senza sovrascrittura del loop.
* **Riproduzione**:
  * Offset di riavvolgimento predefinito (`playbackOffsetSeconds`), intervallo di timeline predefinito (`playbackTimelineHours`) e **Pausa visualizzazione live su griglie di grandi dimensioni quando l'archivio è aperto** (`pauseLargeGridsOnArchive` + soglia).
* **Salvataggio**:
  * Percorso delle istantanee predefinito, percorso delle registrazioni predefinito e **Cartella di download temporanea (`Default` / `Custom`)** per i file `.pspart`.
* **Configurazione multimediale di sistema (FFmpeg)**:
  * Opzioni FFmpeg predefinite globali per le nuove fotocamere (consigliato: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) e il pulsante **Aggiorna tutte le fotocamere**.
  * > [!CONSIGLIO]
  * > Nelle configurazioni precedenti, modificare `-analyzeduration 0` in `-analyzeduration 100000` (0,1 s) in modo che le telecamere senza tracce audio non vadano in stallo per il timeout di 5 secondi di FFmpeg.
  * `-fflags nobuffer` riduce la latenza ma può balbettare su collegamenti instabili; `-flags low_delay` accelera il rendering ma potrebbe macchiare i flussi di fotogrammi B in movimento veloce.
  * Seleziona **"Ignora le impostazioni FFmpeg globali"** nella finestra di dialogo Impostazioni finestra individuale per escludere quel riquadro dagli aggiornamenti collettivi.
* **Lingua**: impostazione predefinita del sistema più **22 lingue aggiuntive** (23 lingue in totale).

#### 3a. Interfaccia utente (in Impostazioni)
* **Impostazioni del menu contestuale (9 opzioni)**: Abilita il menu di scelta rapida, Consenti lo scambio delle finestre, Abilita *Rimuovi telecamera*, Abilita *Rinomina*, Consenti la modifica delle impostazioni della vista, Abilita *Selezione flusso*, Consenti la modifica delle proporzioni della vista (*Adattamento video*), Abilita l'unione e la divisione delle finestre e Abilita *Aggiungi telecamera*.
* **Adattamento video**: modalità globale `Stretch` / `Fit` / `Fill` e pulsante **Reimposta finestre**.
* **Sovrapposizioni viewport**: stato del canale (in alto a sinistra), informazioni sulla telecamera (in basso a sinistra), **dettagli di decodifica nel badge**, icone di controllo solo al passaggio del mouse, campi informazioni solo al passaggio del mouse, **dimensione carattere badge viewport (`viewportBadgeFontSize`)** e **trasparenza dello sfondo della barra delle azioni e del volume (`0%–100%`)**.
* **Comportamento della barra superiore e della finestra**: mostra la barra superiore per impostazione predefinita, **altezza del trigger al passaggio del mouse (px)**, **nascondi ritardo (ms)**, **trasparenza dello sfondo della barra superiore (`0%–100%`)**, nascondi il cursore del mouse a schermo intero e **disabilita l'animazione dello zoom della finestra**.

#### 3b. Decodifica e qualità (in Impostazioni)
L'accelerazione hardware è **rigorosamente opzionale** — KVision utilizza per impostazione predefinita la decodifica della CPU:
* **Decodifica video (GPU/CPU)**:
  * Modalità globale: `CPU` (predefinito) o `Auto (GPU)`.
  * Soglia della telecamera con layout automatico (`maxGpuStreams`) e **limite slot GPU condiviso simultaneo (`1–64`, `maxGpuSlots`)** su tutte le finestre (le modifiche in tempo reale si ribilanciano gradualmente dopo 300 ms).
  * **Priorità a schermo intero** e **protezione di sicurezza VRAM/RAM** automatica (NVML, Linux DRM sysfs, Windows DXGI) con un interruttore automatico del driver di 30 secondi e indicatore di stato `VRAM limit`.
  * **Consenti la decodifica GPU nelle finestre ausiliarie** e **Mostra i dettagli della decodifica nel badge viewport**.
  * Sostituzioni per layout (*Predefinito/GPU/CPU*).
* **Profilo prestazionale (hardware debole)** (indipendente dalla decodifica CPU/GPU):
  * **Normale (completo)**: risoluzione nativa, ridimensionamento uniforme, FPS senza limiti (impostazione predefinita).
  * **Eco (Liscio)**: Limite FPS della griglia configurabile (`5 / 8 / 10 / 12 / 15`), salto dei fotogrammi B, downscaling intelligente dei flussi più ampi da `960 px` a `640 px` (lasciando intatti i flussi secondari regolari) e livellamento della griglia disabilitato.
  * **Ultra-Eco (keyframe)**: fotogrammi chiave solo su griglie con più di 4 telecamere.
  * La qualità nativa completa e gli FPS vengono ripristinati automaticamente a schermo intero, modalità 1:1 e riproduzione rapida.
* **Metti in pausa la decodifica e il rendering video quando la finestra è ridotta a icona**: pausa per finestra su Windows, X11 e Wayland/KWin mantenendo attive le connessioni RTSP.
* **Streaming telecamera globale**: cambia tutte le telecamere *Auto* a livello globale tra `Auto`, `Main stream` e `Sub-stream` (le telecamere bloccate manualmente mantengono la loro scelta).

#### 3c. Controllo remoto: LAN WebUI (in Impostazioni)
Pannello di controllo web di rete locale integrato (**disabilitato per impostazione predefinita**):
* **Protocollo e sicurezza**: impostazione predefinita su **HTTPS (TLS 1.2+)** con un certificato autofirmato generato automaticamente (o `.crt`/`.key` personalizzato), autenticazione Digest HTTP, nome workstation configurabile e porta (impostazione predefinita `8787`).
* **Funzionalità dell'interfaccia utente Web**:
  * Controlli per finestra per ciascuna finestra principale e ausiliaria (cambio di layout, schermo intero, apertura/chiusura finestre ausiliarie, sovrapposizione **Identificazione monitor** di 3 secondi, alternanza posizionamento/persistenza visualizzazione, ripristino delle posizioni delle finestre).
  * **Anteprima griglia live**: supporta fino a `9×9` (81 telecamere), istantanee su richiesta che preservano le proporzioni e `Video fit` e un interruttore **Nascondi badge**.
  * GPU/CPU remota, limiti slot, profilo prestazioni, dimensione carattere badge, sovrapposizione e controlli del menu contestuale.
  * Grafici statistici a doppia linea in tempo reale (CPU/GPU/VRAM/RAM/rete).
  * **Stato NVR modale** (dettagli errore, disattivazione audio per registratore, *Controlla ora*).
  * **Gestione backup (`ConfigBackup`) ed esportazione/importazione**: rileva `backups/` e `KVision.conf.bak`, crea nuovi backup (`0600`), supporta il ripristino e l'importazione locale lato host con un **backup di sicurezza obbligatorio** e una **doppia conferma**. I download richiedono **HTTPS** e offrono **nessuna password** (oscurando password/hash WebUI, password NVR, `streamKey` e credenziali URL RTSP) o **completo** (dopo un avviso di sicurezza).
  * **Attiva/disattiva registrazione diagnostica** e download del registro in tempo reale, **Visualizzatore del registro di controllo** di sola lettura, controllo degli aggiornamenti e riavvio remoto.
* **Controllo dell'accesso IP (solo desktop/CLI, Default-Deny)**: consente reti LAN private (RFC 1918) e localhost per impostazione predefinita. Supporta IP individuali, sottoreti CIDR e intervalli IPv4 (la lista bloccata sovrascrive sempre la lista consentita), un tester IP in tempo reale, avvisi pubblici/caratteri jolly e IP bloccati di recente con un solo clic *+ Consenti*.
* **Registro di controllo di 30 giorni (`remote_audit.jsonl`)**: registro persistente riservato al solo proprietario di accessi, blocchi, IP bloccati, eventi del server e azioni dell'interfaccia utente Web con filtro per categoria (*Tutti/Accessi/Azioni/Bloccati*) e ricerca. La conservazione (predefinito `30` giorni, intervallo `1–3650`) è intenzionalmente modificabile solo tramite `KVision.conf` o CLI.

### 4. Importa/Esporta (Icona Backup)
Trasferisci configurazioni complete (`KVision.conf` / `KVision.ini`) tra Linux e Windows con la sanificazione automatica del percorso, la pulizia delle cartelle incompatibili/del percorso del certificato TLS, un backup di sicurezza prima dell'importazione e le informazioni sul percorso del file di configurazione attivo.

### 5. Registro modifiche (icona documento/orologio)
Cronologia interattiva delle versioni di KVision, nuove funzionalità e correzioni di bug.

### 6. Informazioni (icona Informazioni)
Informazioni sulla versione, crediti dell'autore, credito originale `cctv-viewer`, collegamenti GitHub/supporto e collegamenti a script di repository utili in `tools/`.

---

## 10. Scorciatoie da tastiera e controlli del mouse

### Scorciatoie da tastiera:
| Tasto/Scorciatoia | Azione |
|---|---|
| **Cazzo** / **F11** | Attiva/disattiva la modalità a schermo intero. |
| **M** | Disattiva/attiva audio (telecamera attiva con audio). |
| **Spazio** | Riproduci/Pausa nella finestra Archivio riproduzione. |
| Da **Alt + 1** a **Alt + 9** | Passa all'indice di preimpostazione/layout da 1 a 9. |
| **Alt + Freccia sinistra** | Passa alla preimpostazione/layout precedente. |
| **Alt + Freccia destra** | Passa alla preimpostazione/layout successivo. |
| **Tasti freccia (Su/Giù/Sinistra/Destra)** | Naviga nella selezione attiva tra le finestre della telecamera. |
| **Maiusc + tasti freccia** | Seleziona più finestre adiacenti (ad esempio per l'unione delle celle). |
| **Ctrl+F** / **Ctrl+S** | Apri/attiva la ricerca della telecamera. |
| **Ctrl+N** | Apri una nuova finestra ausiliaria. |
| **Ctrl+Q** | Esci da KVision (con richiesta di conferma). |
| **F2** | Modifica la divisione personalizzata della griglia in *Strumenti layout e griglia*. |
| **+** / **-** | Zoom ottico avanti/indietro (telecamere Hikvision compatibili con PTZ). |
| **Tasti freccia** (schermo intero/1x1/pad PTZ aperto) | Telecamere Hikvision con funzionalità Pan/Tilt PTZ mentre vengono tenute in mano; rilasciare per fermarsi. |
| **Maiusc** (trascina selezione) | Blocca le proporzioni 16:9 durante lo zoom interattivo. |
| **Esci** | Esci dallo schermo intero/chiudi le finestre di dialogo attive, chiudi il pad PTZ, *Opzioni/Impostazioni*, *Videocamere registratore* o *Strumenti layout e griglia*. |

### Interazione con il mouse:
* **Pulsante sinistro del mouse**:
  * **Fai doppio clic** sul riquadro della fotocamera per ingrandirla a schermo intero; fare nuovamente doppio clic per ripristinare la griglia.
  * Trascina la timeline nell'archivio di riproduzione per una navigazione fluida.
* **Pulsante centrale del mouse (clic con la rotellina e trascinamento)**:
  * Panoramica di video ingranditi digitalmente (Live, Archivio e Mini-player).
* **Pulsante destro del mouse (menu contestuale)**:
  * Apre azioni rapide per il riquadro su cui si è fatto clic (rimuovi, rinomina, aggiungi telecamera, selezione flusso principale/secondario, proporzioni, unisci/dividi, impostazioni viewport).
* **Rotella di scorrimento del mouse**:
  * Ingrandisci la timeline nell'archivio di riproduzione.

---

## 11. Acquisizione di istantanee e configurazione del percorso

Cattura istantanee di alta qualità da qualsiasi viewport in Live View o Playback Archive.

### Scattare istantanee:
1. Fai clic sull'icona della fotocamera in sovrapposizione nell'angolo in basso a destra di qualsiasi finestra.
2. Il fotogramma viene salvato come JPEG (qualità 98, praticamente senza perdita di dati).
3. L'icona della fotocamera lampeggia in arancione (`#ff7a00`) per 1 secondo per confermare.
4. **Risoluzione completa**: le istantanee dell'archivio vengono acquisite alla risoluzione nativa completa del decodificatore del flusso, indipendentemente dalla dimensione del riquadro o dal ridimensionamento della visualizzazione.

### Salvataggio delle configurazioni del percorso:
1. Vai a **Impostazioni** (icona a forma di ingranaggio).
2. In **Salvataggio**, configura:
   * **Percorso istantanee predefinito**: cartella per le istantanee (per impostazione predefinita è la cartella Immagini del sistema operativo, ad esempio `Pictures/CCTV`).
   * **Percorso di registrazione predefinito**: cartella per i clip MP4 scaricati (per impostazione predefinita è la cartella Video del sistema operativo, ad esempio `Videos/CCTV`).
   * **Cartella di download temporaneo (`Default` / `Custom`)**: Cartella per file temporanei `.pspart` creati durante le esportazioni MP4.
3. Facendo clic su `...` si apre il selettore di cartelle del sistema operativo nativo.
4. **Comportamento del pulsante del browser**: si apre nel percorso configurato, se esiste; altrimenti torna alla tua home directory.

### Impostazioni dell'interfaccia utente (UI):
1. Vai su **Impostazioni → Interfaccia utente**.
2. Personalizza le sovrapposizioni e la leggibilità dei riquadri:
   * **Mostra lo stato del canale nell'angolo in alto a sinistra** (abilitato per impostazione predefinita).
   * **Mostra informazioni sulla fotocamera nell'angolo in basso a sinistra** (abilitato per impostazione predefinita).
   * **Mostra dettagli di decodifica nel badge viewport** (disabilitato per impostazione predefinita): mostra il driver GPU/CPU e la VRAM stimata.
   * **Mostra icone di controllo solo al passaggio del mouse** (abilitato per impostazione predefinita).
   * **Mostra campi informazioni solo al passaggio del mouse** (disabilitato per impostazione predefinita).
   * **Dimensione carattere badge viewport** e **Trasparenza dello sfondo della barra delle azioni e del volume** (`0%–100%`).

---

## 12. Controllo remoto CLI headless e ispezione della versione (SSH/Console)

KVision include una modalità console headless che funziona **senza un server di visualizzazione desktop (`DISPLAY` / Wayland)**, rendendolo ideale per la gestione di una workstation con telecamera su SSH. Comunica con l'istanza desktop in esecuzione tramite un socket IPC locale con ambito utente (`kvision-ctl-<hash>`): su Linux, `libPlayCtrl.so` è caricato in modo lento, quindi stdout e l'output `--json` non contengono rumore `XOpenDisplay`.

### Comandi di base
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

### Opzioni comuni

* `-c, --config <path>`: seleziona come target un file `KVision.conf` / `KVision.ini` personalizzato.
* `--demo`: sceglie come target un'istanza isolata in modalità `--demo`.
* `--json`: output JSON leggibile dalla macchina (funziona perfettamente con `jq`).
* `--require-running`: esce con un errore se non è in esecuzione alcuna istanza KVision corrispondente.
* `-u, --user <name>`: nome utente Digest HTTP.
* `--password-prompt` / `--password-stdin` — inserisci la password in modo sicuro senza lasciarla nella cronologia della shell o `ps` (minimo 8 caratteri).
* `-p, --port <1024-65535>`: porta di ascolto WebUI (predefinita `8787`).
* `--https` / `--http`: pubblicato su TLS 1.2+ (impostazione predefinita) o HTTP semplice.
* `--cert <path>` / `--key <path>` / `--regen-cert`: utilizza file chiave/certificato PEM personalizzati o rigenera il certificato autofirmato.
* `--station-name <name>`: nome della workstation personalizzata mostrato nell'intestazione WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>`: attiva/disattiva l'accesso RFC 1918 LAN e host locale.
* `--allow-ip <rules>` / `--block-ip <rules>`: lista consentita e lista bloccata dell'intervallo IP/CIDR/IPv4 (la lista bloccata sovrascrive sempre la lista consentita).
* `--audit-retention <days>`: periodo di conservazione del registro di controllo (`1–3650` giorni).

### Fallback offline e note sulla sicurezza

* **Quando KVision non è in esecuzione**, `kvision remote enable|config|disable` convalida tutti gli input e li salva offline su `KVision.conf` (incluso il Digest `passwordHash`) in modo che si applichino automaticamente al successivo avvio. Passa `--require-running` negli script di automazione per richiedere un'istanza live.
* **Quando KVision è in esecuzione**, gli aggiornamenti si applicano immediatamente e si sincronizzano in tempo reale su *Impostazioni → Controllo remoto* se la finestra Impostazioni è aperta.
* **Proprietà dell'utente**: Il socket IPC locale è limitato allo stesso utente del sistema operativo che esegue KVision sul desktop. Se ti connetti tramite SSH come `root`, esegui `sudo -u <desktop-user> kvision remote ...`.
* Funziona in modo identico con i binari pacchettizzati e i file `.AppImage` (usa il percorso completo di `.AppImage` se non è in `$PATH`).
