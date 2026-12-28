# Manuel d'utilisation pour KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Soutenez KVision :** Si vous trouvez ce logiciel utile et aimez l'utiliser, vous pouvez soutenir son développement en [m'achetant un café](https://buymeacoffee.com/arkanis) ! ☕

> [!NOTE]
> Ce manuel d'instructions a été automatiquement traduit et formaté avec l'aide de l'intelligence artificielle (IA).

**KVision** est une application de bureau avancée de classe VMS (Video Management System) conçue pour la visualisation simultanée de flux vidéo en direct (RTSP/ONVIF) et l'intégration avec les enregistreurs Hikvision NVR/DVR (à la fois en mode Live et en mode d'archive de lecture).

Le programme a été optimisé pour la stabilité, le bon fonctionnement (60 FPS) et une consommation minimale de ressources système.

---

## Table des matières
1. [Description des actions des boutons](#1-description-of-button-actions)
2. [Installation et lancement](#2-installation-and-launching)
3. [Gestion des enregistreurs NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Vue en direct et superpositions de fenêtres](#4-live-view-and-viewport-overlays)
5. [Dispositions d'écran, préréglages et barre d'outils](#5-screen-layouts-presets-and-toolbar)
6. [Panneau de statistiques du système (Statistiques du système)](#6-system-statistics-panel-system-stats)
7. [Lecteur d'archives de lecture](#7-playback-archive-player)
8. [Téléchargement d'enregistrements (téléchargeur)](#8-downloading-recordings-downloader)
9. [Paramètres avancés et personnalisation dans la fenêtre Options](#9-advanced-settings-and-customization-in-options-window)
10. [Raccourcis clavier et commandes de la souris](#10-keyboard-shortcuts-and-mouse-controls)
11. [Prise d'instantanés et configuration du chemin](#11-taking-snapshots-and-path-configuration)
12. [Télécommande CLI sans tête et inspection de version (SSH / Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Description des actions des boutons

Cette section décrit la signification de toutes les icônes et boutons utilisés dans l'application.

### Barre d'outils supérieure
* {ICON:quit} **Fermer la fenêtre** : demande une confirmation et quitte l'application proprement.
* {ICON:pin} **Pin Bar** : verrouille la barre supérieure développée ou lui permet de se masquer automatiquement lorsque le pointeur s'éloigne.
* {ICON:fullscreen} **Plein écran** : bascule en mode plein écran pour la fenêtre active.
* {ICON:minimize} **Réduire** : Réduit la fenêtre de la barre des tâches système.
* {ICON:options} **Options** : ouvre ou ferme le panneau latéral avec les enregistreurs, les mises en page, les paramètres et les outils.
* {ICON:new_window} **Nouvelle fenêtre** : ouvre une fenêtre auxiliaire indépendante pour la visualisation de caméras multi-moniteurs.
* {ICON:search} **Recherche de caméra (`Ctrl+F` / `Ctrl+S`)** : ouvre la recherche rapide de caméra par nom ou IP sur tous les enregistreurs et mises en page.
* {ICON:nvr_status} **État de santé du NVR** : indicateur de surveillance vert (OK) ou rouge clignotant (erreur) — cliquez pour ouvrir `NvrStatusDialog`.
* {ICON:archive} **Archiver** : Ouvre la fenêtre Archive de lecture.
* {ICON:instructions} **Manuel** : ouvre cette fenêtre de manuel d'utilisation.
* {ICON:stats} **Statistiques** : bascule le panneau de surveillance du système de gauche (CPU, RAM, GPU, VRAM, réseau).
* {ICON:lock} **Verrouiller la grille** : empêche la modification ou le redimensionnement accidentel de la grille de la caméra.
* {ICON:hamburger} **Plus d'options** : ouvre les outils avancés de mise en page et de grille (rapport hauteur/largeur, décodage, fusion de cellules asymétriques).

### Superpositions de fenêtres (caméras)
* {ICON:snapshot} **Instantané** : capture une image JPEG pleine résolution directement à partir du décodeur.
* {ICON:play} **Camera Archive** : ouvre la lecture d'archive pour cette caméra avec le décalage de rembobinage configuré.
* {ICON:quick_play} **Lecture rapide (mini-lecteur)** : lit les 30 dernières minutes directement dans la vignette de la caméra sans quitter Live View ni ouvrir la fenêtre d'archive complète.
* {ICON:grid_1x1} **Mode 1:1** : affiche la vidéo à sa résolution native en pixels sans étirement.
* {ICON:zoom_in} **Zoom avant** : active le zoom de sélection interactif. Maintenez `Shift` tout en faisant glisser pour verrouiller un rapport 16:9. Maintenez enfoncé et faites glisser le bouton central de la souris pour effectuer un panoramique sur la vue agrandie.
* {ICON:zoom_out} **Réinitialiser le zoom** : Quitte le zoom numérique et restaure le cadre complet de la caméra.
* {ICON:ptz} **Contrôle PTZ** : ouvre le D-pad à 8 directions à l'écran, le sélecteur de vitesse (`1–7`), le zoom optique (`+` / `−`), la poignée de déplacement et le bouton de fermeture (`×`) pour les caméras Hikvision compatibles PTZ.
* {ICON:speaker_unmute} **Mute Audio** : indique l'audio actif ; cliquez pour couper le son.
* {ICON:speaker_mute} **Réactiver l'audio** : indique que l'audio est coupé ; cliquez pour réactiver le son.

### Fenêtre d'archive de lecture

**Barre supérieure :**
* {ICON:close} **Fermer** : ferme la fenêtre Playback Archive.
* {ICON:pin} **Pin Bar** : verrouille la barre supérieure développée ou permet le masquage automatique.
* {ICON:fullscreen} **Plein écran** : bascule en mode plein écran.
* {ICON:sidebar} **Afficher/Masquer la barre latérale** : bascule la barre latérale de la liste des caméras et des enregistreurs.
* {ICON:timeline_show} / {ICON:timeline_hide} **Afficher/Masquer la chronologie** : bascule la chronologie inférieure et les commandes de navigation.
* {ICON:video_folder} **Dossier Vidéos** : ouvre le dossier système contenant les clips MP4 téléchargés.
* {ICON:photo_folder} **Dossier d'instantanés** : ouvre le dossier système contenant les instantanés enregistrés.
* Boutons de grille `1x1`, `1x2`, `2x1`, `2x2` : Basculez la lecture simultanée entre 1, 2 (horizontale/verticale) ou 4 caméras.

**Barre inférieure et chronologie :**
* {ICON:prev_day} **Jour précédent** : Passe aux enregistrements de la journée précédente.
* {ICON:calendar_select} **Sélecteur de dates (Calendrier)** : ouvre un calendrier interactif pour choisir une date.
* {ICON:next_day} **Jour suivant** : passe aux enregistrements du jour suivant.
* {ICON:today} **Aujourd'hui** : revient directement aux enregistrements d'aujourd'hui.
* {ICON:refresh_recordings} **Actualiser les enregistrements** : efface le cache et réinterroge l'enregistreur pour les segments disponibles.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zoom sur la chronologie** : définit la durée visible de la chronologie sur 1 heure, 8 heures ou 24 heures.
* {ICON:timeline_center} **Centrer la chronologie** : centre la vue de la chronologie sur la tête de lecture actuelle.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Vitesse de lecture** : Bascule entre la vitesse 1x, 2x et 4x.
* {ICON:download} **Télécharger** : ouvre l'outil d'exportation d'enregistrement pour enregistrer un clip sur le disque.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Retour** : rembobine de 60, 45 ou 15 secondes.
* {ICON:play} / {ICON:pause} **Lecture / Pause** : démarre ou met en pause la lecture des archives.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Sauter en avant** : Avance de 15, 45 ou 60 secondes.

**Autres icônes de diagnostic et de contrôle :**
* {ICON:calendar} **Calendrier** : actions liées au calendrier.
* {ICON:clock} **Time** : navigation temporelle et sélection de plage.
* {ICON:zoom} **Échelle** : zoom des vues et des chronologies.
* {ICON:timeline_toggle} **Timeline Toggle** : visibilité et actualisation de la chronologie.
* {ICON:trash} **Supprimer** : supprime en toute sécurité les enregistreurs ou les mises en page configurés.
* {ICON:warning} **Avertissement** : avis système importants et boîtes de dialogue de confirmation.

---

## 2. Installation et lancement

Les packages prédéfinis pour toutes les plates-formes prises en charge sont publiés sur [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installateur :** Téléchargez et exécutez `KVision-windows-x64-setup.exe`.
* **Portable :** Extrayez `KVision-windows-x64.zip` dans n'importe quel dossier et exécutez `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Pour installer à partir du package prédéfini :
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Cela installe l'application, le lanceur `.desktop` et les bibliothèques Hikvision SDK sous `/usr/lib/kvision`.

### Debian / Ubuntu (`.deb` pré-construit)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora/RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux portable (AppImage)
Rendre exécutable et exécuter (mises à jour delta prises en charge via le fichier `.zsync` associé) :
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

### Construire à partir des sources (Linux)
Si vous préférez construire manuellement :

1. Installez les dépendances de build et d'exécution. Sur Arch Linux/CachyOS :
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configurer avec CMake :
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compiler:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Installer:
   ```bash
   sudo cmake --install build
   ```

### Construire sur Ubuntu / Debian (et dérivés)

#### Option A : Script d'installation rapide (recommandé)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Option B : construction manuelle étape par étape
1. Activez le référentiel `universe` (requis sur Ubuntu 22.04 / 24.04 pour les packages multimédia Qt5) et installez les dépendances :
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
2. Configurez et construisez :
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Installer:
   ```bash
   sudo cmake --install build
   ```

### Lancement et indicateurs CLI utiles
Lancez KVision depuis le menu de votre application ou en exécutant :
```bash
kvision
```

Indicateurs de démarrage courants :
* `--full-screen` — démarre immédiatement en mode plein écran (également utilisé par le démarrage automatique de connexion).
* `-c, --config <path>` — utilise un fichier de configuration `KVision.conf` / `KVision.ini` personnalisé.
* `--verbose` — imprime des journaux de diagnostic détaillés sur la console (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — lance le mode démo isolé avec des caméras virtuelles et une simulation PTZ (ne touche pas à votre configuration réelle).
* `--auxiliary` — indicateur interne utilisé lors de la génération de fenêtres multi-moniteurs auxiliaires.

Les commandes CLI sans tête (`kvision version`, `kvision status`, `kvision remote ...`) qui s'exécutent sans serveur d'affichage sont documentées dans la [Section 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Dépannage : affichage en direct et flux vidéo (Ubuntu / Debian)

#### Les caméras sont détectées, mais les vignettes affichent un écran noir ou un point d'exclamation
1. **Plugins QtMultimedia manquants sur Ubuntu :**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Sans `libqt5multimedia5-plugins`, Qt Quick `VideoOutput` ne peut pas restituer les images décodées.

2. **Protocole de transport RTSP (UDP bloqué) :**
   La plupart des routeurs (en particulier avec la redirection NAT/port) et de nombreux enregistreurs Hikvision bloquent les paquets UDP. Ouvrez **Enregistreurs**, modifiez l'enregistreur et faites passer **RTSP Transport** de `Auto` ou `UDP` à **`TCP`**.

3. **Installation complète requise (`sudo cmake --install build`) :**
   N'exécutez pas KVision directement depuis `build/` sans l'installer. `sudo cmake --install build` copie les bibliothèques du SDK Hikvision dans `/usr/lib/x86_64-linux-gnu/kvision`, ce qui est requis pour la lecture des archives.

4. **Testez le flux RTSP en dehors de KVision :**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Si `ffplay` joue correctement avec `-rtsp_transport tcp` alors que KVision affiche un écran noir, installez `libqt5multimedia5-plugins`.

5. **Testez localement avec le simulateur NVR intégré :**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Ajoutez un enregistreur dans KVision en utilisant l'IP `127.0.0.1`, le port HTTP `17080`, le port RTSP `17554`, l'utilisateur `admin`, le mot de passe `12345` et le transport `TCP`, puis cliquez sur **Détecter les caméras** et enregistrez. Si des graphiques de test avec des horloges en direct apparaissent, KVision fonctionne correctement et le problème réside dans les paramètres réseau ou physiques du NVR.

### Dépannage de la mise à l'échelle de l'affichage (KDE Plasma)

Depuis la version 2.4.4, KVision détecte et applique automatiquement la mise à l'échelle fractionnée du bureau (125 %, 145 %, 150 %) configurée dans KDE Plasma.

#### Prise en charge native de Wayland
Pour une mise à l'échelle et des performances optimales sous Wayland, installez `qt5-wayland` (Arch / Manjaro / CachyOS) ou `qtwayland5` (Debian / Ubuntu / Linux Mint) :
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Remplacement de la mise à l'échelle manuelle
Pour forcer un facteur d'échelle spécifique (par exemple, **150 %**) :
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Gestion des enregistreurs NVR/DVR

Pour configurer un enregistreur Hikvision :
1. Ouvrez le panneau d'options latéral et sélectionnez l'onglet **Enregistreurs** (icône du serveur).
2. Entrez les paramètres de connexion de l'appareil :
   * **Adresse IP** : Adresse réseau de l'enregistreur.
   * **Port SDK** : port du SDK Hikvision (par défaut `8000`).
   * **Port HTTP/ISAPI** : port HTTP/ISAPI pour la découverte de la caméra et les vérifications des capacités PTZ (par défaut `80`).
   * **Port RTSP** : port de streaming vidéo RTSP (par défaut `554`).
   * **Transport RTSP** : `TCP`, `UDP` ou `Auto` (`TCP` est recommandé).
   * **Nom d'utilisateur** : nom d'utilisateur de l'enregistreur (par exemple `admin`).
   * **Mot de passe** : mot de passe de l'enregistreur.
   * **Clé de flux (BETA, facultatif)** : pour les enregistreurs avec Hikvision *Stream Encryption* activé, entrez le code de vérification sensible à la casse (comprend une bascule afficher/masquer). Permet le décryptage AES-128 pour l'affichage en direct (via SDK), la lecture d'archives, les vignettes et les téléchargements MP4 décryptés à la volée. Étant donné que la vidéo cryptée est décodée sur le processeur plutôt que sur le GPU, laissez ce champ vide pour les enregistreurs non cryptés.
   * **Désactiver la bascule PTZ** : masque les commandes PTZ pour tous les canaux de cet enregistreur (utile pour les DVR analogiques avec caméras fixes).
3. Cliquez sur **Connecter** (ou **Enregistrer**).
4. KVision détecte automatiquement les caméras actives (canaux) et les ajoute à la liste des enregistreurs.
5. **Actions à code couleur et disposition de restauration du NVR** : Les boutons d'action de la carte enregistreur sont codés par couleur pour une numérisation rapide. Si la disposition de grille prédéfinie d'un enregistreur a été supprimée, cliquez sur **Restaurer la disposition NVR** pour la recréer (automatiquement désactivée lorsqu'une disposition existe déjà, y compris celles masquées).
6. **Fenêtre de la liste des caméras (`NvrCamerasWindow`)** : cliquez sur l'icône du moniteur sur une carte enregistreur pour ouvrir la liste des caméras en mosaïque. À partir de là, vous pouvez :
   * **Générer des vignettes** : récupère des instantanés d'arrière-plan à partir des sous-flux afin que vous puissiez reconnaître rapidement les caméras.
   * **Désactiver les canaux NVR/DVR inactifs** : utilisez des bascules par canal ou en masse (*Sélectionner/désélectionner tout*, *Afficher les canaux désactivés*). Les canaux désactivés sont omis de la barre latérale d'archives (en ignorant les requêtes de rétention et de mouvement inutiles), la recherche de caméra, la génération de vignettes par lots, *Ajouter tous les canaux* et le dimensionnement de la grille prédéfinie du NVR tout en préservant les noms personnalisés lors de la redécouverte.
   * **Désactiver le PTZ par caméra** : bascule rapide pour masquer les commandes PTZ pour un canal individuel.
   * **Ajustement vidéo par caméra (`Fill` / `Fit` / `Stretch`)** : icône de basculement sur une seule vignette et action groupée pour les caméras sélectionnées.
   * **Attribuer des caméras (glisser-déposer ou cliquer et attribuer)** : faites glisser n'importe quelle vignette de caméra directement sur une fenêtre, ou sélectionnez une fenêtre et cliquez sur le bouton vert **+**.
   * **Renommer les caméras localement** : cliquez sur l'icône en forme de crayon pour attribuer un alias local sans modifier le NVR lui-même (cliquez sur **Réinitialiser** pour restaurer le nom par défaut).
7. **Point d'état de connexion au SDK** :
   * **Vert (CONNEXION)** : session SDK Hikvision active (nécessaire pour le PTZ, la lecture des archives et les téléchargements).
   * **Rouge (NON CONNECTÉ)** : Aucune session SDK active. Les flux en direct RTSP non chiffrés fonctionnent toujours de manière indépendante (les chaînes `streamKey` chiffrées nécessitent un SDK).
8. **Surveillance de l'état de santé du NVR (`NvrStatusDialog`)** : KVision interroge les enregistreurs en arrière-plan pour détecter les erreurs hors ligne/de connexion, la surcharge du processeur (> 85 %), les défauts matériels, les disques durs/S.M.A.R.T. erreurs, disques non formatés et disques complets sans écrasement de boucle. L'état est accessible depuis la barre supérieure et l'interface Web, avec mise en sourdine des alertes par enregistreur et **Vérifiez maintenant** manuellement.
9. **Suppression d'un enregistreur** : cliquez sur l'icône de la corbeille rouge et complétez la confirmation en deux étapes (*Confirmer la suppression du NVR* -> *Avertissement !*). KVision se déconnecte, supprime l'enregistreur de la configuration et nettoie ses grilles prédéfinies générées automatiquement.

---

## 4. Superpositions d'affichage en direct et de fenêtres

La fenêtre principale restitue les flux vidéo en direct :
* **Grille de caméra** : affiche simultanément les flux RTSP ou les flux directs du SDK Hikvision.
* **Sélection de la qualité du flux** : cliquez avec le bouton droit sur une vignette pour choisir **Flux principal** (qualité la plus élevée) ou **Sous-flux** (bande passante et charge inférieures). Vous pouvez également changer globalement toutes les caméras *Auto* dans *Paramètres → Décodage et qualité*.
* **Ajustement vidéo et format d'image (`Stretch` / `Fit` / `Fill`)** : contrôlez la façon dont les flux de caméra remplissent leurs vignettes à trois niveaux :
  * **Globalement** dans *Paramètres → Interface utilisateur* et *Outils de mise en page et de grille*.
  * **Par caméra** dans *Caméras enregistreurs*.
  * **Par fenêtre** via le sous-menu **Rapport d'aspect**, *Paramètres de la fenêtre* ou *Outils de mise en page et de grille* (avec un bouton **Réinitialiser les fenêtres** pour effacer les remplacements manuels de la fenêtre sans affecter les paramètres de la caméra au niveau de l'enregistreur).
* **Recherche de caméra (`Ctrl+F` / `Ctrl+S`)** : recherchez parmi tous les enregistreurs et mises en page par nom ou IP. En cliquant sur un résultat, vous accédez à sa vue et mettez la vignette en surbrillance ; vous pouvez également faire glisser un résultat directement sur n'importe quelle fenêtre.
* **Basculement rapide en plein écran (double-clic)** : double-cliquez sur n'importe quelle vignette de caméra pour l'agrandir en plein écran ; double-cliquez à nouveau pour restaurer la grille.
* **Masquage automatique de la barre supérieure** : épinglez ou masquez automatiquement la barre supérieure (hauteur de déclenchement configurable en px, délai de masquage en ms et transparence de l'arrière-plan dans *Paramètres → Interface utilisateur*).
* **Fenêtres multi-écrans et auxiliaires** : ouvrez des fenêtres auxiliaires indépendantes via `Ctrl+N` ou **Nouvelle fenêtre** (limite `0–3`). KVision se souvient du moniteur cible de chaque fenêtre (correspondant au numéro de série, au nom de sortie, au modèle ou à l'index - y compris Linux Wayland / KDE KWin / GNOME), aux dimensions normales, à la position, à l'état (`windowed`/`maximized`/`fullscreen`), à la liste des fenêtres auxiliaires ouvertes et à la dernière disposition chargée de chaque fenêtre auxiliaire lors des redémarrages. En cliquant sur **Réinitialiser les positions de la fenêtre par défaut**, la fenêtre principale et toutes les fenêtres auxiliaires ouvertes reviennent simultanément sur le moniteur principal sans interrompre les flux en direct.

### Superpositions de contrôle de fenêtre
Dans le coin inférieur droit de chaque vignette de caméra (toujours visible ou en survol, selon les paramètres de l'interface utilisateur) se trouve une **barre d'action segmentée unifiée** (avec transparence d'arrière-plan réglable) contenant jusqu'à six commandes. Le coin supérieur gauche peut également afficher l'état de la connexion et un **badge de décodage GPU/CPU** (avec pilote en option et détails estimés de la VRAM).

1. **Icône de l'appareil photo (instantané)** : capture une image JPEG en résolution native (qualité 98) directement à partir du décodeur et clignote en orange (`#ff7a00`) pendant 1 seconde.
2. **Icône de lecture (archives)** : ouvre `PlaybackWindow` pour cette caméra en commençant au décalage de rembobinage configuré (*Paramètres → Lecture*).
3. **Icône de flèche incurvée (lecture rapide/mini-lecteur)** : lit les 30 dernières minutes directement à l'intérieur de la vignette de la caméra sans quitter Live View.
   * **Contrôles** : Lecture/Pause, horodatage et décalage relatif (par exemple `-12:34`), curseur de chronologie interactif avec segments d'enregistrement bleu sarcelle, bascule de vitesse (`1x`, `2x`, `4x`) et bouton de fermeture (`✕`).
   * **Zoom et panoramique** : le zoom de sélection interactif complet et le panoramique avec clic central fonctionnent à l'intérieur du mini-lecteur.
4. **Icône 1:1 (échelle native)** : affiche la vidéo pixel par pixel dans sa résolution native sans étirement (surlignée en bleu sarcelle vif lorsqu'elle est active).
5. **Icône de loupe (zoom interactif)** : faites glisser un rectangle pour effectuer un zoom numérique sur une région :
   * **Zoom proportionnel** : maintenez **Maj** tout en faisant glisser pour verrouiller un format d'image 16:9.
   * **Zoom panoramique** : maintenez le **bouton central de la souris** et faites glisser pour effectuer un panoramique autour de l'image zoomée (Live, Archive et Mini-player).
   * **Réinitialiser** : cliquez sur la loupe moins bordée de rouge pour revenir au plein écran.
6. **Icône à quatre flèches (contrôle PTZ)** : affichée uniquement sur les canaux compatibles PTZ (sonde automatique via ISAPI `PTZCtrlProxy` / `PTZCtrl` ; reste visible si les capacités ne peuvent pas être déterminées). Peut être désactivé par enregistreur ou par caméra. Cliquez pour activer/désactiver le pavé PTZ à l'écran :
   * **D-pad à 8 directions** : maintenez enfoncé pour effectuer un panoramique/inclinaison/déplacement en diagonale ; relâchez pour arrêter.
   * **Sélecteur de vitesse (centre)** : `1–7` (par défaut `4`). Cliquez avec le bouton gauche plus rapidement, cliquez avec le bouton droit plus lentement.
   * **+ / −** : Zoom avant/arrière optique lorsque vous maintenez cette touche enfoncée.
   * **Poignée de déplacement et bouton Fermer** : faites glisser la poignée d'angle pour repositionner le pad (double-cliquez pour réinitialiser). Cliquez sur le bouton de fermeture circulaire (`×`) dans le coin supérieur droit pour arrêter le mouvement, masquer le pad et ramener le focus du clavier sur la fenêtre.
   * **Clavier** : les touches fléchées effectuent un panoramique/inclinaison lorsqu'elles sont maintenues enfoncées en plein écran, en disposition 1x1 ou lorsque le pavé PTZ est ouvert (`Esc` ferme le pavé en vue grille). Le mouvement s'arrête automatiquement en cas de perte de mise au point, de changement de source ou de sortie du plein écran.

---

## 5. Dispositions d'écran, préréglages et barre d'outils

Gérez les mises en page enregistrées dans l'onglet **Préréglages** (icône étoile) :
* **Créez de nouveaux préréglages** : ajoutez des mises en page personnalisées avec n'importe quel nombre de colonnes/lignes (par exemple 2x2, 3x3, 4x4).
* **Couleur de badge personnalisée et mode de décodage** : attribuez une couleur de badge personnalisée et remplacez le **Décodage vidéo (`Default` / `GPU` / `CPU`)** par mise en page.
* **Attribuer et échanger des caméras** : faites glisser les caméras de *Caméras d'enregistrement* ou *Recherche de caméra* sur n'importe quelle fenêtre (ou sélectionnez une vignette et cliquez sur **+**). Faites glisser une fenêtre sur une autre pour les échanger, ou cliquez avec le bouton droit sur **Permuter les fenêtres**.

### Contrôles de la barre d'outils supérieure
1. **Fermer la fenêtre (rouge ✕)** : demande une confirmation de sortie.
2. **Pin Bar** : verrouille la barre supérieure visible ou active le masquage automatique.
3. **Plein écran** : bascule en mode plein écran.
4. **Réduire** : Réduit la fenêtre et restaure son état précédent.
5. **OPTIONS** : Ouvre le panneau latéral gauche (enregistreurs, mises en page, groupes, paramètres, import/export, journal des modifications, à propos).
6. **NOUVELLE FENÊTRE** : Ouvre une fenêtre multi-moniteurs auxiliaire.
7. **RECHERCHE** : ouvre la recherche de caméra (`Ctrl+F` / `Ctrl+S`).
8. **ÉTAT NVR** : Ouverture d'un indicateur de santé vert ou rouge clignotant `NvrStatusDialog`.
9. **ARCHIVE** : Ouvre la fenêtre Archive de lecture.
10. **MANUEL** : Ouvre cette fenêtre de documentation.
11. **STATS** : bascule le panneau gauche des statistiques du système.
12. **Verrouiller la grille (cadenas)** : verrouille les dimensions de la grille contre les modifications accidentelles.
13. **Boutons de taille de grille (1x1 à 9x9)** : Bascule entre 1 et 81 tuiles simultanées.
14. **Plus d'options (menu Hamburger)** : ouvre `Layout & Grid Tools`.
15. **Boutons prédéfinis/Affichage et groupe** : boutons de disposition et de groupe rendus dynamiquement.

### Outils de mise en page et de grille (`ToolsWindow`)
Le `ToolsWindow` actualisé affiche l'en-tête de la vue active, prend en charge le plein écran pour les fenêtres auxiliaires et se ferme avec `Esc` :
1. **Déverrouiller le volet Outils** : bascule de sécurité empêchant les modifications accidentelles.
2. **Division de grille personnalisée (`F2` / Maintenir)** : appuyez et maintenez un bouton de taille de grille ou sélectionnez-le et appuyez sur **`F2`** pour le reprogrammer avec une division asymétrique personnalisée (par exemple `2x3`, `1x4`).
3. **Rapport de géométrie** : Forcer la géométrie de la grille **16:9** ou **4:3**.
4. **Fenêtres Video Fit & Reset** : sélecteur intégré `Stretch` / `Fit` / `Fill` et bouton **Réinitialiser les fenêtres**.
5. **Mode de décodage par mise en page** : Basculez la mise en page active entre *Par défaut*, *GPU* et *CPU*.
6. ** Opérations de verrouillage de grille et de cellules ** : bascule de verrouillage de grille synchronisée, ** Fusionner les cellules en surbrillance ** et ** Diviser la cellule sélectionnée **.

### Groupes de disposition, boîtes de quai pliables et commande par glisser-déposer
L'éditeur **Groupes de mise en page** repensé présente une mise en page à deux colonnes avec un **aperçu en direct de la barre supérieure**, un ordre par glisser-déposer, des séparateurs et des bascules claires **Masqué/Groupe uniquement/Sur la barre**.

#### Créer, renommer et supprimer des groupes
1. Ouvrez Options (**{ICON:options}**) et sélectionnez **Groupes de mise en page** (sous **Préréglages**).
2. Tapez un nom dans **Nouveau nom de groupe...** et cliquez sur **Créer un groupe** (ou appuyez sur **Entrée**).
3. Cliquez sur le champ du nom du groupe pour le renommer et confirmez avec **Entrée**.
4. L'icône de la corbeille supprime uniquement le groupe (les mises en page restent intactes). **Dissoudre le groupe** supprime tous les groupes en même temps.

#### Attribution de mises en page et "Afficher également comme non groupé"
* N'importe quelle disposition (**Personnalisée**, **Vue NVR** ou **Grille NVR**) peut appartenir à un ou plusieurs groupes.
* L'activation de **Afficher également comme non groupé** conserve un bouton indépendant pour cette mise en page dans la barre supérieure en plus de son appartenance au groupe.

#### Bouton réduit ou boîte développée
* **Réduit** : correspond à la hauteur d'un bouton de vue standard, affichant le nom du groupe en majuscule (plus le nom de la vue active en dessous lorsqu'une vue membre est active).
* **Développé** : s'anime en douceur dans un conteneur bordé avec une icône d'épingle, une flèche de réduction (`▾`) et des boutons pour toutes les vues attribuées.

#### Épinglage et "Réduit par défaut" ({ICON:pin})
* **Épinglé verticalement (désactivé)** : reste développé jusqu'à ce qu'il soit réduit manuellement.
* **Réduit par défaut (activé)** : se réduit automatiquement lorsque vous cliquez à l'extérieur, que vous quittez la barre supérieure, que vous masquez la barre supérieure ou que vous développez un autre groupe à réduction automatique.

#### Ordre par glisser-déposer et séparateurs de saut de ligne (`↵`)
* Faites glisser les vignettes horizontalement dans **l'ordre de la barre supérieure** pour organiser les vues, groupes et séparateurs non regroupés.
* Cliquez sur **Ajouter un séparateur** pour insérer un marqueur `↵ New line` (divise les lignes lorsque les groupes adjacents sont développés).
* Toutes les modifications sont synchronisées en direct entre les fenêtres principales et auxiliaires sans interrompre les flux vidéo.

---

## 6. Panneau de statistiques du système (Statistiques du système)

S'écarte du bord gauche de Live View pour surveiller l'état de l'ordinateur et la charge des applications :
* **Graphiques à deux lignes (système total par rapport à KVision)** :
  * **CPU** : utilisation globale du processeur du système ainsi que l'utilisation du processeur du processus de KVision.
  * **GPU / VRAM** : charge de base de la carte graphique et utilisation de la VRAM (système total par rapport à KVision), plus emplacements GPU actifs. Prend en charge les GPU dédiés (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) et les **GPU intégrés** (Intel `i915`/`xe`, AMD APU, mémoire GPU partagée Windows).
  * **RAM** : utilisation de la mémoire de `kvision` et des processus enfants.
  * **Réseau** : débit binaire entrant réel sur toutes les sessions actives en direct, d'archivage et de téléchargement.
* **Multithread (`StatsWorker`)** : la collecte de données s'exécute sur un thread dédié pour éviter les pertes d'images vidéo.
* **Pin Toggle** : cliquez sur **Garder ouvert** (icône d'épingle) pour verrouiller le panneau développé.

---

## 7. Lecteur d'archives de lecture

Ouvrez via l'icône de lecture/archive sur n'importe quelle caméra ou enregistreur pour consulter les enregistrements Hikvision synchronisés sur plusieurs canaux.

### Chronologie et contrôles :
* **Décalage de rembobinage configurable** : L'ouverture de la lecture d'archives à partir de Live View revient en arrière du décalage configuré dans *Paramètres → Lecture* (`playbackOffsetSeconds`).
* **Durée de la chronologie par défaut configurable** : définissez la durée de la chronologie visible par défaut (`playbackTimelineHours`) dans *Paramètres → Lecture*.
* **Suspendre les grandes grilles sur les archives** : activez `pauseLargeGridsOnArchive` (avec un seuil de caméra) pour mettre en pause les grilles en direct lourdes lors de la visualisation des images d'archives.
* **Navigation et zoom** : faites glisser la chronologie vers la gauche/droite avec la souris et effectuez un zoom fluide avec la molette de défilement.
* **Raccourcis de zoom rapide** : boutons ronds **1h**, **8h** et **24h** ainsi que l'icône **Centre (réticule)**.
* **Navigation par date** : **<** (previous day), **>** (jour suivant), **Calendrier**, **Actualiser** (efface le cache et réinterroge) et **Aujourd'hui**.
* **Sauts de vitesse et de magnétoscope** : vitesses de lecture **1x**, **2x**, **4x** et boutons de saut **15**, **45**, **60** secondes.
* **Barres de disponibilité et suivi automatique** : les barres colorées affichent les segments enregistrés sur le disque. La tête de lecture rouge est suivie en continu et se centre automatiquement lorsque vous quittez la vue (en pause lors du déplacement manuel).

### Barre latérale de la caméra d'archive
Répertorie tous les canaux actifs (non désactivés) sur les enregistreurs configurés :
* **Ajouter et échanger (glisser-déposer ou clic)** : cliquez sur une chaîne (ou sur son bouton **+**) ou faites-la glisser sur n'importe quel emplacement de joueur sans interrompre les joueurs en cours d'exécution. Faites glisser les joueurs entre les emplacements pour les échanger.
* **Menu contextuel** : cliquez avec le bouton droit sur un emplacement pour basculer entre le flux principal et secondaire ou fermer le lecteur.

---

## 8. Téléchargement d'enregistrements (téléchargeur)

Exportez les plages d'enregistrement sélectionnées directement vers MP4 à partir de la fenêtre Playback Archive :
1. Cliquez sur l'icône de téléchargement (flèche vers le bas) de la caméra.
2. Sélectionnez la plage horaire de début et de fin.
3. Choisissez le chemin de destination.
4. Cliquez sur **Télécharger**.

### Fonctionnalités de téléchargement avancées :
* **Téléchargement séquentiel de segments (parties de 1 Go)** : divise automatiquement les longues plages en segments d'environ 1 Go et les télécharge/remuxe séquentiellement via des fichiers temporaires `.pspart` dans `.mp4`.
* **Déchiffrement à la volée (Stream Encryption BETA)** : les enregistreurs avec un `streamKey` configuré décryptent et produisent automatiquement les fichiers `.mp4` lisibles.
* **Dossier de téléchargement temporaire personnalisé (`Default` / `Custom`)** : choisissez un répertoire dédié pour les fichiers temporaires `.pspart` dans *Paramètres → Sauvegarde* — idéal pour les clés USB, les partages NAS ou les dossiers synchronisés dans le cloud.
* **Visualisation de la progression globale** : affiche à la fois la progression actuelle de la pièce et le pourcentage global sur tous les segments.
* **Filename IP Cleaning** : supprime automatiquement les adresses IP de l'enregistreur des noms de fichiers vidéo et instantanés (par exemple `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Paramètres avancés et personnalisation dans la fenêtre Options

La barre latérale Options est organisée en onglets principaux et sous-onglets clairs (*Détails de la fenêtre* et *Outils de mise en page et de grille* s'ouvrent contextuellement via un clic droit ou le menu hamburger) :

### 1. Enregistreurs (icône du serveur)
Gestionnaire de connexion Hikvision NVR/DVR complet comprenant les ports SDK/HTTP/RTSP, Stream Key, la bascule PTZ, la restauration de la disposition et la gestion des caméras avec basculement de canal inactif (voir section 3).

### 2. Préréglages / Vues (icône étoile)
Créez des mises en page de grille enregistrées, réorganisez-les par **glisser-déposer**, activez la visibilité de la barre supérieure, choisissez une **couleur de badge** et remplacez le **décodage vidéo (`Default` / `GPU` / `CPU`)** par mise en page.

#### 2a. Groupes de mise en page (sous Préréglages)
Éditeur à deux colonnes avec aperçu en direct de la barre supérieure : groupes encadrés pliables, **Réduit par défaut** / valeurs par défaut des broches, **Saut de ligne** (`↵`) séparateurs, *Masqué/Groupe uniquement/Sur la barre* et commande par glisser-déposer (voir Section 5).

### 3. Paramètres (icône d'engrenage)
* **Général** :
  * **Autoriser l'exécution de plusieurs instances d'application** (mode instance unique par défaut).
  * **Limite de fenêtre auxiliaire** (`0–3`).
  * **Mémorisez les positions des fenêtres, les moniteurs et les fenêtres ouvertes après le redémarrage** (`rememberWindowPlacement`).
  * **Mémorisez la vue chargée dans les fenêtres auxiliaires après le redémarrage** (`rememberAuxiliaryLayouts`).
  * **Réinitialiser les positions des fenêtres par défaut** : ramène la fenêtre principale et toutes les fenêtres auxiliaires ouvertes vers le moniteur principal sans interrompre les flux en direct.
  * **Générer des journaux de diagnostic complets** (`kvision_diagnostic.log`) — également basculable en direct sans redémarrage depuis l'interface Web.
  * **Vérifier automatiquement les mises à jour** (toutes les 12 heures), **Muet la lueur de mise à jour pulsée** et **Canal de mise à jour personnalisé** (`updateChannel`).
* **Station caméra** :
  * **Empêcher l'ordinateur de dormir lorsque KVision est ouvert** (activé par défaut).
  * **Empêcher la suppression de l'écran et l'économiseur d'écran lorsque KVision est ouvert** (activé par défaut ; sous Linux, réacquiert automatiquement les inhibiteurs D-Bus si les services de bureau démarrent tardivement ou redémarrent).
  * **Démarrez KVision en plein écran lorsque je me connecte** (démarrage automatique Linux XDG en dehors de Flatpak ; clé de registre Windows `HKCU\...\Run` ; désactivé par défaut).
* **Audio** :
  * **Désactivez complètement l'audio**.
  * **Agrandir la caméra en plein écran ne réactive pas le son**.
* **Surveillance de l'état du NVR (`NvrMonitoring`)** :
  * Bascule individuellement pour les erreurs hors ligne/de connexion, la surcharge du processeur (> 85 %), les défauts matériels de l'enregistreur, les erreurs de disque dur, les disques non formatés et les disques complets sans écrasement de boucle.
* **Lecture** :
  * Décalage de rembobinage par défaut (`playbackOffsetSeconds`), durée de la chronologie par défaut (`playbackTimelineHours`) et **Pause de l'affichage en direct sur les grandes grilles lorsque l'archive est ouverte** (`pauseLargeGridsOnArchive` + seuil).
* **Économie** :
  * Chemin des instantanés par défaut, chemin des enregistrements par défaut et **Dossier de téléchargement temporaire (`Default` / `Custom`)** pour les fichiers `.pspart`.
* **Configuration du support système (FFmpeg)** :
  * Options FFmpeg globales par défaut pour les nouvelles caméras (recommandé : `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) et le bouton **Mettre à jour toutes les caméras**.
  * > [!ASTUCE]
  * > Sur les anciennes configurations, remplacez `-analyzeduration 0` par `-analyzeduration 100000` (0,1 s) afin que les caméras sans pistes audio ne calent pas pendant le délai d'attente de 5 secondes de FFmpeg.
  * `-fflags nobuffer` réduit la latence mais peut bégayer sur des liens instables ; `-flags low_delay` accélère le rendu mais peut salir les flux d'images B en cas de mouvement rapide.
  * Cochez **"Ignorer les paramètres globaux FFmpeg"** dans une boîte de dialogue Paramètres de fenêtre individuelle pour exclure cette vignette des mises à jour groupées.
* **Langue** : système par défaut plus **22 langues supplémentaires** (23 paramètres régionaux au total).

#### 3a. Interface utilisateur (sous Paramètres)
* **Paramètres du menu contextuel (9 bascules)** : Activer le menu contextuel, Autoriser l'échange de fenêtres, Activer *Supprimer la caméra*, Activer *Renommer*, Autoriser la modification des paramètres de la fenêtre, Activer *Sélection de flux*, Autoriser la modification du rapport d'aspect de la fenêtre (*Ajustement vidéo*), Activer la fusion et le fractionnement des fenêtres et Activer *Ajouter une caméra*.
* **Video Fit** : mode global `Stretch` / `Fit` / `Fill` et bouton **Réinitialiser les fenêtres**.
* **Superpositions de fenêtre** : état de la chaîne (en haut à gauche), informations sur la caméra (en bas à gauche), **détails de décodage dans le badge**, icônes de contrôle au survol uniquement, champs d'informations au survol uniquement, **taille de police du badge de la fenêtre (`viewportBadgeFontSize`)** et **transparence de l'arrière-plan de la barre d'action et de volume (`0%–100%`)**.
* **Comportement de la barre supérieure et de la fenêtre** : afficher la barre supérieure par défaut, **hauteur du déclencheur de survol (px)**, **masquer le délai (ms)**, **transparence de l'arrière-plan de la barre supérieure (`0%–100%`)**, masquer le curseur de la souris en plein écran et **désactiver l'animation du zoom dans la fenêtre d'affichage**.

#### 3b. Décodage et qualité (sous Paramètres)
L'accélération matérielle est **strictement facultative** — KVision utilise par défaut le décodage du processeur :
* **Décodage vidéo (GPU / CPU)** :
  * Mode global : `CPU` (par défaut) ou `Auto (GPU)`.
  * Seuil de mise en page automatique de la caméra (`maxGpuStreams`) et **limite d'emplacement GPU simultané partagée (`1–64`, `maxGpuSlots`)** sur toutes les fenêtres (les modifications en direct se rééquilibrent en douceur après 300 ms).
  * **Priorité plein écran** et **garde de sécurité automatique VRAM/RAM** (NVML, Linux DRM sysfs, Windows DXGI) avec un disjoncteur de pilote de 30 secondes et un indicateur d'état `VRAM limit`.
  * **Autoriser le décodage GPU dans les fenêtres auxiliaires** et **Afficher les détails du décodage dans le badge de la fenêtre**.
  * Remplacements par mise en page (*Par défaut/GPU/CPU*).
* **Profil de performances (matériel faible)** (indépendant du décodage CPU/GPU) :
  * **Normal (complet)** : résolution native, mise à l'échelle fluide, FPS non plafonné (par défaut).
  * **Eco (Lisse)** : plafond FPS de grille configurable (`5 / 8 / 10 / 12 / 15`), saut d'image B, réduction intelligente des flux plus larges que `960 px` à `640 px` (en laissant les sous-flux réguliers intacts) et lissage de la grille désactivé.
  * **Ultra-Eco (Images clés)** : Images clés uniquement sur les grilles comportant plus de 4 caméras.
  * Qualité native complète et restauration automatique des FPS en plein écran, en mode 1:1 et en lecture rapide.
* **Suspendre le décodage et le rendu vidéo lorsque la fenêtre est réduite** : pause par fenêtre sous Windows, X11 et Wayland/KWin tout en maintenant les connexions RTSP actives.
* **Flux de caméra global** : basculez globalement toutes les caméras *Auto* entre `Auto`, `Main stream` et `Sub-stream` (les caméras épinglées manuellement conservent leur choix).

#### 3c. Contrôle à distance – LAN WebUI (sous Paramètres)
Panneau de configuration Web de réseau local intégré (**désactivé par défaut**) :
* **Protocole et sécurité** : la valeur par défaut est **HTTPS (TLS 1.2+)** avec un certificat auto-signé généré automatiquement (ou `.crt`/`.key` personnalisé), une authentification HTTP Digest, un nom de poste de travail configurable et un port (par défaut `8787`).
* **Capacités de l'interface Web** :
  * Commandes par fenêtre pour la fenêtre principale et chaque fenêtre auxiliaire (changement de disposition, plein écran, ouverture/fermeture des fenêtres auxiliaires, superposition **Identifier les moniteurs** de 3 secondes, bascules de persistance de placement/affichage, réinitialisation des positions des fenêtres).
  * **Aperçu de la grille en direct** : prend en charge jusqu'à `9×9` (81 caméras), des instantanés à la demande préservant les proportions et `Video fit`, ainsi qu'une bascule **Masquer les badges**.
  * GPU/CPU distants, limites d'emplacements, profil de performances, taille de police du badge, superposition et commandes du menu contextuel.
  * Graphiques statistiques en temps réel sur deux lignes (CPU/GPU/VRAM/RAM/réseau).
  * **Modal d'état du NVR** (détails de l'erreur, sourdine par enregistreur, *Vérifiez maintenant*).
  * **Gestionnaire de sauvegarde (`ConfigBackup`) et exportation/importation** : découvre `backups/` et `KVision.conf.bak`, crée de nouvelles sauvegardes (`0600`), prend en charge la restauration et l'importation locales côté hôte avec une **sauvegarde de sécurité obligatoire** et une **double confirmation**. Les téléchargements nécessitent **HTTPS** et n'offrent **aucun mot de passe** (expurgation des mots de passe/hachages WebUI, mots de passe NVR, `streamKey` et informations d'identification d'URL RTSP) ou **complets** (après un avertissement de sécurité).
  * Live **Bascule de journalisation de diagnostic** et téléchargement de journaux, **Visionneuse de journaux d'audit** en lecture seule, vérification des mises à jour et redémarrage à distance.
* **Contrôle d'accès IP (ordinateur de bureau/CLI uniquement, refus par défaut)** : autorise les réseaux LAN privés (RFC 1918) et localhost par défaut. Prend en charge les adresses IP individuelles, les sous-réseaux CIDR et les plages IPv4 (la liste de blocage remplace toujours la liste autorisée), un testeur IP en direct, les avertissements publics/wildcard et les adresses IP récemment bloquées en un seul clic *+ Autoriser*.
* **Journal d'audit sur 30 jours (`remote_audit.jsonl`)** : journal persistant réservé au propriétaire des connexions, des verrouillages, des adresses IP bloquées, des événements du serveur et des actions WebUI avec filtrage par catégorie (*Tous/Connexions/Actions/Bloqué*) et recherche. La conservation (`30` jours par défaut, plage `1–3650`) est intentionnellement modifiable uniquement via `KVision.conf` ou CLI.

### 4. Importer/Exporter (icône de sauvegarde)
Transférez des configurations complètes (`KVision.conf` / `KVision.ini`) entre Linux et Windows avec nettoyage automatique des chemins, nettoyage des chemins de dossiers/certificats TLS incompatibles, sauvegarde de sécurité avant l'importation et informations sur le chemin du fichier de configuration actif.

### 5. Journal des modifications (icône Document/Horloge)
Historique interactif des versions de KVision, des nouvelles fonctionnalités et des corrections de bugs.

### 6. À propos (icône d'information)
Informations sur la version, crédits de l'auteur, crédit original `cctv-viewer`, liens GitHub/support et liens vers des scripts de référentiel utiles sous `tools/`.

---

## 10. Raccourcis clavier et commandes de la souris

### Raccourcis clavier :
| Clé / Raccourci | Action |
|---|---|
| **F** / **F11** | Basculez en mode plein écran. |
| **M** | Couper/activer le son (caméra active avec audio). |
| **Espace** | Lecture/Pause dans la fenêtre Playback Archive. |
| **Alt + 1** à **Alt + 9** | Basculez vers les index de préréglage/mise en page 1 à 9. |
| **Alt + Flèche gauche** | Passer au préréglage/mise en page précédent. |
| **Alt + Flèche droite** | Passer au préréglage/mise en page suivant. |
| **Touches fléchées (Haut/Bas/Gauche/Droite)** | Parcourez la sélection active entre les fenêtres de caméra. |
| **Maj + Flèches** | Sélectionnez plusieurs fenêtres adjacentes (par exemple pour la fusion de cellules). |
| **Ctrl + F** / **Ctrl + S** | Ouvrez/basculez la recherche de caméra. |
| **Ctrl + N** | Ouvrez une nouvelle fenêtre auxiliaire. |
| **Ctrl + Q** | Quittez KVision (avec une invite de confirmation). |
| **F2** | Modifiez la division de grille personnalisée dans *Outils de mise en page et de grille*. |
| **+** / **-** | Zoom avant/arrière optique (caméras Hikvision compatibles PTZ). |
| **Touches fléchées** (plein écran / 1x1 / pavé PTZ ouvert) | Caméras Hikvision panoramiques/inclinables compatibles PTZ en tenue ; relâchez pour arrêter. |
| **Maj** (faire glisser le rectangle de sélection) | Verrouillez le format d'image 16:9 pendant le zoom interactif. |
| **Échap** | Quittez le plein écran/fermez les boîtes de dialogue actives, fermez le pavé PTZ, *Options/Paramètres*, *Caméras d'enregistrement* ou *Outils de mise en page et de grille*. |

### Interaction avec la souris :
* **Bouton gauche de la souris** :
  * **Double-cliquez** sur une vignette de caméra pour l'agrandir en plein écran ; double-cliquez à nouveau pour restaurer la grille.
  * Faites glisser la chronologie dans Playback Archive pour une navigation fluide.
* **Bouton central de la souris (cliquez et faites glisser la molette)** :
  * Panoramique vidéo avec zoom numérique (Live, Archive et Mini-lecteur).
* **Bouton droit de la souris (Menu contextuel)** :
  * Ouvre des actions rapides pour la vignette cliquée (supprimer, renommer, ajouter une caméra, sélection du flux principal/sous-flux, rapport hauteur/largeur, fusion/diviser, paramètres de la fenêtre d'affichage).
* **Molette de défilement de la souris** :
  * Effectuez un zoom sur la chronologie dans Playback Archive.

---

## 11. Prise d'instantanés et configuration du chemin

Capturez des instantanés de haute qualité depuis n’importe quelle fenêtre dans Live View ou Playback Archive.

### Prendre des instantanés :
1. Cliquez sur l'icône de caméra superposée dans le coin inférieur droit de n'importe quelle fenêtre.
2. Le cadre est enregistré au format JPEG (qualité 98 — pratiquement sans perte).
3. L'icône de la caméra clignote en orange (`#ff7a00`) pendant 1 seconde pour confirmer.
4. **Pleine résolution** : les instantanés d'archives sont capturés à la résolution native complète du décodeur du flux, quelle que soit la taille des vignettes ou la mise à l'échelle de l'affichage.

### Enregistrement des configurations de chemin :
1. Accédez à **Paramètres** (icône d'engrenage).
2. Sous **Sauvegarde**, configurez :
   * **Chemin des instantanés par défaut** : dossier pour les instantanés (par défaut, le dossier Images du système d'exploitation, par exemple `Pictures/CCTV`).
   * **Chemin d'enregistrement par défaut** : Dossier pour les clips MP4 téléchargés (par défaut, le dossier Vidéos du système d'exploitation, par exemple `Videos/CCTV`).
   * **Dossier de téléchargement temporaire (`Default` / `Custom`)** : Dossier pour les fichiers temporaires `.pspart` créés lors des exportations MP4.
3. Cliquer sur `...` ouvre le sélecteur de dossier natif du système d'exploitation.
4. **Comportement du bouton du navigateur** : s'ouvre sur le chemin configuré s'il existe ; sinon, il revient à votre répertoire personnel.

### Paramètres de l'interface utilisateur (UI) :
1. Accédez à **Paramètres → Interface utilisateur**.
2. Personnalisez les superpositions de vignettes et la lisibilité :
   * **Afficher l'état de la chaîne dans le coin supérieur gauche** (activé par défaut).
   * **Afficher les informations sur la caméra dans le coin inférieur gauche** (activé par défaut).
   * **Afficher les détails du décodage dans le badge de la fenêtre** (désactivé par défaut) : affiche le pilote GPU/CPU et la VRAM estimée.
   * **Afficher les icônes de contrôle uniquement en survol** (activé par défaut).
   * **Afficher les champs d'informations uniquement lors du survol** (désactivé par défaut).
   * **Taille de la police du badge de la fenêtre** et **Transparence de l'arrière-plan de la barre d'action et de volume** (`0%–100%`).

---

## 12. Contrôle à distance CLI sans tête et inspection de version (SSH/Console)

KVision inclut un mode console sans tête qui fonctionne **sans serveur d'affichage de bureau (`DISPLAY` / Wayland)**, ce qui le rend idéal pour gérer un poste de travail de caméra via SSH. Il communique avec l'instance de bureau en cours d'exécution via un socket IPC local à l'échelle de l'utilisateur (`kvision-ctl-<hash>`) — sous Linux, `libPlayCtrl.so` est chargé paresseusement, donc la sortie standard et `--json` ne contiennent aucun bruit `XOpenDisplay`.

### Commandes de base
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

### Options communes

* `-c, --config <path>` — cible un fichier `KVision.conf` / `KVision.ini` personnalisé.
* `--demo` — cible une instance isolée du mode `--demo`.
* `--json` — génère un JSON lisible par machine (fonctionne proprement avec `jq`).
* `--require-running` — quittez avec une erreur si aucune instance KVision correspondante n'est en cours d'exécution.
* `-u, --user <name>` — Nom d'utilisateur HTTP Digest.
* `--password-prompt` / `--password-stdin` — saisissez le mot de passe en toute sécurité sans le laisser dans l'historique du shell ou `ps` (min 8 caractères).
* `-p, --port <1024-65535>` — Port d'écoute WebUI (par défaut `8787`).
* `--https` / `--http` — servir via TLS 1.2+ (par défaut) ou HTTP simple.
* `--cert <path>` / `--key <path>` / `--regen-cert` — utilisez des fichiers de certificat/clé PEM personnalisés ou régénérez le certificat auto-signé automatiquement.
* `--station-name <name>` — nom du poste de travail personnalisé affiché dans l'en-tête WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — bascule l'accès au LAN RFC 1918 et à l'hôte local.
* `--allow-ip <rules>` / `--block-ip <rules>` — Liste d'autorisation et liste de blocage IP/CIDR/IPv4 (la liste de blocage remplace toujours la liste d'autorisation).
* `--audit-retention <days>` — période de conservation du journal d'audit (`1–3650` jours).

### Notes de secours et de sécurité hors ligne

* **Lorsque KVision n'est pas en cours d'exécution**, `kvision remote enable|config|disable` valide toutes les entrées et les enregistre hors ligne dans `KVision.conf` (y compris le Digest `passwordHash`) afin qu'elles s'appliquent automatiquement au prochain démarrage. Transmettez `--require-running` dans les scripts d'automatisation pour exiger une instance en direct.
* **Lorsque KVision est en cours d'exécution**, les mises à jour s'appliquent immédiatement et se synchronisent en direct avec *Paramètres → Télécommande* si la fenêtre Paramètres est ouverte.
* **Propriété de l'utilisateur** : Le socket IPC local est limité au même utilisateur du système d'exploitation exécutant KVision sur le bureau. Si vous vous connectez via SSH en tant que `root`, exécutez `sudo -u <desktop-user> kvision remote ...`.
* Fonctionne de la même manière avec les binaires packagés et les fichiers `.AppImage` (utilisez le chemin complet vers le `.AppImage` s'il ne se trouve pas dans `$PATH`).
