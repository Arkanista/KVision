# KVisionin käyttöopas

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Tue KVisionia:** Jos tämä ohjelmisto on mielestäsi hyödyllinen ja nautit sen käytöstä, voit tukea sen kehitystä [ostamalla minulle kahvia](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Tämä käyttöohje on käännetty ja muotoiltu automaattisesti tekoälyn (AI) avulla.

**KVision** on edistynyt VMS (Video Management System) -luokan työpöytäsovellus, joka on suunniteltu live-videostriimien (RTSP/ONVIF) samanaikaiseen katseluun ja integrointiin Hikvision NVR/DVR -tallentimien kanssa (sekä live-tilassa että toisto-arkistotilassa).

Ohjelma on optimoitu vakautta, sujuvaa toimintaa (60 FPS) ja minimaalista järjestelmäresurssien kulutusta varten.

---

## Sisällysluettelo
1. [Painikkeiden toimintojen kuvaus](#1-description-of-button-actions)
2. [Asennus ja julkaisu](#2-installation-and-launching)
3. [NVR/DVR-tallentimien hallinta](#3-managing-nvrdvr-recorders)
4. [Live View ja Viewport Overlays](#4-live-view-and-viewport-overlays)
5. [Näytön asettelut, esiasetukset ja työkalupalkki](#5-screen-layouts-presets-and-toolbar)
6. [Järjestelmätilastot-paneeli (Järjestelmätilastot)](#6-system-statistics-panel-system-stats)
7. [Toisto-arkistosoitin](#7-playback-archive-player)
8. [Ladataan tallenteita (latausohjelma)](#8-downloading-recordings-downloader)
9. [Lisäasetukset ja mukauttaminen asetusikkunassa](#9-advanced-settings-and-customization-in-options-window)
10. [Pikanäppäimet ja hiiren säätimet](#10-keyboard-shortcuts-and-mouse-controls)
11. [Snapshotsin ottaminen ja polun määrittäminen](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI-kaukosäädin ja -version tarkastus (SSH / konsoli)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Painikkeiden toimintojen kuvaus

Tässä osiossa kuvataan kaikkien sovelluksessa käytettyjen kuvakkeiden ja painikkeiden merkitys.

### Ylätyökalupalkki
* {ICON:quit} **Sulje ikkuna**: pyytää vahvistusta ja sulkee sovelluksen selkeästi.
* {ICON:pin} **Pin Bar**: Lukitsee yläpalkin laajennettuna tai sallii sen piilottaa automaattisesti, kun osoitin poistuu.
* {ICON:fullscreen} **Koko näyttö**: Vaihtaa koko näytön tilan aktiiviselle ikkunalle.
* {ICON:minimize} **Minimoi**: Pienennä ikkunan järjestelmän tehtäväpalkkiin.
* {ICON:options} **Asetukset**: Avaa tai sulkee sivupaneelin, jossa on tallentimia, asetteluja, asetuksia ja työkaluja.
* {ICON:new_window} **Uusi ikkuna**: Avaa itsenäisen lisäikkunan usean näytön kameran katseluun.
* {ICON:search} **Kamerahaku (`Ctrl+F` / `Ctrl+S`)**: Avaa nopean kamerahaun nimen tai IP-osoitteen perusteella kaikissa tallentimissa ja asetteluissa.
* {ICON:nvr_status} **NVR Health Status**: Vihreä (OK) tai vilkkuva punainen (virhe) valvontailmaisin – napsauta avataksesi `NvrStatusDialog`.
* {ICON:archive} **Arkisto**: Avaa Toistoarkisto-ikkunan.
* {ICON:instructions} **Manuaalinen**: Avaa tämän käyttöopasikkunan.
* {ICON:stats} **Tilastot**: Vaihtaa järjestelmän vasemmanpuoleista valvontapaneelia (CPU, RAM, GPU, VRAM, verkko).
* {ICON:lock} **Lukitusristikko**: Estää kameraruudukon tahattoman muokkaamisen tai koon muuttamisen.
* {ICON:hamburger} **Lisäasetukset**: Avaa edistyneet asettelu- ja ruudukkotyökalut (kuvasuhde, dekoodaus, epäsymmetrinen solujen yhdistäminen).

### Näkymän peittokuvat (kamerat)
* {ICON:snapshot} **Snapshot**: Kaappaa täyden resoluution JPEG-kehyksen suoraan dekooderista.
* {ICON:play} **Kameran arkisto**: Avaa arkiston toiston kyseiselle kameralle määritetyllä kelaussiirrolla.
* {ICON:quick_play} **Pikatoisto (minisoitin)**: Toistaa viimeiset 30 minuuttia suoraan kameraruudun sisällä poistumatta Live View'sta tai avaamatta koko arkistoikkunaa.
* {ICON:grid_1x1} **1:1-tila**: Näyttää videon alkuperäisellä pikseliresoluutiolla ilman venytystä.
* {ICON:zoom_in} **Zoomaa sisään**: Ottaa käyttöön interaktiivisen valintakehyksen zoomauksen. Pidä `Shift` painettuna samalla kun vedät lukitaksesi 16:9-suhteen. Paina ja vedä hiiren keskipainiketta panoroidaksesi zoomattua näkymää.
* {ICON:zoom_out} **Palauta zoomaus**: Poistuu digitaalisesta zoomista ja palauttaa kameran koko ruudun.
* {ICON:ptz} **PTZ-ohjaus**: Avaa näytöllä 8-suuntaisen D-levyn, nopeudenvalitsimen (`1–7`), optisen zoomin (`+` / `−`), vetokahvan ja sulkemispainikkeen (`×`) PTZ-yhteensopiville Hikvision-kameroille.
* {ICON:speaker_unmute} **Mykistä ääni**: Osoittaa aktiivisen äänen; napsauta mykistääksesi.
* {ICON:speaker_mute} **Poista äänen mykistys**: Ilmaisee mykistettyä ääntä; poista mykistys napsauttamalla.

### Toisto-arkistoikkuna

**Yläpalkki:**
* {ICON:close} **Sulje**: Sulkee Toisto-arkisto-ikkunan.
* {ICON:pin} **Pin Bar**: Lukitsee yläpalkin laajennettuna tai sallii automaattisen piilotuksen.
* {ICON:fullscreen} **Koko näyttö**: Vaihtaa koko näytön tilan.
* {ICON:sidebar} **Näytä/piilota sivupalkki**: Vaihtaa kameran ja tallentimen luettelosivupalkin.
* {ICON:timeline_show} / {ICON:timeline_hide} **Näytä/piilota aikajana**: Vaihtaa alimman aikajanan ja navigointisäätimet.
* {ICON:video_folder} **Videoskansio**: Avaa järjestelmäkansion, joka sisältää ladatut MP4-leikkeet.
* {ICON:photo_folder} **Snapshots-kansio**: Avaa järjestelmäkansion, joka sisältää tallennettuja tilannekuvia.
* Ruudukkopainikkeet `1x1`, `1x2`, `2x1`, `2x2`: Vaihda samanaikaista toistoa 1, 2 (vaaka/pysty) tai 4 kameran välillä.

**Pohjapalkki ja aikajana:**
* {ICON:prev_day} **Edellinen päivä**: Siirtyy edellisen päivän tallenteisiin.
* {ICON:calendar_select} **Päivämäärän valitsin (kalenteri)**: Avaa interaktiivisen kalenterin päivämäärän valitsemista varten.
* {ICON:next_day} **Seuraava päivä**: Siirtyy seuraavan päivän tallenteisiin.
* {ICON:today} **Tänään**: Hyppää suoraan takaisin tämän päivän tallenteisiin.
* {ICON:refresh_recordings} **Päivitä tallenteet**: Tyhjentää välimuistin ja kysyy uudelleen tallentimelta käytettävissä olevia segmenttejä.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Aikajanan zoomaus**: Asettaa näkyvän aikajanan ajanjaksoksi 1 tunti, 8 tuntia tai 24 tuntia.
* {ICON:timeline_center} **Keskiaikajana**: Keskittää aikajananäkymän nykyiseen toistopaikkaan.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Toistonopeus**: Vaihtaa nopeuden 1x, 2x ja 4x välillä.
* {ICON:download} **Lataa**: Avaa tallenteen vientityökalun ja tallentaa leikkeen levylle.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Siirry taaksepäin**: Kelaa taaksepäin 60, 45 tai 15 sekuntia.
* {ICON:play} / {ICON:pause} **Toista / Tauko**: Aloittaa tai keskeyttää arkiston toiston.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Siirry eteenpäin**: Hyppää eteenpäin 15, 45 tai 60 sekuntia.

**Muut diagnostiikka- ja ohjauskuvakkeet:**
* {ICON:calendar} **Kalenteri**: Kalenteriin liittyvät toiminnot.
* {ICON:clock} **Aika**: Aikanavigointi ja alueen valinta.
* {ICON:zoom} **Skaalaus**: Näkymien ja aikajanan zoomaus.
* {ICON:timeline_toggle} **Aikajanan vaihto**: Aikajanan näkyvyys ja päivitys.
* {ICON:trash} **Poista**: Poistaa määritetyt tallentimet tai asettelut turvallisesti.
* {ICON:warning} **Varoitus**: Tärkeät järjestelmäilmoitukset ja vahvistusikkunat.

---

## 2. Asennus ja käynnistys

Valmiiksi rakennetut paketit kaikille tuetuille alustoille on julkaistu [GitHub Releases] -sivustolla (https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Asennusohjelma:** Lataa ja suorita `KVision-windows-x64-setup.exe`.
* **Kannettava:** Pura `KVision-windows-x64.zip` mihin tahansa kansioon ja suorita `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Asenna valmiiksi rakennetusta paketista:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Tämä asentaa sovelluksen, `.desktop`-käynnistimen ja Hikvision SDK -kirjastot hakemistoon `/usr/lib/kvision`.

### Debian / Ubuntu (valmiiksi rakennettu `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Kannettava Linux (AppImage)
Tee suoritettavaksi ja suorita (deltapäivityksiä tuetaan mukana tulevan `.zsync`-tiedoston kautta):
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

### Rakentaminen lähteestä (Linux)
Jos haluat rakentaa mieluummin käsin:

1. Asenna koontiversiot ja ajonaikaiset riippuvuudet. Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Määritä CMakella:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Koota:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Asentaa:
   ```bash
   sudo cmake --install build
   ```

### Ubuntun/Debianin (ja johdannaisten) pohjalta

#### Vaihtoehto A: Pika-asennusohjelma (suositus)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Vaihtoehto B: Manuaalinen rakentaminen vaiheittain
1. Ota käyttöön `universe`-arkisto (vaatii Ubuntu 22.04 / 24.04 Qt5-multimediapaketteja varten) ja asenna riippuvuudet:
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
2. Konfiguroi ja rakenna:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Asentaa:
   ```bash
   sudo cmake --install build
   ```

### Käynnistetään ja hyödyllisiä CLI-lippuja
Käynnistä KVision sovellusvalikosta tai suorittamalla:
```bash
kvision
```

Yleiset käynnistysmerkit:
* `--full-screen` — aloita heti koko näytön tilassa (käytetään myös sisäänkirjautumisen automaattisessa käynnistyksessä).
* `-c, --config <path>` — käytä mukautettua `KVision.conf` / `KVision.ini` asetustiedostoa.
* `--verbose` — tulosta yksityiskohtaiset diagnostiikkalokit konsoliin (`[PTZ]`, GPU, WebUI jne.).
* `--demo` — käynnistä eristetty esittelytila virtuaalikameroilla ja PTZ-simulaatiolla (ei koske todellista kokoonpanoasi).
* `--auxiliary` — sisäinen lippu, jota käytetään luotaessa ylimääräisiä monen näytön ikkunoita.

Päättömät CLI-komennot (`kvision version`, `kvision status`, `kvision remote ...`), jotka suoritetaan ilman näyttöpalvelinta, on dokumentoitu [osiossa 12] (#12-headless-cli-remote-control--version-inspection-ssh--console).

### Vianetsintä: Live View ja videostreamit (Ubuntu / Debian)

#### Kamerat tunnistetaan, mutta ruuduissa näkyy musta näyttö tai huutomerkki
1. **Puuttuvat QtMultimedia-laajennukset Ubuntusta:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Ilman `libqt5multimedia5-plugins` Qt Quick `VideoOutput` ei voi renderöidä dekoodattuja kehyksiä.

2. **RTSP-siirtoprotokolla (UDP estetty):**
   Useimmat reitittimet (etenkin NAT/porttiohjauksella) ja monet Hikvision-tallentimet estävät UDP-paketit. Avaa **Tallentimet**, muokkaa tallenninta ja vaihda **RTSP Transport** arvosta `Auto` tai `UDP` arvoon **`TCP`**.

3. **Täydellinen asennus vaaditaan (`sudo cmake --install build`):**
   Älä suorita KVisionia suoraan `build/`:sta ilman asennusta. `sudo cmake --install build` kopioi Hikvision SDK -kirjastot tiedostoon `/usr/lib/x86_64-linux-gnu/kvision`, jota tarvitaan arkiston toistoon.

4. **Testaa RTSP-virtaa KVisionin ulkopuolella:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Jos `ffplay` toistaa oikein `-rtsp_transport tcp`:n kanssa, kun KVision näyttää mustan näytön, asenna `libqt5multimedia5-plugins`.

5. **Testaa paikallisesti sisäänrakennetulla NVR-simulaattorilla:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Add a recorder in KVision using IP `127.0.0.1`, HTTP port `17080`, RTSP port `17554`, user `admin`, password `12345`, and transport `TCP`, then click **Detect cameras** and save. Jos näyttöön tulee reaaliaikaisia ​​kelloja sisältäviä testikaavioita, KVision toimii oikein ja ongelma on verkon tai fyysisen NVR:n asetuksissa.

### Näytön skaalauksen vianmääritys (KDE Plasma)

Vuodesta 2.4.4 lähtien KVision tunnistaa ja käyttää automaattisesti KDE Plasmassa määritettyä osittaista työpöydän skaalausta (125%, 145%, 150%).

#### Native Wayland -tuki
Optimaalista skaalausta ja suorituskykyä varten Waylandissa asenna `qt5-wayland` (Arch / Manjaro / CachyOS) tai `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuaalinen skaalaus ohitus
Tietyn skaalaustekijän (esim. **150 %**) pakottaminen:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. NVR/DVR-tallentimien hallinta

Hikvision-tallentimen määrittäminen:
1. Avaa sivuasetuspaneeli ja valitse **Tallentimet**-välilehti (palvelinkuvake).
2. Anna laitteen yhteysasetukset:
   * **IP-osoite**: Tallentimen verkko-osoite.
   * **SDK-portti**: Hikvision SDK -portti (oletus `8000`).
   * **HTTP / ISAPI-portti**: HTTP/ISAPI-portti kameran etsintään ja PTZ-ominaisuuksien tarkistuksiin (oletus `80`).
   * **RTSP-portti**: RTSP-videon suoratoistoportti (oletus `554`).
   * **RTSP-siirto**: `TCP`, `UDP` tai `Auto` (`TCP` on suositeltavaa).
   * **Käyttäjänimi**: Tallentimen käyttäjätunnus (esim. `admin`).
   * **Salasana**: Tallentimen salasana.
   * **Stream Key (BETA, valinnainen)**: Tallentimissa, joissa on Hikvisionin *Stream Encryption* käytössä, syötä kirjainkoolla erottuva vahvistuskoodi (sisältää näytä/piilota-kytkimen). Mahdollistaa AES-128-salauksen purkamisen live-näkymässä (SDK:n kautta), arkistointitoistossa, pikkukuvien ja lennossa purettujen MP4-latausten yhteydessä. Koska salattu video dekoodataan CPU:ssa GPU:n sijaan, jätä tämä kenttä tyhjäksi salaamattomille tallentimille.
   * **Poista PTZ-vaihto käytöstä**: Piilottaa PTZ-säätimet tämän tallentimen kaikkien kanavien osalta (hyödyllinen analogisille DVR-laitteille, joissa on kiinteä kamera).
3. Napsauta **Yhdistä** (tai **Tallenna**).
4. KVision tunnistaa automaattisesti aktiiviset kamerat (kanavat) ja lisää ne tallentimen luetteloon.
5. **Värikoodatut toiminnot ja Palauta NVR-asettelu**: Tallenninkortin toimintopainikkeet on värikoodattu nopeaa skannausta varten. Jos tallentimen esiasetettu ruudukkoasettelu poistettiin, luo se uudelleen napsauttamalla **Palauta NVR-asettelu** (poistetaan automaattisesti, kun asettelu on jo olemassa, myös piilotetut).
6. **Kameraluetteloikkuna (`NvrCamerasWindow`)**: Napsauta tallenninkortilla olevaa näyttökuvaketta avataksesi ositetun kameraluettelon. Täältä voit:
   * **Luo pikkukuvia**: Hakee taustakuvia alivirroista, jotta voit tunnistaa kamerat nopeasti.
   * **Poista ei-aktiiviset NVR/DVR-kanavat**: Käytä kanavakohtaisia tai joukkovalintoja (*Valitse / poista kaikki valinnat*, *Näytä käytöstä poistetut kanavat*). Pois käytöstä poistetut kanavat jätetään pois arkiston sivupalkista (tarpeettomat säilytys- ja liikekyselyt ohittaen), kamerahaku, sarjapikkukuvan luominen, *Lisää kaikki kanavat* ja NVR-esiasetettu ruudukon koko, mutta samalla säilytetään mukautetut nimet uudelleen löydettäessä.
   * **Poista PTZ käytöstä kameraa kohden**: Pikakytkin piilottaa yksittäisen kanavan PTZ-ohjaimet.
   * **Kamerakohtainen videon sovitus (`Fill` / `Fit` / `Stretch`)**: Yhden ruudun vaihtokuvake ja joukkotoiminto valituille kameroille.
   * **Kameroiden määrittäminen (vedä ja pudota tai napsauta ja määritä)**: Vedä mikä tahansa kameraruutu suoraan katseluporttiin tai valitse näkymä ja napsauta vihreää **+**-painiketta.
   * **Nimeä kamerat uudelleen paikallisesti**: Napsauta kynäkuvaketta määrittääksesi paikallisen aliaksen muuttamatta itse NVR:ää (palauta oletusnimi napsauttamalla **Palauta**).
7. **SDK-kirjautumistilan piste**:
   * **Vihreä (KIRJUNUT SISÄÄN)**: Aktiivinen Hikvision SDK -istunto (tarvitaan PTZ:lle, arkiston toistolle ja latauksille).
   * **Punainen (EI KIRJUNUT SISÄÄN)**: Ei aktiivista SDK-istuntoa. Salaamattomat RTSP-suoratoistot toimivat edelleen itsenäisesti (salatut `streamKey`-kanavat vaativat SDK:n).
8. **NVR Health Status Monitoring (`NvrStatusDialog`)**: KVision kysyy tallentimista taustalla offline-/kirjautumisvirheiden, suorittimen ylikuormituksen (>85 %), laitteistovikojen, HDD/S.M.A.R.T. virheet, alustamattomat asemat ja täydet asemat ilman silmukan päällekirjoitusta. Tila on käytettävissä yläpalkista ja WebUI:sta, tallentimen hälytysten mykistyksen ja manuaalisen **Tarkista nyt** avulla.
9. **Tallentimen poistaminen**: Napsauta punaista roskakorikuvaketta ja suorita kaksivaiheinen vahvistus (*Vahvista NVR-poisto* -> *Varoitus!*). KVision kirjautuu ulos, poistaa tallentimen kokoonpanosta ja puhdistaa sen automaattisesti luodut esiasetetut ruudukot.

---

## 4. Live View ja Viewport Overlays

Pääikkuna näyttää suorat videostreamit:
* **Kameran ruudukko**: Näyttää RTSP-suorat tai suorat Hikvision SDK -streamit samanaikaisesti.
* **Stream Quality Selection**: Napsauta hiiren kakkospainikkeella ruutua valitaksesi **Päävirta** (korkein laatu) tai **Alivirta** (pienempi kaistanleveys ja kuormitus). Voit myös vaihtaa kaikkia *Automaattisia* kameroita maailmanlaajuisesti kohdassa *Asetukset → Dekoodaus ja laatu*.
* **Videon sovitus ja kuvasuhde (`Stretch` / `Fit` / `Fill`)**: Hallitse, kuinka kameran syötteet täyttävät ruudut kolmella tasolla:
  * **Maailmanlaajuisesti** kohdassa *Asetukset → Käyttöliittymä* ja *Layout & Grid Tools*.
  * **Kameroita kohden** *Tallennuskameroissa*.
  * **Katseluporttia kohden** napsauttamalla hiiren kakkospainikkeella **Kuvasuhde**-alivalikkoa, *Näkymän asetukset* tai *Asettelu- ja ruudukkotyökalut* (**Nollaa näyttöportit** -painike poistaaksesi manuaaliset näkymän ohitukset vaikuttamatta tallennintason kameran asetuksiin).
* **Kamerahaku (`Ctrl+F` / `Ctrl+S`)**: Hae kaikista tallentimista ja asetteluista nimen tai IP-osoitteen perusteella. Tuloksen napsauttaminen hyppää sen näkymään ja korostaa ruudun; Voit myös vetää tuloksen suoraan mihin tahansa näyttöporttiin.
* **Nopea koko näytön vaihto (kaksoisnapsautus)**: Kaksoisnapsauta mitä tahansa kameraruutua suurentaaksesi sen koko näytön kokoiseksi; kaksoisnapsauta uudelleen palauttaaksesi ruudukon.
* **Yläpalkin automaattinen piilotus**: Kiinnitä tai piilota yläpalkki automaattisesti (määritettävä liipaisukorkeus pikselinä, piiloviive ms ja taustan läpinäkyvyys kohdassa *Asetukset → Käyttöliittymä*).
* **Monimonitori ja apuikkunat**: Avaa itsenäiset lisäikkunat `Ctrl+N`- tai **Uusi ikkuna** -toiminnolla (rajoitus `0–3`). KVision muistaa jokaisen ikkunan kohdemonitorin (sovitettu sarjanumeron, tulosteen nimen, mallin tai indeksin mukaan – mukaan lukien Linux Wayland / KDE KWin / GNOME), normaalit mitat, sijainnin, tilan (`windowed`/`maximized`/`fullscreen`), luettelon avoimista apuikkunoista ja jokaisen apuikkunan asettelun viimeksi ladatun uudelleenkäynnistyksen aikana. Napsauttaminen **Palauta ikkunoiden sijainnit oletusarvoihin** siirtää pääikkunan ja kaikki avoimet lisäikkunat takaisin ensisijaiseen näyttöön samanaikaisesti keskeyttämättä suoratoistoa.

### Näkymän ohjauspeittokuvat
Jokaisen kameraruudun oikeassa alakulmassa (aina näkyvissä tai päällä, käyttöliittymän asetuksista riippuen) on **yhtenäinen segmentoitu toimintopalkki** (säädettävällä taustan läpinäkyvyydellä), joka sisältää enintään kuusi säädintä. Vasemmassa yläkulmassa voi myös näyttää yhteyden tilan ja **GPU/CPU-dekoodausmerkin** (valinnainen ohjain ja arvioidut VRAM-tiedot).

1. **Kamerakuvake (Snapshot)**: Tallentaa alkuperäisen resoluution JPEG-kehyksen (laatu 98) suoraan dekooderista ja vilkkuu oranssina (`#ff7a00`) 1 sekunnin ajan.
2. **Toistokuvake (Arkisto)**: Avaa `PlaybackWindow` kyseiselle kameralle alkaen määritetystä kelaussiirrosta (*Asetukset → Toisto*).
3. **Kaareva nuolikuvake (pikatoisto / minisoitin)**: Toistaa viimeiset 30 minuuttia suoraan kameraruudun sisällä poistumatta Live View -näkymästä.
   * **Säätimet**: Toisto/Tauko, aikaleima ja suhteellinen siirtymä (esim. `-12:34`), interaktiivinen aikajanan liukusäädin sinivihreillä tallennussegmenteillä, nopeuden vaihto (`1x`, `2x`, `4x`) ja sulkemispainike (`✕`).
   * **Zoom & Pan**: Täysi interaktiivinen telttazoom ja keskinapsautus panorointi toimivat minisoittimen sisällä.
4. **1:1-kuvake (alkuperäinen mittakaava)**: Näyttää videon pikselikohtaisesti alkuperäisellä resoluutiollaan ilman venytystä (korostettu kirkkaan sinivihreällä, kun se on aktiivinen).
5. **Suurennuskuvake (interaktiivinen zoomaus)**: Vedä suorakulmio zoomataksesi alueelle digitaalisesti:
   * **Suhteellinen zoom**: Pidä **Shift**-painiketta painettuna samalla kun vedät lukitaksesi 16:9-kuvasuhteen.
   * **Panoi zoomausta**: Pidä **hiiren keskipainiketta** painettuna ja vedä panoroidaksesi zoomattua kuvaa (Live, Arkisto ja Mini-soitin).
   * **Nollaa**: Napsauta punareunaista miinussuurennusta palataksesi koko ruutuun.
6. **Neljän nuolen kuvake (PTZ-ohjaus)**: Näytetään vain PTZ-yhteensopivilla kanavilla (automaattinen ISAPI `PTZCtrlProxy` / `PTZCtrl`:n kautta; pysyy näkyvissä, jos ominaisuuksia ei voida määrittää). Voidaan poistaa käytöstä tallenninta tai kameraa kohti. Napsauta vaihtaaksesi näytön PTZ-levyä:
   * **8-suuntainen D-pad**: Paina ja pidä painettuna panoroidaksesi/kallistaaksesi/siirtääksesi vinosti; vapauta pysähtyäksesi.
   * **Nopeuden valitsin (keskellä)**: `1–7` (oletus `4`). Napsauta vasenta painiketta nopeammin, napsauta hiiren kakkospainiketta hitaammin.
   * **+ / −**: Optinen zoomaus pidennettynä.
   * **Vedä kahva ja Sulje-painike**: Vedä kulmakahvan kahvaa asettaaksesi tyynyn uudelleen (nollaa kaksoisnapsauttamalla). Napsauta pyöreää sulkemispainiketta (`×`) oikeassa yläkulmassa pysäyttääksesi liikkeen, piilottaaksesi tyynyn ja palauttaaksesi näppäimistön tarkennuksen kuvaporttiin.
   * **Näppäimistö**: Nuolinäppäimet panoroivat/kallistavat, kun niitä pidetään koko näytön tilassa, 1x1-asettelussa tai kun PTZ-levy on auki (`Esc` sulkee näppäimistön ruudukkonäkymässä). Liike pysähtyy automaattisesti tarkennuksen häviämisen, lähteen vaihtamisen tai koko näytön tilasta poistumisen yhteydessä.

---

## 5. Näytön asettelut, esiasetukset ja työkalupalkki

Hallinnoi tallennettuja asetteluja **Esiasetukset**-välilehdellä (tähtikuvake):
* **Luo uusia esiasetuksia**: Lisää mukautettuja asetteluja millä tahansa sarakkeiden/rivien määrällä (esim. 2x2, 3x3, 4x4).
* **Muokattu tunnuksen väri ja dekoodaustila**: Määritä mukautettu tunnuksen väri ja ohita **Videon dekoodaus (`Default` / `GPU` / `CPU`)** asettelua kohti.
* **Kameroiden määrittäminen ja vaihtaminen**: Vedä kameroita *Tallennuskameroista* tai *Kamerahausta* mihin tahansa kuvaporttiin (tai valitse ruutu ja napsauta **+**). Vedä yksi kuvaportti toiseen vaihtaaksesi niitä tai napsauta hiiren kakkospainikkeella **Vaihda näkymäportteja**.

### Ylin työkalupalkin säätimet
1. **Sulje ikkuna (punainen ✕)**: Kehottaa poistumisen vahvistusta.
2. **Pin Bar**: Lukitsee yläpalkin näkyviin tai ottaa käyttöön automaattisen piilotuksen.
3. **Koko näyttö**: Vaihtaa koko näytön tilan.
4. **Minimoi**: Pienentää ikkunan ja palauttaa sen edellisen tilan.
5. **OPTIONS**: Avaa vasemman sivupaneelin (tallentimet, asettelut, ryhmät, asetukset, tuonti/vienti, muutosloki, tietoja).
6. **UUSI IKKUNA**: Avaa ylimääräisen usean näytön ikkunan.
7. **SEARCH**: Avaa kamerahaun (`Ctrl+F` / `Ctrl+S`).
8. **NVR-TILA**: Vihreä tai vilkkuva punainen terveysilmaisin avautuu `NvrStatusDialog`.
9. **ARKISTO**: Avaa Toistoarkisto-ikkunan.
10. **MANUAL**: Avaa tämän dokumentaatioikkunan.
11. **STATS**: Vaihtaa vasempaan Järjestelmätilastot-paneeliin.
12. **Lukitusristikko (riippulukko)**: Lukitsee ristikon mitat vahingossa tapahtuvia muutoksia vastaan.
13. **Ruudukon kokopainikkeet (1x1 - 9x9)**: Vaihtaa 1 - 81 samanaikaisen ruudun välillä.
14. **Lisävaihtoehtoja (Hampurilaisvalikko)**: Avaa `Layout & Grid Tools`.
15. **Esiasetukset / Näytä & Ryhmäpainikkeet**: Dynaamisesti renderöidyt asettelu- ja ryhmäpainikkeet.

### Asettelu- ja ruudukkotyökalut (`ToolsWindow`)
Päivitetty `ToolsWindow` näyttää aktiivisen näkymän otsikon, tukee koko näytön lisäikkunoita ja sulkeutuu `Esc`:lla:
1. **Avaa työkalupaneeli**: Turvakytkin estää tahattomat muokkaukset.
2. **Muokattu ruudukon jako (`F2` / Hold)**: Pidä ruudukon kokopainiketta painettuna tai valitse se ja paina **`F2`** ohjelmoidaksesi sen uudelleen mukautetulla epäsymmetrisellä jaolla (esim. `2x3`, `1x4`).
3. **Geometriasuhde**: voima **16:9** tai **4:3** ruudukkogeometria.
4. **Videon sovitus ja nollausnäkymät**: Integroitu `Stretch` / `Fit` / `Fill` -valitsin ja **Nollaa näyttöportit** -painike.
5. **Asettelukohtainen dekoodaustila**: Vaihda aktiivisen asettelun välillä *Oletus*, *GPU* ja *CPU*.
6. **Grid Lock & Cell Operations**: Synkronoitu ruudukon lukitus, **Yhdistä korostetut solut** ja **Jaa valittu solu**.

### Asetteluryhmät, kokoontaitettavat telakointilaatikot ja vedä ja pudota -tilaus
Uudelleensuunnitellussa **Layout Groups** -editorissa on kaksisarakkeinen asettelu, jossa on **live yläpalkin esikatselu**, vedä ja pudota -järjestys, erottimet ja selkeät **Piilotettu / Vain ryhmä / Palkin päällä** -kytkimet.

#### Ryhmien luominen, uudelleennimeäminen ja poistaminen
1. Avaa Options (**{ICON:options}**) ja valitse **Layout Groups** (**Esiasetukset** alla).
2. Kirjoita nimi kohtaan **Uusi ryhmän nimi...** ja napsauta **Luo ryhmä** (tai paina **Enter**).
3. Napsauta ryhmän nimikenttää nimetäksesi sen uudelleen ja vahvista painamalla **Enter**.
4. Roskakorikuvake poistaa vain ryhmän (asettelut säilyvät ennallaan). **Poista ryhmä** poistaa kaikki ryhmät kerralla.

#### Asettelujen ja "Näytä myös ryhmittämättömänä" määrittäminen
* Mikä tahansa asettelu (**Muokattu**, **NVR-näkymä** tai **NVR-ruudukko**) voi kuulua yhteen tai useampaan ryhmään.
* Jos otat käyttöön **Näytä myös ryhmittämättömänä**, yläpalkissa säilyy riippumaton painike kyseiselle asetteelle sen ryhmän jäsenyyden lisäksi.

#### Tiivistetty painike vs. laajennettu laatikko
* **Tiivistetty**: Vastaa vakionäkymäpainikkeen korkeutta ja näyttää ryhmän nimen isoilla kirjaimilla (sekä aktiivisen näkymän nimen alla, kun jäsennäkymä on aktiivinen).
* **Laajennettu**: Animoi sujuvasti reunustettuun säilöön, jossa on nastakuvake, tiivistysnuoli (`▾`) ja painikkeita kaikille määritetyille näkymille.

#### Kiinnitys ja "tiivistetty oletuksena" ({ICON:pin})
* **Kiinnitetty pystysuunnassa (pois päältä)**: pysyy laajennettuna, kunnes se tiivistetään manuaalisesti.
* **Tiivistetty oletuksena (päällä)**: Tiivistyy automaattisesti, kun klikataan ulkopuolelle, siirrytään pois yläpalkista, piilotetaan yläpalkki tai laajennetaan toista automaattisesti kutistuvaa ryhmää.

#### Vedä ja pudota järjestys- ja rivinvaihtoerottimet (`↵`)
* Järjestä ryhmittelemättömiä näkymiä, ryhmiä ja erottimia vetämällä laattoja vaakasuunnassa **Yläpalkin järjestyksessä**.
* Napsauta **Lisää erotin** lisätäksesi `↵ New line`-merkin (jakaa rivit, kun viereisiä ryhmiä laajennetaan).
* Kaikki muutokset synkronoidaan reaaliajassa pää- ja lisäikkunoiden välillä keskeyttämättä videovirtaa.

---

## 6. Järjestelmätilastot-paneeli (Järjestelmätilastot)

Liukuu ulos Live View'n vasemmasta reunasta tietokoneen kunnon ja sovellusten kuormituksen seuraamiseksi:
* **Kaksiviivaiset kaaviot (koko järjestelmä vs. KVision)**:
  * **CPU**: Koko järjestelmän suorittimen käyttö KVisionin oman prosessiprosessorin käytön ohella.
  * **GPU / VRAM**: Grafiikkakortin ytimen kuormitus ja VRAM-käyttö (koko järjestelmä vs. KVision) sekä aktiiviset GPU-paikat. Tukee omistettuja GPU:ita (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) ja **integroituja GPU:ita** (Intel `i915`/`xe`, AMD APU, Windowsin jaettu GPU-muisti).
  * **RAM**: `kvision`:n ja lapsiprosessien muistin käyttö.
  * **Verkko**: Todellinen saapuva bittinopeus kaikissa aktiivisissa live-, arkistointi- ja latausistunnoissa.
* **Monisäikeinen (`StatsWorker`)**: Tiedonkeruu suoritetaan erillisessä säikeessä, jotta vältetään videokuvan putoaminen.
* **Kiinnityksen vaihto**: Napsauta **Pidä auki** (nastakuvake) lukitaksesi paneelin laajennettuna.

---

## 7. Toisto-arkistosoitin

Avaa minkä tahansa kameran tai tallentimen toisto-/arkistointikuvakkeen kautta, jotta voit tarkastella synkronoituja Hikvision-tallenteita useilta kanavilta.

### Aikajana ja säätimet:
* **Määritettävä taaksepäinkelaussiirto**: Arkiston toiston avaaminen Live View -näkymästä hyppää taaksepäin siirtymällä, joka on määritetty kohdassa *Asetukset → Toisto* (`playbackOffsetSeconds`).
* **Määritettävä oletusaikajanan kesto**: Aseta näkyvän aikajanan oletuskesto (`playbackTimelineHours`) kohdassa *Asetukset → Toisto*.
* **Keskeytä suuret ruudukot arkistossa**: Ota `pauseLargeGridsOnArchive` käyttöön (kameran kynnyksellä) keskeyttääksesi raskaat live-ruudukot tarkastellessasi arkistomateriaalia.
* **Navigointi ja zoomaus**: Vedä aikajanaa vasemmalle/oikealle hiirellä ja zoomaa sujuvasti vierityspyörällä.
* **Pikazoomauksen pikanäppäimet**: Pyöreät **1h**-, **8h**- ja **24h**-painikkeet sekä **Keski (ristikko)** -kuvake.
* **Päivämäärän navigointi**: **<** (previous day), **>** (seuraava päivä), **Kalenteri**, **Päivitä** (tyhjentää välimuistin ja kyselyt uudelleen) ja **Tänään**.
* **Nopeus- ja videonauhurihypyt**: **1x**, **2x**, **4x** toistonopeudet ja **15**, **45**, **60** sekunnin hyppypainikkeet.
* **Saatavuuspalkit ja automaattinen seuranta**: Värilliset palkit näyttävät levylle tallennetut segmentit. Punaista toistopaikkaa seurataan jatkuvasti ja se keskittää automaattisesti, kun poistutaan näkymästä (pysäytetään vedettäessä manuaalisesti).

### Arkistoi kameran sivupalkki
Luetteloi kaikki aktiiviset (ei-käytöstä poistetut) kanavat määritettyjen tallentimien välillä:
* **Lisää ja vaihda (vedä ja pudota tai napsauta)**: Napsauta kanavaa (tai sen **+**-painiketta) tai vedä se mihin tahansa pelaajapaikkaan keskeyttämättä käynnissä olevia pelaajia. Vedä pelaajia kolikkopelien välillä vaihtaaksesi niitä.
* **Kontekstivalikko**: Napsauta paikkaa hiiren kakkospainikkeella vaihtaaksesi pää-/alistreamia tai sulkeaksesi soittimen.

---

## 8. Tallenteiden lataaminen (latausohjelma)

Vie valitut tallennusalueet suoraan MP4:ään Toistoarkisto-ikkunasta:
1. Napsauta kameran latauskuvaketta (alasnuoli).
2. Valitse alkamis- ja lopetusaikaväli.
3. Valitse määränpään polku.
4. Napsauta **Lataa**.

### Latauksen lisäominaisuudet:
* **Sekventiaalinen osien lataus (1 Gt:n osat)**: Jakaa pitkät alueet automaattisesti ~1 Gt:n segmentteihin ja lataa/muksaa ne peräkkäin väliaikaisten `.pspart`-tiedostojen kautta `.mp4`:ksi.
* **On-the-fly-salauksenpurku (Stream Encryption BETA)**: Tallentimet, joissa on määritetty `streamKey`, purkaa salauksen automaattisesti ja lähettää toistettavia `.mp4`-tiedostoja.
* **Muokattu väliaikainen latauskansio (`Default` / `Custom`)**: Valitse oma hakemisto väliaikaisille `.pspart`-tiedostoille kohdassa *Asetukset → Tallennus* – ihanteellinen USB-asemille, NAS-osuuksille tai pilvisynkronoiduille kansioille.
* **Yleisen edistymisen visualisointi**: Näyttää sekä nykyisen osan edistymisen että kokonaisprosentin kaikissa segmenteissä.
* **Filename IP Cleaning**: Poistaa automaattisesti tallentimen IP-osoitteet video- ja tilannekuvatiedostojen nimistä (esim. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Lisäasetukset ja mukauttaminen Asetukset-ikkunassa

Asetukset-sivupalkki on järjestetty selkeisiin pää- ja alivälilehtiin (*Viewport Details* ja *Layout & Grid Tools* avautuvat kontekstin mukaan hiiren kakkospainikkeella tai hampurilaisvalikon kautta):

### 1. Tallentimet (palvelinkuvake)
Täysi Hikvision NVR/DVR-yhteydenhallinta, mukaan lukien SDK/HTTP/RTSP-portit, Stream Key, PTZ-vaihto, asettelun palautus ja kameran hallinta passiivisten kanavien vaihtamisella (katso osa 3).

### 2. Esiasetukset/näkymät (tähtikuvake)
Luo tallennettuja ruudukkoasetteluja, järjestä uudelleen **vetämällä ja pudottamalla**, vaihda yläpalkin näkyvyyttä, valitse **tunnuksen väri** ja ohita **Videon dekoodaus (`Default` / `GPU` / `CPU`)** asettelua kohti.

#### 2a. Asetteluryhmät (esiasetusten alla)
Kaksisarakkeinen editori live-yläpalkin esikatselulla: kokoontaitettavat kehystetyt ryhmät, **Oletusarvoisesti kutistettu** / nasta-oletusarvot, **Rivinvaihdon** (`↵`) erottimet, *Piilotettu / Vain ryhmä / Palkin päällä* -vaihtimet ja vedä ja pudota -järjestys (katso osio 5).

### 3. Asetukset (rataskuvake)
* **Yleinen**:
  * **Salli useiden sovellusesiintymien suorittaminen** (oletuksena yhden ilmentymän tila).
  * **Apuikkunan raja** (`0–3`).
  * **Muista ikkunoiden sijainnit, näytöt ja avoimet ikkunat uudelleenkäynnistyksen jälkeen** (`rememberWindowPlacement`).
  * **Muista ladattu näkymä lisäikkunoissa uudelleenkäynnistyksen jälkeen** (`rememberAuxiliaryLayouts`).
  * **Palauta ikkunoiden sijainnit oletusasetuksiin** — siirtää pääikkunan ja kaikki avoimet lisäikkunat takaisin ensisijaiseen näyttöön keskeyttämättä suoratoistoa.
  * **Luo täydelliset diagnostiikkalokit** (`kvision_diagnostic.log`) – myös vaihdettavissa livenä ilman uudelleenkäynnistystä WebUI:sta.
  * **Tarkista päivitykset automaattisesti** (12 tunnin välein), **Mykistä sykkivä päivityksen hehku** ja **Muokattu päivityskanava** (`updateChannel`).
* **Kamera-asema**:
  * **Estä tietokoneen lepotila, kun KVision on auki** (oletusarvoisesti käytössä).
  * **Estä näytön sammuminen ja näytönsäästäjä KVisionin ollessa auki** (oletusarvoisesti käytössä; Linuxissa hankkii automaattisesti uudelleen D-Bus-estäjät, jos työpöytäpalvelut alkavat myöhässä tai käynnistyvät uudelleen).
  * **Käynnistä KVision koko näytöllä, kun kirjaudun sisään** (Linux XDG:n automaattinen käynnistys Flatpakin ulkopuolella; Windowsin `HKCU\...\Run`-rekisteriavain; oletusarvoisesti poissa käytöstä).
* **Ääni**:
  * **Poista ääni kokonaan käytöstä**.
  * **Kameran maksimoiminen koko näytön tilaan ei poista mykistystä**.
* **NVR-tilan valvonta (`NvrMonitoring`)**:
  * Yksittäiset vaihdot offline-/kirjautumisvirheille, suorittimen ylikuormitukselle (> 85 %), tallentimen laitteistovirheille, HDD-virheille, alustamattomille asemille ja täydelle asemalle ilman silmukan päällekirjoitusta.
* **Toisto**:
  * Oletuskelauksen siirtymä (`playbackOffsetSeconds`), oletusaikajanan pituus (`playbackTimelineHours`) ja **keskeytä reaaliaikainen näkymä suurilla ruudukoilla, kun arkisto on auki** (`pauseLargeGridsOnArchive` + kynnys).
* **Säästetään**:
  * Tilannekuvien oletuspolku, oletustallennusten polku ja **väliaikainen latauskansio (`Default` / `Custom`)** `.pspart`-tiedostoille.
* **Järjestelmämedian määritys (FFmpeg)**:
  * Yleiset FFmpeg-oletusasetukset uusille kameroille (suositus: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) ja **Päivitä kaikki kamerat** -painike.
  * > [!VINKKI]
  * > Vaihda vanhemmissa kokoonpanoissa `-analyzeduration 0` arvoon `-analyzeduration 100000` (0,1 s), jotta kamerat, joissa ei ole ääniraitaa, eivät jumiudu FFmpegin 5 sekunnin aikakatkaisuun.
  * `-fflags nobuffer` alentaa latenssia, mutta voi pätkiä epävakaissa linkeissä; `-flags low_delay` nopeuttaa renderöintiä, mutta saattaa tahriintua B-frame-virrat nopean liikkeen aikana.
  * Valitse **"Ohita yleiset FFmpeg-asetukset"** yksittäisessä Viewport Settings -valintaikkunassa, jos haluat sulkea kyseisen ruudun pois joukkopäivityksistä.
* **Kieli**: Järjestelmän oletusasetus plus **22 muuta kieltä** (yhteensä 23 aluetta).

#### 3a. Käyttöliittymä (Asetukset-kohdassa)
* **Kontekstivalikon asetukset (9 vaihtoa)**: Ota käyttöön hiiren kakkospainikkeen valikko, Salli kuvaporttien vaihtaminen, Ota käyttöön *Poista kamera*, Ota käyttöön *Nimeä uudelleen*, Salli näkymän asetusten muuttaminen, Ota *Stream-valinta* käyttöön, Salli kuvaportin kuvasuhteen muuttaminen (*Videon sovitus*), Ota käyttöön näkymäporttien yhdistäminen ja jakaminen* ja *Lisää käyttöön.
* **Video Fit**: Yleinen `Stretch` / `Fit` / `Fill` -tila ja **Nollaa näyttöportit** -painike.
* **Näkymän peittokuvat**: kanavan tila (ylävasemmalla), kameran tiedot (alhaalla vasemmalla), **dekoodaustiedot merkissä**, ohjauskuvakkeet vain osoitin, tietokentät vain osoitin, **näkymän merkin fonttikoko (`viewportBadgeFontSize`)** ja **toiminto- ja äänenvoimakkuuspalkin taustan läpinäkyvyys (`0%–100%`)**
* **Yläpalkin ja ikkunoiden toiminta**: Näytä yläpalkki oletuksena, **osoittimen liipaisimen korkeus (px)**, **piilotusviive (ms)**, **yläpalkin taustan läpinäkyvyys (`0%–100%`)**, piilota hiiren osoitin koko näytössä ja **poista näkymän zoomausanimaatio käytöstä**.

#### 3b. Dekoodaus ja laatu (asetuksissa)
Laitteistokiihdytys on **tarkan valinnanvarainen** — KVision käyttää oletuksena CPU-dekoodausta:
* **Videon dekoodaus (GPU / CPU)**:
  * Yleinen tila: `CPU` (oletus) tai `Auto (GPU)`.
  * Automaattisen asettelun kameran kynnys (`maxGpuStreams`) ja jaettu samanaikainen **GPU-paikan raja (`1–64`, `maxGpuSlots`)** kaikissa ikkunoissa (live-muutokset tasapainottavat tasaisesti 300 ms:n jälkeen).
  * **Koko näytön prioriteetti** ja automaattinen **VRAM / RAM-turvavahti** (NVML, Linux DRM sysfs, Windows DXGI) 30 sekunnin ajurin katkaisijalla ja `VRAM limit`-tilan ilmaisulla.
  * **Salli GPU-dekoodaus lisäikkunoissa** ja **Näytä dekoodaustiedot näkymän merkissä**.
  * Asettelukohtaiset ohitukset (*Oletus / GPU / CPU*).
* **Suorituskykyprofiili (heikko laitteisto)** (CPU/GPU-dekoodauksesta riippumaton):
  * **Normaali (täysi)**: alkuperäinen resoluutio, tasainen skaalaus, rajaamaton FPS (oletus).
  * **Eko (Smooth)**: Muokattava ruudukon FPS-rajoitus (`5 / 8 / 10 / 12 / 15`), B-kehyksen ohitus, `960 px`:tä leveämpien streamien älykäs skaalaus `640 px`:ksi (jättäen tavalliset alivirrat koskemattomiksi) ja estetty ruudukon tasoitus.
  * **Ultra-Eco (Keyframes)**: Avainkehykset vain ruudukoissa, joissa on yli 4 kameraa.
  * Täysi alkuperäinen laatu ja FPS palautuvat automaattisesti koko näytön tilassa, 1:1-tilassa ja nopeassa toistossa.
* **Keskeytä videon dekoodaus ja renderöinti, kun ikkuna on pienennetty**: Ikkunakohtainen tauko Windowsissa, X11:ssä ja Wayland/KWinissä pitäen samalla RTSP-yhteydet elossa.
* **Global Camera Stream**: Vaihda kaikkia *Automaattisia* kameroita maailmanlaajuisesti välillä `Auto`, `Main stream` ja `Sub-stream` (manuaalisesti kiinnitetyt kamerat pitävät valintansa).

#### 3c. Kaukosäädin — LAN WebUI (Asetukset-kohdassa)
Sisäänrakennettu paikallisen verkon web-ohjauspaneeli (**oletuksena pois käytöstä**):
* **Protokolla ja suojaus**: Oletuksena on **HTTPS (TLS 1.2+)** automaattisesti luodulla itseallekirjoitetulla varmenteella (tai mukautetulla `.crt`/`.key`), HTTP Digest -todennus, määritettävä työaseman nimi ja portti (oletus `8787`).
* **WebUI-ominaisuudet**:
  * Ikkunakohtaiset ohjaimet pää- ja lisäikkunalle (asetelmakytkin, koko näyttö, lisäikkunoiden avaaminen/sulkeminen, 3 sekunnin **Tunnista monitorit** peittokuva, sijoittelun/näkymän pysyvyyskytkimet, ikkunoiden paikkojen nollaaminen).
  * **Live Grid Preview**: Tukee jopa `9×9` (81 kameraa), on-demand tilannekuvia säilyttäen kuvasuhteen ja `Video fit`, ja **Piilota merkit** -kytkintä.
  * Etä GPU/CPU, paikkarajoitukset, suorituskykyprofiili, tunnuksen kirjasinkoko, peittokuva ja kontekstivalikon säätimet.
  * Reaaliaikaiset kaksiriviset tilastokaaviot (CPU/GPU/VRAM/RAM/verkko).
  * **NVR Status modal** (virhetiedot, tallenninkohtainen mykistys, *Tarkista nyt*).
  * **Varmuuskopioiden hallinta (`ConfigBackup`) ja vienti/tuonti**: Löytää `backups/`:n ja `KVision.conf.bak`:n, luo uusia varmuuskopioita (`0600`), tukee paikallista isäntäpuolen palautusta ja tuontia **pakollisella turvavarmuuskopiolla** ja **kaksoisvahvistuksella**. Lataukset vaativat **HTTPS:n** ja tarjoavat **ei salasanoja** (muistaa WebUI-salasanat/tiivisteet, NVR-salasanat, `streamKey`- ja RTSP-URL-tunnisteet) tai **täysi** (turvavaroituksen jälkeen).
  * Live **Diagnostic Logging -kytkin** ja lokin lataus, vain luku -muotoinen **tarkastuslokin katseluohjelma**, päivitysten tarkistus ja etäkäynnistys.
* **IP-pääsyn valvonta (vain työpöytä/CLI, oletuskielto)**: Sallii oletuksena yksityiset LAN-verkot (RFC 1918) ja paikallisen isännän. Tukee yksittäisiä IP-osoitteita, CIDR-aliverkkoja ja IPv4-alueita (estolista ohittaa aina sallittujen listan), live-IP-testaajaa, julkisia/jokerimerkkejä varoituksia ja äskettäin estettyjä IP-osoitteita yhdellä napsautuksella *+ Salli*.
* **30 päivän tarkastusloki (`remote_audit.jsonl`)**: Jatkuva vain omistajien loki kirjautumisista, lukituksista, estetyistä IP-osoitteista, palvelintapahtumista ja WebUI-toiminnoista luokkasuodatuksella (*Kaikki / Kirjautumiset / Toiminnot / Estetty*) ja haulla. Säilytys (oletus `30` päivää, alue `1–3650`) on tarkoituksellisesti muokattavissa vain `KVision.conf`:n tai CLI:n kautta.

### 4. Tuo / Vie (varmuuskopiokuvake)
Siirrä täydelliset kokoonpanot (`KVision.conf` / `KVision.ini`) Linuxin ja Windowsin välillä automaattisella polun puhdistamisella, yhteensopimattoman kansion/TLS-sertifikaattipolun puhdistuksella, turvavarmuuskopiolla ennen tuontia ja aktiivisen konfigurointitiedoston polkutiedoilla.

### 5. Muutosloki (asiakirja/kellokuvake)
KVision-versioiden interaktiivinen julkaisuhistoria, uudet ominaisuudet ja virheenkorjaukset.

### 6. Tietoja (tietokuvake)
Versiotiedot, tekijän tiedot, alkuperäinen `cctv-viewer` -teksti, GitHub-/tukilinkit ja linkit hyödyllisiin arkiston komentosarjoihin kohdassa `tools/`.

---

## 10. Pikanäppäimet ja hiiren säätimet

### Pikanäppäimet:
| Näppäin / pikanäppäin | Toiminta |
|---|---|
| **F** / **F11** | Vaihda koko näyttötilaa. |
| **M** | Mykistä / poista mykistys (aktiivinen kamera äänellä). |
| **Avaruus** | Toista/Tauko Toisto-arkisto-ikkunassa. |
| **Alt + 1** - **Alt + 9** | Vaihda esiasetus-/asetteluindeksiin 1–9. |
| **Alt + vasen nuoli** | Vaihda edelliseen esiasetukseen/asetteluun. |
| **Alt + oikea nuoli** | Vaihda seuraavaan esiasetukseen/asetteluun. |
| **Nuolinäppäimet (ylös/alas/vasen/oikea)** | Navigoi aktiivisessa valinnassa kameran kuvaporttien välillä. |
| **Vaihto + nuolinäppäimet** | Valitse useita vierekkäisiä näkymäportteja (esim. solujen yhdistämistä varten). |
| **Ctrl + F** / **Ctrl + S** | Avaa / vaihda kamerahakua. |
| **Ctrl + N** | Avaa uusi lisäikkuna. |
| **Ctrl + Q** | Lopeta KVision (vahvistuskehote). |
| **F2** | Muokkaa mukautettua ruudukkojakoa *Layout & Grid Toolsissa*. |
| **+** / **-** | Optinen zoomaus sisään/ulos (PTZ-yhteensopivat Hikvision-kamerat). |
| **Nuolinäppäimet** (koko näyttö / 1x1 / PTZ-levy auki) | Panoroi / kallista PTZ-yhteensopivat Hikvision-kamerat, kun niitä pidetään; vapauta pysähtyäksesi. |
| **Vaihto** (vetoteltta) | Lukitse 16:9-kuvasuhde interaktiivisen zoomauksen aikana. |
| **Esc** | Poistu koko näytön tilasta / hylkää aktiiviset valintaikkunat, sulje PTZ-näppäimistö, *Asetukset/Asetukset*, *Tallennuskamerat* tai *Asettelu- ja ruudukkotyökalut*. |

### Hiiren vuorovaikutus:
* **Hiiren vasen painike**:
  * **Kaksoisnapsauta** kameraruutua suurentaaksesi sen koko näytön kokoiseksi. kaksoisnapsauta uudelleen palauttaaksesi ruudukon.
  * Vedä aikajanaa toistoarkistossa sujuvaa navigointia varten.
* **Hiiren keskipainike (pyörän napsautus ja vetäminen)**:
  * Panoroi digitaalisesti zoomattua videota (live-, arkistointi- ja minisoitin).
* **Hiiren oikea painike (kontekstivalikko)**:
  * Avaa klikatun ruudun nopeat toiminnot (poista, nimeä uudelleen, lisää kamera, pää-/alistreamin valinta, kuvasuhde, yhdistäminen/jakaminen, näkymän asetukset).
* **Hiiren vieritysrulla**:
  * Zoomaa aikajanaa toistoarkistossa.

---

## 11. Tilannekuvien ottaminen ja polun määrittäminen

Ota korkealaatuisia tilannekuvia mistä tahansa Live View- tai Playback Archive -näkymästä.

### Tilannekuvien ottaminen:
1. Napsauta kamerakuvakkeen peittokuvaa minkä tahansa näkymän oikeassa alakulmassa.
2. Kehys tallennetaan JPEG-muodossa (laatu 98 – käytännössä häviötön).
3. Kamerakuvake vilkkuu oranssina (`#ff7a00`) 1 sekunnin ajan vahvistuksena.
4. **Täysi resoluutio**: Arkiston tilannekuvat tallennetaan streamin täydellä alkuperäisellä dekooderin resoluutiolla ruudun koosta tai näytön skaalauksesta riippumatta.

### Polkuasetusten tallentaminen:
1. Siirry kohtaan **Asetukset** (rataskuvake).
2. Määritä kohdassa **Tallenna**:
   * **Oletuskuvien polku**: tilannekuvien kansio (oletus on OS Pictures -kansio, esim. `Pictures/CCTV`).
   * **Tallennusten oletuspolku**: Ladattujen MP4-leikkeiden kansio (oletus on OS Videos -kansio, esim. `Videos/CCTV`).
   * **Väliaikainen latauskansio (`Default` / `Custom`)**: MP4-viennin aikana luotujen väliaikaisten `.pspart`-tiedostojen kansio.
3. Napsauttamalla `...` avaa alkuperäisen käyttöjärjestelmän kansiovalitsin.
4. **Selainpainikkeen toiminta**: Avautuu määritettyyn polkuun, jos se on olemassa; muussa tapauksessa palaa kotihakemistoosi.

### Käyttöliittymäasetukset (UI):
1. Siirry kohtaan **Asetukset → Käyttöliittymä**.
2. Mukauta laattojen peittokuvia ja luettavuutta:
   * **Näytä kanavan tila vasemmassa yläkulmassa** (oletus käytössä).
   * **Näytä kameran tiedot vasemmassa alakulmassa** (oletus käytössä).
   * **Näytä dekoodauksen tiedot näyttöportin merkissä** (oletus poistettu käytöstä) — näyttää GPU/CPU-ohjaimen ja arvioidun VRAM-muistin.
   * **Näytä ohjauskuvakkeet vain, kun osoitin liikkuu** (oletus käytössä).
   * **Näytä tietokentät vain vietäessä hiiren osoitinta** (oletus poistettu käytöstä).
   * **Näkymän merkin fonttikoko** ja **Toiminto- ja äänenvoimakkuuspalkin taustan läpinäkyvyys** (`0%–100%`).

---

## 12. Päätön CLI-kaukosäädin ja version tarkastus (SSH / konsoli)

KVision sisältää päättömän konsolitilan, joka toimii **ilman työpöydän näyttöpalvelinta (`DISPLAY` / Wayland)**, mikä tekee siitä ihanteellisen kameratyöaseman hallintaan SSH:n kautta. Se kommunikoi käynnissä olevan työpöydän ilmentymän kanssa käyttäjän määrittämän paikallisen IPC-pistorasian (`kvision-ctl-<hash>`) kautta — Linuxissa `libPlayCtrl.so` on laiskalatattu, joten stdout- ja `--json`-lähtö ei sisällä `XOpenDisplay`-kohinaa.

### Peruskomennot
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

### Yleiset vaihtoehdot

* `-c, --config <path>` — kohdistus mukautettuun `KVision.conf` / `KVision.ini`-tiedostoon.
* `--demo` — kohdistus eristettyyn `--demo`-tilan ilmentymään.
* `--json` — tulosta koneellisesti luettavasta JSON-tiedostosta (toimii siististi `jq`:n kanssa).
* `--require-running` — poistu virheestä, jos vastaavaa KVision-instanssia ei ole käynnissä.
* `-u, --user <name>` — HTTP Digest -käyttäjänimi.
* `--password-prompt` / `--password-stdin` — syötä salasana turvallisesti jättämättä sitä komentotulkkihistoriaan tai `ps` (vähintään 8 merkkiä).
* `-p, --port <1024-65535>` — WebUI-kuunteluportti (oletus `8787`).
* `--https` / `--http` — palvele TLS 1.2+:n (oletus) tai tavallisen HTTP:n kautta.
* `--cert <path>` / `--key <path>` / `--regen-cert` — käytä mukautettuja PEM-varmenne-/avaintiedostoja tai luo uudelleen automaattisesti itse allekirjoitettu varmenne.
* `--station-name <name>` — mukautetun työaseman nimi, joka näkyy WebUI-otsikossa.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — vaihda RFC 1918 LAN -verkko ja paikallisen isäntäpääsy.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4-alueen sallittujen luettelo ja estolista (estolista ohittaa aina sallittujen luettelon).
* `--audit-retention <days>` — tarkastuslokin säilytysaika (`1–3650` päivää).

### Offline-varaus- ja turvallisuushuomautukset

* **Kun KVision ei ole käynnissä**, `kvision remote enable|config|disable` vahvistaa kaikki syötteet ja tallentaa ne offline-tilaan `KVision.conf`:een (mukaan lukien Digest `passwordHash`), jotta ne otetaan käyttöön automaattisesti seuraavassa käynnistyksessä. Ohita `--require-running` automaatiokomentosarjassa vaatiaksesi live-instanssia.
* **Kun KVision on käynnissä**, päivitykset tulevat voimaan välittömästi ja synkronoidaan reaaliajassa *Asetukset → Kaukosäädin* kanssa, jos Asetukset-ikkuna on auki.
* **Käyttäjän omistus**: Paikallinen IPC-liitäntä on rajoitettu samalle käyttöjärjestelmäkäyttäjälle, joka käyttää KVisionia työpöydällä. Jos muodostat yhteyden SSH:n kautta nimellä `root`, suorita `sudo -u <desktop-user> kvision remote ...`.
* Toimii identtisesti pakattujen binäärien ja `.AppImage`-tiedostojen kanssa (käytä koko polkua `.AppImage`:een, jos se ei ole `$PATH`:ssa).
