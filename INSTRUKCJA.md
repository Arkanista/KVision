# Instrukcja Obsługi programu KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Wsparcie projektu:** Jeśli program KVision jest dla Ciebie przydatny i podoba Ci się wykonana praca, możesz wesprzeć rozwój projektu [stawiając mi kawę](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Ta instrukcja obsługi została przygotowana, sformatowana i przetłumaczona przy użyciu sztucznej inteligencji (AI).

**KVision** to zaawansowana aplikacja klasy VMS (Video Management System) przeznaczona do jednoczesnego podglądu strumieni wideo na żywo (RTSP/ONVIF) oraz integracji z rejestratorami NVR/DVR firmy Hikvision (zarówno w trybie Live, jak i odtwarzania archiwum Playback).

Program został zoptymalizowany pod kątem stabilności, płynności działania (60 FPS) oraz minimalnego obciążenia zasobów systemowych.

## Spis Treści
1. [Opis Działania Przycisków](#1-opis-działania-przycisków)
2. [Instalacja i Uruchamianie](#2-instalacja-i-uruchamianie)
3. [Zarządzanie Rejestratorami NVR/DVR](#3-zarządzanie-rejestratorami-nvrdvr)
4. [Podgląd na Żywo (Live View) i Nakładki Viewportów](#4-podgląd-na-żywo-live-view-i-nakładki-viewportów)
5. [Układy Ekranu, Presety oraz Pasek Narzędziowy](#5-układy-ekranu-presety-oraz-pasek-narzędziowy)
6. [Panel Statystyk Systemowych (System Stats)](#6-panel-statystyk-systemowych-system-stats)
7. [Odtwarzacz Archiwum Nagrań (Playback Archive)](#7-odtwarzacz-archiwum-nagrań-playback-archive)
8. [Pobieranie Nagrań (Downloader)](#8-pobieranie-nagrań-downloader)
9. [Zaawansowane Ustawienia i Personalizacja w Panelu Opcji](#9-zaawansowane-ustawienia-i-personalizacja-w-panelu-opcji)
10. [Skróty Klawiszowe i Sterowanie Myszami](#10-skróty-klawiszowe-i-sterowanie-myszami)
11. [Wykonywanie Zrzutów Ekranu (Stopklatek) i Konfiguracja Ścieżek](#11-wykonywanie-zrzutów-ekranu-stopklatek-i-konfiguracja-ścieżek)
12. [Zdalne Sterowanie WebUI i Sprawdzanie Wersji z Konsoli / SSH (CLI)](#12-zdalne-sterowanie-webui-i-sprawdzanie-wersji-z-konsoli--ssh-cli)

---

## 1. Opis Działania Przycisków

W tej sekcji opisano znaczenie wszystkich ikon i przycisków używanych w aplikacji.

### Pasek Górny (Top Tool Bar)
* {ICON:quit} **Zamknięcie Okna**: Wyświetla prośbę o potwierdzenie wyjścia i zamyka program.
* {ICON:pin} **Przypięcie Paska**: Blokuje pasek w pozycji rozwiniętej lub pozwala na jego automatyczne zwijanie.
* {ICON:fullscreen} **Pełny Ekran**: Przełącza całe okno programu w tryb pełnoekranowy.
* {ICON:minimize} **Minimalizuj**: Zwija okno programu na systemowy pasek zadań.
* {ICON:options} **Opcje**: Otwiera lub zamyka wysuwany panel boczny ustawień i rejestratorów.
* {ICON:new_window} **Nowe Okno**: Otwiera niezależne, dodatkowe okno pomocnicze na podgląd kamer.
* {ICON:search} **Wyszukiwarka kamer (`Ctrl+F` / `Ctrl+S`)**: Otwiera szybkie wyszukiwanie kamer po nazwie lub adresie IP we wszystkich rejestratorach i układach.
* {ICON:nvr_status} **Status zdrowia NVR**: Zielony (OK) lub pulsujący czerwony (błąd) wskaźnik monitoringu rejestratorów — kliknięcie otwiera okno diagnostyki `NvrStatusDialog`.
* {ICON:archive} **Archiwum**: Otwiera odtwarzacz archiwum nagrań (Playback Window).
* {ICON:instructions} **Instrukcja**: Wyświetla to okno z dokumentacją i pomocą techniczną.
* {ICON:stats} **Statystyki**: Włącza/wyłącza lewy panel monitorujący zasoby systemowe (CPU, RAM, GPU, VRAM, Sieć).
* {ICON:lock} **Blokada Siatki**: Blokuje edycję i przypadkową zmianę układu siatki kamer.
* {ICON:hamburger} **Więcej Opcji**: Otwiera zaawansowane narzędzia układu, proporcji, dekodowania i asymetrycznego scalania siatki.

### Nakładki Viewportów (Kamery)
* {ICON:snapshot} **Stopklatka**: Wykonuje bezstratny zrzut obrazu w pełnej rozdzielczości do pliku JPEG.
* {ICON:play} **Archiwum Kamery**: Przechodzi do odtwarzania archiwum tej kamery (z konfigurowalnym cofnięciem czasu).
* {ICON:quick_play} **Szybki podgląd wstecz (Mini-odtwarzacz)**: Uruchamia odtwarzanie nagrań z ostatnich 30 minut bezpośrednio wewnątrz danego kafelka kamery, umożliwiając szybki przegląd niedawnych zdarzeń bez opuszczania widoku na żywo i bez otwierania pełnego okna archiwum.
* {ICON:grid_1x1} **Tryb 1:1**: Wyświetla wideo w jego oryginalnej, natywnej rozdzielczości (bez rozciągania).
* {ICON:zoom_in} **Powiększenie**: Włącza interaktywne zbliżenie wybranego prostokątem fragmentu wideo. Przytrzymanie klawisza `Shift` w trakcie zaznaczania wymusza proporcje 16:9. Przytrzymanie i przeciągnięcie wciśniętego kółka myszy pozwala na swobodne przesuwanie powiększonego obrazu (Pan Zoom).
* {ICON:zoom_out} **Reset Zoomu**: Wyłącza zbliżenie cyfrowe i przywraca oryginalny kadr kamery.
* {ICON:ptz} **Sterowanie PTZ**: Otwiera ekranowy panel 8-kierunkowy (pan/tilt/skosy), selektor prędkości (`1–7`), zoom optyczny (`+` / `−`), uchwyt przeciągania w rogu i przycisk zamykania (`×`) dla kamer Hikvision obsługujących PTZ.
* {ICON:speaker_unmute} **Wyciszenie Audio**: Wskazuje odciszony dźwięk; kliknięcie wycisza strumień audio kamery.
* {ICON:speaker_mute} **Odciszenie Audio**: Wskazuje wyciszony dźwięk; kliknięcie włącza strumień audio kamery.

### Odtwarzacz Archiwum (Playback Window)

**Górny pasek sterowania (Top Bar):**
* {ICON:close} **Zamknij**: Zamyka okno odtwarzacza archiwum nagrań.
* {ICON:pin} **Przypięcie paska**: Blokuje górny pasek w pozycji rozwiniętej lub pozwala na jego automatyczne ukrywanie.
* {ICON:fullscreen} **Pełny ekran**: Przełącza okno odtwarzacza w tryb pełnoekranowy.
* {ICON:sidebar} **Pokaż/Ukryj panel boczny**: Przełącza widoczność paska bocznego z listą kamer i rejestratorów.
* {ICON:timeline_show} / {ICON:timeline_hide} **Pokaż/Ukryj oś czasu**: Włącza lub wyłącza dolny panel z osią czasu i elementami nawigacji czasowej.
* {ICON:video_folder} **Folder nagrań**: Otwiera systemowy folder zawierający pobrane wycinki wideo.
* {ICON:photo_folder} **Folder zrzutów**: Otwiera systemowy folder zawierający zapisane stopklatki (zrzuty ekranu).
* przyciski siatki `1x1`, `1x2`, `2x1`, `2x2`: Przełączają układ wyświetlania odtwarzacza na odpowiednio 1, 2 (pionowo/poziomo) lub 4 jednocześnie odtwarzane kamery.

**Dolny pasek i Oś czasu (Bottom Bar & Timeline):**
* {ICON:prev_day} **Poprzedni dzień**: Przechodzi do odtwarzania nagrań z poprzedniego dnia.
* {ICON:calendar_select} **Wybór daty (Kalendarz)**: Otwiera interaktywny kalendarz umożliwiający precyzyjny wybór konkretnego dnia.
* {ICON:next_day} **Następny dzień**: Przechodzi do odtwarzania nagrań z następnego dnia.
* {ICON:today} **Dzisiaj**: Szybkie przejście do nagrań z bieżącego dnia.
* {ICON:refresh_recordings} **Odśwież nagrania**: Odświeża siatkę nagrań i ponownie wyszukuje dostępne fragmenty wideo na rejestratorze.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Skalowanie osi czasu**: Zmienia przedział widocznego czasu na osi (odpowiednio 1 godzina, 8 godzin lub cała doba dla precyzyjnego pozycjonowania).
* {ICON:timeline_center} **Wycentruj oś**: Przesuwa widok osi czasu tak, aby aktualny punkt odtwarzania znalazł się dokładnie na środku.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Prędkość odtwarzania**: Pozwala przyspieszyć odtwarzanie nagrań (odpowiednio standardowe, dwukrotne lub czterokrotne).
* {ICON:download} **Pobieranie**: Otwiera narzędzie do wycinania i pobierania wybranego fragmentu wideo na dysk komputera.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Skok wstecz**: Cofa odtwarzanie o odpowiednio 60, 45 lub 15 sekund wstecz.
* {ICON:play} / {ICON:pause} **Odtwarzaj / Pauza**: Uruchamia lub wstrzymuje odtwarzanie strumienia wideo z archiwum.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Skok w przód**: Przesuwa odtwarzanie o odpowiednio 15, 45 lub 60 sekund w przód.

**Inne ikony diagnostyczne i kontrolne:**
* {ICON:calendar} **Kalendarz**: Ogólne oznaczenie operacji kalendarzowych w programie.
* {ICON:clock} **Czas**: Ogólne oznaczenie nawigacji i wyboru ram czasowych.
* {ICON:zoom} **Skalowanie**: Reprezentuje operacje skalowania widoków i osi.
* {ICON:timeline_toggle} **Przełącznik Osi**: Oznaczenie widoczności i odświeżania paska czasu.
* {ICON:trash} **Usuwanie**: Służy do bezpiecznego usuwania skonfigurowanych rejestratorów lub widoków.
* {ICON:warning} **Ostrzeżenie**: Pojawia się przy ważnych komunikatach systemowych i oknach usunięcia.

---

## 2. Instalacja i Uruchamianie

Gotowe pakiety instalacyjne dla wszystkich wspieranych systemów są publikowane na stronie [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Instalator:** Pobierz i uruchom `KVision-windows-x64-setup.exe`.
* **Wersja przenośna (Portable):** Rozpakuj `KVision-windows-x64.zip` do wybranego folderu i uruchom `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
Aby zainstalować program z przygotowanej paczki binarnej, wykonaj:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Pakiet automatycznie zainstaluje program, plik aktywacyjny `.desktop` oraz wymagane biblioteki Hikvision SDK w systemowej ścieżce `/usr/lib/kvision`.

### Debian / Ubuntu (gotowy pakiet `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Nadaj uprawnienia do uruchomienia i odpal plik (aktualizacje różnicowe obsługiwane są przez plik `.zsync`):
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

### Ręczna kompilacja (ze źródeł)
Jeśli zamiast gotowej paczki chcesz skompilować program ręcznie (np. na innej dystrybucji Linuksa):

1. Zainstaluj wymagane zależności do budowania oraz działania programu. W systemie Arch Linux / CachyOS wywołaj:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Skonfiguruj projekt za pomocą CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Skompiluj kod:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Zainstaluj aplikację w systemie:
   ```bash
   sudo cmake --install build
   ```

### Kompilacja na Ubuntu / Debian (oraz pochodnych)

#### Opcja A: Szybki skrypt instalacyjny (Zalecane)
Możesz skompilować i zainstalować KVision ze wszystkimi zależnościami jednym poleceniem przy użyciu dołączonego skryptu:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opcja B: Ręczna kompilacja krok po kroku
1. Włącz repozytorium `universe` (wymagane na Ubuntu 22.04 / 24.04 dla pakietów multimedialnych Qt5) i zainstaluj pakiety:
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
2. Skonfiguruj i skompiluj projekt:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Zainstaluj w systemie:
   ```bash
   sudo cmake --install build
   ```

### Uruchamianie i przydatne flagi wiersza poleceń
Program można uruchomić z menu systemowego lub wpisując w terminalu:
```bash
kvision
```

Najważniejsze flagi startowe:
* `--full-screen` — uruchomienie od razu w trybie pełnoekranowym (używane m.in. przy autostarcie po zalogowaniu).
* `-c, --config <ścieżka>` — użycie niestandardowego pliku konfiguracyjnego `KVision.conf` / `KVision.ini`.
* `--verbose` — szczegółowe logi diagnostyczne w konsoli (m.in. `[PTZ]`, GPU, WebUI).
* `--demo` — uruchomienie trybu demonstracyjnego w izolowanej konfiguracji z wirtualnymi kamerami oraz symulacją PTZ (bez ingerencji w rzeczywiste ustawienia).
* `--auxiliary` — uruchamianie dodatkowego okna pomocniczego (zarządzane automatycznie przez aplikację).

Polecenia konsolowe działające bez pulpitu (`kvision version`, `kvision status`, `kvision remote ...`) zostały szczegółowo opisane w [Sekcji 12](#12-zdalne-sterowanie-webui-i-sprawdzanie-wersji-z-konsoli--ssh-cli).

### Rozwiązywanie problemów: Podgląd na żywo i strumienie wideo (Ubuntu / Debian)

#### Kamery zostały wykryte, ale w kafelkach widnieje czarny ekran lub wykrzyknik
Jeśli KVision łączy się z rejestratorem i poprawnie pobiera nazwy/listę kamer, ale obraz wideo się nie wyświetla:

1. **Brakujące wtyczki odtwarzacza QtMultimedia w Ubuntu:**
   Upewnij się, że w systemie zainstalowane są wtyczki runtime modułu QtMultimedia:
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Bez pakietu `libqt5multimedia5-plugins` silnik `VideoOutput` środowiska Qt Quick nie jest w stanie wyrenderować zdekodowanych klatek na ekranie.

2. **Protokół transportu RTSP (blokowanie pakietów UDP):**
   Domyślnie negocjacja strumienia RTSP może próbować protokołu UDP. Większość domowych i firmowych routerów (zwłaszcza z przekierowaniem portów / NAT) oraz wiele rejestratorów Hikvision blokuje pakiety UDP.
   * W KVision otwórz **Rejestratory** (ikona serwera na pasku bocznym) i przejdź do edycji rejestratora.
   * Zmień pole **Transport RTSP** z `Auto` lub `UDP` na **`TCP`**.

3. **Konieczność pełnej instalacji (`sudo cmake --install build`):**
   Nie uruchamiaj programu bezpośrednio z katalogu `build/` bez wcześniejszej instalacji. Polecenie `sudo cmake --install build` umieszcza biblioteki Hikvision SDK w systemowej ścieżce wieloarchitekturowej (`/usr/lib/x86_64-linux-gnu/kvision`), co jest niezbędne do poprawnego działania odtwarzacza archiwum.

4. **Test strumienia poza KVision:**
   Możesz zweryfikować dostępność strumienia RTSP w swoim systemie, wpisując w konsoli:
   ```bash
   ffplay -rtsp_transport tcp "rtsp://UZYTKOWNIK:HASLO@IP:PORT/Streaming/Channels/101"
   ```
   Jeśli `ffplay` z flagą `-rtsp_transport tcp` poprawnie wyświetla obraz, a KVision ma czarny ekran – przyczyną jest brak wtyczki `libqt5multimedia5-plugins`.

5. **Lokalny test za pomocą wbudowanego symulatora NVR:**
   Aby całkowicie wykluczyć problemy z routerem, przekierowaniem portów (NAT), zaporą sieciową lub fizycznym urządzeniem, możesz uruchomić lokalny symulator rejestratora Hikvision:
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Następnie w KVision dodaj rejestrator o parametrach:
   * **IP:** `127.0.0.1`
   * **Port HTTP:** `17080`
   * **Port RTSP:** `17554`
   * **Użytkownik:** `admin`
   * **Hasło:** `12345`
   * **Transport RTSP:** `TCP`

   Kliknij **„Wykryj kamery”** i zapisz. Jeśli w siatce pojawią się plansze testowe z zegarem czasu rzeczywistego, oznacza to, że KVision oraz obsługa niestandardowych portów działają na Twoim komputerze bez zarzutu, a problem z fizycznym NVR leży po stronie sieci lub ustawień urządzenia.

### Rozwiązywanie problemów ze skalowaniem (KDE Plasma)

Począwszy od wersji 2.4.4, KVision automatycznie wykrywa i poprawnie stosuje ułamkowe skalowanie pulpitu (np. 125%, 145%, 150%) skonfigurowane w ustawieniach KDE Plasma. Interfejs użytkownika powinien teraz skalować się poprawnie i natywnie, bez konieczności ręcznej interwencji.

#### Natywne wsparcie dla Wayland

Aby zapewnić najlepszą jakość skalowania i wydajność pod Waylandem, upewnij się, że masz w systemie zainstalowany opcjonalny pakiet `qt5-wayland`. Pozwala to KVision działać natywnie pod Waylandem zamiast przechodzić w tryb zgodności XWayland.

Dla Arch Linux / Manjaro / CachyOS:
```bash
sudo pacman -S qt5-wayland
```

Dla Debian / Ubuntu / Linux Mint:
```bash
sudo apt install qtwayland5
```

#### Ręczne wymuszanie skalowania (Tryb wstecznej kompatybilności)

Jeśli używasz starszej wersji, niestandardowej konfiguracji, lub po prostu chcesz ręcznie wymusić inny współczynnik skalowania niż ten przypisany systemowo, możesz to zrobić przy pomocy zmiennych środowiskowych.

Na przykład, aby wymusić skalowanie **150%**, uruchom program z poziomu terminala poleceniem:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

*(Możesz to ustawić na stałe modyfikując aktywator aplikacji `kvision.desktop` w edytorze menu KDE i wpisując te zmienne w polu "Zmienne środowiskowe").*

---

## 3. Zarządzanie Rejestratorami NVR/DVR

Aby skonfigurować połączenie z rejestratorem Hikvision:
1. Otwórz panel boczny opcji i przejdź do zakładki **Rejestratory** (ikona serwera).
2. Wprowadź dane dostępowe urządzenia:
   * **Adres IP**: Adres sieciowy rejestratora.
   * **Port SDK**: Port sieciowy SDK Hikvision (domyślnie `8000`).
   * **Port HTTP / ISAPI**: Port komunikacji HTTP/ISAPI do wykrywania kamer i możliwości PTZ (domyślnie `80`).
   * **Port RTSP**: Port strumieni wideo RTSP (domyślnie `554`).
   * **Transport RTSP**: Wybór protokołu (`TCP`, `UDP` lub `Auto`; zalecane `TCP`).
   * **Użytkownik**: Nazwa użytkownika (np. `admin`).
   * **Hasło**: Hasło dostępowe do rejestratora.
   * **Klucz strumienia / Stream key (BETA, opcjonalnie)**: Dla rejestratorów z włączonym szyfrowaniem strumienia Hikvision (*Stream Encryption*) wprowadź kod weryfikacyjny (rozróżnia wielkość liter; dostępny jest przycisk pokaż/ukryj hasło). Umożliwia odszyfrowywanie obrazu AES-128 na żywo (przez SDK), w odtwarzaczu archiwum, na miniaturach oraz podczas pobierania plików MP4. Ponieważ zaszyfrowane strumienie są dekodowane na CPU zamiast GPU, dla nieszyfrowanych rejestratorów pozostaw to pole puste.
   * **Wyłącz PTZ dla rejestratora**: Przełącznik pozwalający całkowicie ukryć kontrolki PTZ dla wszystkich kamer z tego urządzenia (przydatne w analogowych rejestratorach DVR ze stałymi kamerami).
3. Kliknij **Połącz** (lub **Zapisz**).
4. Po pomyślnym połączeniu aplikacja automatycznie wykryje wszystkie aktywne kamery (kanały) podłączone do NVR/DVR i doda je do listy.
5. **Kolorowe przyciski akcji i Przywróć układ NVR**: Przyciski akcji na karcie każdego rejestratora są oznaczone kolorami dla szybkiego skanowania wzrokowego. Jeśli domyślny preset siatki dla danego rejestratora został usunięty, przycisk **Przywróć układ NVR** pozwala go odtworzyć jednym kliknięciem (przycisk jest nieaktywny, gdy układ już istnieje, również gdy jest ukryty).
6. **Wyświetlanie list kamer (`NvrCamerasWindow`)**: Kliknięcie przycisku z ikoną monitora na kafelku danego rejestratora otwiera dedykowane okno z kafelkową listą wykrytych kamer. W tym oknie możesz:
   * **Generować miniatury (`Generate thumbnails`)**: Pobiera w tle pojedyncze klatki ze strumieni pomocniczych (Sub Stream) i ustawia je jako miniatury tła kafelków.
   * **Wyłączać nieaktywne kanały NVR/DVR**: Przełączniki dla pojedynczych kanałów oraz operacje zbiorcze (*Zaznacz/odznacz wszystkie*, przełącznik *Pokaż wyłączone kanały*). Wyłączone kanały są pomijane na pasku bocznym Archiwum (wraz z pomijaniem zapytań o retencję i ruch), w Wyszukiwarce kamer, przy zbiorczym generowaniu miniatur, akcji *Dodaj wszystkie kanały* oraz przy wyliczaniu rozmiaru siatki presetów NVR — zachowując własne nazwy kamer przy ponownym wykrywaniu.
   * **Wyłączać PTZ dla pojedynczej kamery**: Indywidualny przełącznik wyłączający ikonę i panel PTZ na wybranym kanale.
   * **Ustawiać dopasowanie obrazu (`Video fit`) per kamera**: Przycisk przełączania trybu (`Fill` / `Fit` / `Stretch`) na pojedynczym kafelku oraz akcja zbiorcza dla zaznaczonych kamer.
   * **Przypisywać kamery do podglądu (Drag & Drop oraz Kliknij i Przypisz)**: Chwyć kafelek kamery i przeciągnij go bezpośrednio na wybrany viewport na siatce (albo zaznacz viewport i kliknij zielony przycisk **„+”**).
   * **Lokalnie zmieniać nazwy kamer**: Ikona ołówka pozwala nadać lokalną nazwę bez modyfikacji ustawień na rejestratorze (z opcją przywrócenia domyślnej nazwy przyciskiem „Resetuj”).
7. **Statusy zalogowania SDK (Wskaźnik kropki)**: Obok nazwy każdego rejestratora na liście znajduje się kolorowa kropka statusu:
   * **Zielona (LOGGED IN)**: Aktywne połączenie sesyjne SDK Hikvision (wymagane do operacji PTZ, obsługi archiwum i pobierania).
   * **Czerwona (NOT LOGGED IN)**: Brak aktywnego połączenia sesyjnego SDK (np. przed pierwszym żądaniem lub po wylogowaniu). Strumienie na żywo RTSP działają niezależnie od statusu sesji SDK (z wyjątkiem strumieni zaszyfrowanych `streamKey`).
8. **Monitorowanie zdrowia rejestratorów (`NvrStatusDialog`)**: KVision w tle cyklicznie sprawdza stan rejestratorów pod kątem błędów offline/logowania, przeciążenia CPU (>85%), usterek sprzętowych, błędów HDD/S.M.A.R.T., niesformatowanych dysków oraz przepełnionych dysków bez nadpisywania. Status jest widoczny na pasku górnym oraz w WebUI, z możliwością wyciszenia alertów dla wybranego rejestratora i ręcznego uruchomienia **Sprawdź teraz**.
9. **Usuwanie rejestratora z listy**: Czerwona ikona kosza uruchamia dwuetapowe potwierdzenie bezpieczeństwa (*Confirm NVR Deletion* -> *Warning!*), po czym program wylogowuje się z rejestratora, usuwa go z konfiguracji i automatycznie czyści wygenerowane dla niego presety siatki.

---

## 4. Podgląd na Żywo (Live View) i Nakładki Viewportów

Okno główne programu odpowiada za wyświetlanie obrazu na żywo:
* **Siatka kamer**: Wyświetla jednocześnie strumienie RTSP lub bezpośrednio z SDK Hikvision.
* **Wybór jakości strumienia**: Klikając prawym przyciskiem myszy na dany kafelek kamery, możesz wybrać strumień główny (**Main Stream**) o najwyższej rozdzielczości lub pomocniczy (**Sub Stream**) w celu zmniejszenia obciążenia sieci i karty graficznej (dostępny jest też globalny przełącznik w *Ustawienia → Dekodowanie i jakość*).
* **Dopasowanie obrazu / proporcje (`Stretch` / `Fit` / `Fill`)**: Możesz wybrać sposób wypełniania kafelka przez wideo na trzech poziomach:
  * **Globalnie** w *Ustawienia → Interfejs użytkownika* oraz *Narzędzia układu i siatki*.
  * **Per kamera** w oknie *Kamery rejestratora*.
  * **Per viewport** przez podmenu prawego przycisku myszy **Proporcje obrazu**, *Ustawienia viewportu* oraz *Narzędzia układu i siatki* (wraz z przyciskiem **Resetuj viewporty**, który czyści ręczne nadpisania kafelków bez usuwania ustawień kamer na poziomie rejestratora).
* **Wyszukiwarka kamer (`Ctrl+F` / `Ctrl+S`)**: Pozwala błyskawicznie znaleźć kamerę po nazwie lub adresie IP we wszystkich rejestratorach i układach. Kliknięcie wyniku przełącza na odpowiedni widok z podświetleniem kafelka; możesz też przeciągnąć znalezioną kamerę bezpośrednio na dowolny slot siatki.
* **Szybkie przełączanie pełnego ekranu (Double-Click)**: Dwukrotne kliknięcie lewym przyciskiem myszy na dowolny kafelek kamery w siatce natychmiast maksymalizuje go na cały obszar wyświetlania (pełny ekran pojedynczego kafelka). Ponowne dwukrotne kliknięcie przywraca poprzednią siatkę wielu kamer.
* **Auto-ukrywanie paska górnego**: Pasek górny może automatycznie zwijać się do górnej krawędzi ekranu po zjechaniu z niego kursorem myszy (opcja konfigurowalna w *Ustawienia → Interfejs użytkownika* lub przyciskiem pinezki; z regulowaną wysokością obszaru aktywacji w px, opóźnieniem ukrycia w ms oraz przezroczystością tła).
* **Obsługa wielu monitorów i okien pomocniczych**: Możesz otworzyć niezależne dodatkowe okna pomocnicze (`Auxiliary Windows`) skrótem `Ctrl+N` lub przyciskiem **„NOWE OKNO”** (do limitu `0–3` ustawianego w opcjach). KVision zapamiętuje docelowy monitor każdego okna (dopasowywany po numerze seryjnym, nazwie wyjścia, modelu lub indeksie — w tym na Linux Wayland / KDE KWin / GNOME), normalny rozmiar i położenie, stan (`okno`, `zmaksymalizowane`, `pełny ekran`), listę otwartych okien pomocniczych oraz ostatnio załadowany układ w każdym oknie pomocniczym. Przycisk **Przywróć domyślne położenie okien** w ustawieniach jednocześnie przenosi wszystkie otwarte okna z powrotem na główny monitor bez przerywania strumieni.

### Przyciski Sterujące na Kafelkach (Viewportach)
W prawym dolnym rogu każdego kafelka kamery (po najechaniu kursorem lub na stałe, zależnie od ustawień interfejsu) wyświetla się **ujednolicony segmentowy pasek akcji** (z regulowaną przezroczystością tła w ustawieniach), zawierający do sześciu ikon sterowania. W lewym górnym rogu może też pojawiać się plakietka statusu oraz **plakietka dekodowania GPU/CPU** (opcjonalnie ze sterownikiem i szacowanym zużyciem VRAM).

1. **Ikona Aparatu (Stopklatka)**: Zapisuje zrzut ekranu w pełnej, natywnej rozdzielczości strumienia bezpośrednio z dekodera (JPEG jakość 98). Pomyślny zapis sygnalizowany jest rozbłyskiem ikony na pomarańczowo (`#ff7a00`) przez 1 sekundę.
2. **Ikona Play (Archiwum)**: Otwiera okno `PlaybackWindow` dla tej kamery, startując od skonfigurowanego przesunięcia czasowego wstecz (konfigurowalne w *Ustawienia → Odtwarzanie*).
3. **Ikona Zakręconej Strzałki (Szybki podgląd wstecz / Mini-odtwarzacz)**: Uruchamia błyskawiczne odtwarzanie nagrań archiwalnych z ostatnich 30 minut bezpośrednio wewnątrz kafelka danej kamery, bez opuszczania widoku na żywo.
   * **Panel Sterowania**: Odtwarzaj/Pauza, wskaźnik czasu i przesunięcia (np. `-12:34`), interaktywny suwak osi czasu z turkusowymi paskami dostępnych nagrań, wybór prędkości (`1x`, `2x`, `4x`) oraz przycisk zamknięcia (`✕`).
   * **Obsługa Zoomu i Przesuwania**: Wewnątrz mini-odtwarzacza w pełni działa interaktywne powiększanie lupą oraz przesuwanie obrazu środkowym przyciskiem myszy (Pan Zoom).
4. **Ikona 1:1 (Skalowanie natywne)**: Przełącza tryb wyświetlania wideo piksel-w-piksel w oryginalnej rozdzielczości bez rozciągania. Aktywny tryb podświetla się na jasnoturkusowo.
5. **Ikona Lupy (Interaktywne Powiększenie)**: Pozwala przybliżyć prostokątem wybrany fragment obrazu:
   * **Proporcjonalny zoom**: Przytrzymanie klawisza **Shift** w trakcie rysowania prostokąta wymusza proporcje 16:9.
   * **Przesuwanie powiększonego obrazu (Pan Zoom)**: Przytrzymaj **środkowy przycisk myszy (kółko)** i przeciągaj, aby przesuwać powiększony kadr (działa na żywo, w archiwum i w mini-odtwarzaczu).
   * **Reset**: Gdy obraz jest przybliżony, kliknięcie lupy (czerwona obwódka i minus) przywraca pełen kadr.
6. **Ikona z czterema strzałkami (Sterowanie PTZ)**: Wyświetlana tylko na kanałach obsługujących PTZ (wykrywane automatycznie przez ISAPI `PTZCtrlProxy` / `PTZCtrl`; jeśli nie można ustalić możliwości, ikona zostaje widoczna). Można ją wyłączyć dla całego rejestratora lub pojedynczej kamery. Kliknięcie otwiera ekranowy panel PTZ:
   * **Przyciski kierunkowe**: 8 kierunków (góra, dół, lewo, prawo oraz skosy) — ruch trwa podczas przytrzymania przycisku.
   * **Prędkość (środek)**: Zakres `1–7` (domyślnie `4`). Lewy klik zwiększa prędkość, prawy zmniejsza.
   * **+ / −**: Przybliżanie / oddalanie optyczne podczas przytrzymania przycisku.
   * **Przesuwanie i zamykanie**: Uchwyt w lewym górnym rogu pozwala przeciągnąć panel (dwuklik resetuje pozycję). Okrągły przycisk zamknięcia (`×`) w prawym górnym rogu zatrzymuje ruch, chowa panel i oddaje fokus klawiatury do viewportu.
   * **Klawiatura**: Na pełnym ekranie, w układzie 1x1 lub przy otwartym panelu PTZ klawisze strzałek obracają/pochylają kamerę podczas przytrzymania (`Esc` zamyka panel PTZ w widoku siatki). Ruch zatrzymuje się automatycznie po wyjściu z pełnego ekranu, zmianie kamery lub utracie fokusu.

---

## 5. Układy Ekranu, Presety oraz Pasek Narzędziowy

Układy pozwalają organizować rozmieszczenie kamer na ekranie. Z poziomu zakładki **Układy** (ikona gwiazdki) możesz:
* **Tworzyć nowe presety**: Dodaj własny układ o dowolnej konfiguracji kolumn i wierszy (np. 2x2, 3x3, 4x4).
* **Konfigurować kolor i dekodowanie**: Możesz przypisać indywidualny kolor etykiety układu oraz wymusić tryb dekodowania dla konkretnego układu (*Domyślny* / *GPU* / *CPU*).
* **Przypisywać i zamieniać kamery**: Chwyć kamerę z listy kamer rejestratora lub wyszukiwarki i upuść ją bezpośrednio na wybranym viewporcie w siatce głównej (albo zaznacz viewport i kliknij zielony przycisk **„+”**). Aby zamienić dwie kamery miejscami w widoku na żywo, chwyć kafelek i przeciągnij go na inny slot (nadal działa też opcja **„Zamień miejscami”** pod prawym przyciskiem myszy).

### Przyciski Paska Górnego (Top Tool Bar)
Pasek górny zawiera kompletny zestaw kontrolek nawigacyjnych i funkcyjnych aplikacji:
1. **Zamknięcie Okna (Czerwony przycisk ✕)**: Przechwytuje zdarzenie zamknięcia i wyświetla okno dialogowe z potwierdzeniem wyjścia.
2. **Pinezka (Pin Bar)**: Blokuje pasek w pozycji rozwiniętej lub pozwala na jego automatyczne ukrywanie po opuszczeniu przez kursor myszy.
3. **Pełen Ekran**: Błyskawicznie przełącza aktywne okno w tryb pełnoekranowy i z powrotem.
4. **Minimalizuj**: Minimalizuje okno na pasek zadań. Po przywróceniu okno wraca do poprzedniego stanu.
5. **OPCJE**: Otwiera wysuwany z lewej krawędzi panel ustawień, rejestratorów, presetów, grup, importu/eksportu, changelogu i informacji o programie.
6. **NOWE OKNO**: Otwiera niezależne okno pomocnicze (`Auxiliary Window`) dla konfiguracji wielomonitorowych.
7. **WYSZUKAJ**: Otwiera wyszukiwarkę kamer (`Ctrl+F` / `Ctrl+S`).
8. **STATUS NVR**: Zielona lub pulsująca czerwona kontrolka zdrowia rejestratorów (otwiera `NvrStatusDialog`).
9. **ARCHIVE**: Otwiera odtwarzacz archiwum nagrań (`PlaybackWindow`).
10. **INSTRUKCJA**: Uruchamia to okno dokumentacji użytkownika.
11. **STATYSTYKI**: Przełącza wysuwany panel monitoringu zużycia zasobów komputera.
12. **Blokada Siatki (Kłódeczka)**: Zabezpiecza aktywny układ przed przypadkową zmianą rozmiaru siatki.
13. **Przyciski Rozmiarów Siatki (od 1x1 do 9x9)**: Szybkie przełączanie liczby kolumn i wierszy (do 81 kamer jednocześnie).
14. **Więcej Opcji (Hamburger Menu)**: Otwiera okno `Layout & Grid Tools` (Narzędzia Układu i Siatki).
15. **Przyciski Presetów/Widoków**: Dynamicznie renderowane przyciski przypisanych układów i grup.

### Zaawansowana parametryzacja siatki i proporcji (`Layout & Grid Tools`)
Odświeżone okno `ToolsWindow` zawiera nagłówek aktywnego widoku, obsługę pełnego ekranu dla okien pomocniczych oraz zamykanie klawiszem `Esc`:
1. **Odblokowanie panelu (`Unlock tools pane`)**: Zabezpiecza przed przypadkową zmianą zaawansowanych parametrów układu.
2. **Niestandardowy podział siatki (`F2` / Przytrzymanie)**: Przyciski siatki od 1x1 do 9x9 można przeprogramować — przytrzymaj lewy przycisk myszy lub zaznacz i wciśnij **`F2`**, wpisz własny podział (np. `2x3`, `1x4`) i zatwierdź klawiszem Enter.
3. **Proporcje geometrii siatki (`Geometry Ratio`)**: Pozwala wymusić proporcje **16:9** lub **4:3**.
4. **Dopasowanie obrazu (`Video fit`) i Reset viewports**: Zintegrowany wybór `Stretch` / `Fit` / `Fill` oraz przycisk resetowania nadpisanych proporcji pojedynczych viewportów.
5. **Dekodowanie dla bieżącego układu**: Szybki wybór trybu dekodowania (*Domyślny* / *GPU* / *CPU*).
6. **Blokada siatki i operacje na komórkach**: Zsynchronizowany przełącznik blokady siatki, **Scal zaznaczone komórki (`Merge Highlighted Cells`)** oraz **Podziel zaznaczoną komórkę (`Split Selected Cell`)**.

### Grupy widoków, zwijane ramki na pasku górnym i sortowanie przeciąganiem
Zakładka **Grupy układów** posiada przejrzysty, dwukolumnowy edytor z **podglądem paska górnego na żywo**, przeciąganiem elementów, separatorami oraz czytelnymi stanami **Ukryty / Tylko w grupie / Na pasku**.

#### Tworzenie, zmiana nazwy i usuwanie grup
1. Otwórz panel opcji (**{ICON:options}**) i wybierz **Grupy układów** (pod **Układami**).
2. Wpisz nazwę w polu **Nazwa nowej grupy...** i kliknij **Utwórz grupę** (lub naciśnij **Enter**).
3. Kliknij pole nazwy na karcie grupy, aby zmienić jej nazwę, i zatwierdź **Enter**.
4. Ikona kosza usuwa wyłącznie grupę (układy pozostają zachowane). Przycisk **Rozwiąż grupę** usuwa wszystkie grupy jednocześnie.

#### Przypisywanie układów i przełącznik „Pokaż też jako nieprzypisany”
* Dowolny widok (**Układ**, **Widok NVR**, **Siatka NVR**) może należeć do jednej lub wielu grup.
* Włączenie przełącznika **Pokaż też jako nieprzypisany** sprawia, że układ pozostaje widoczny na pasku górnym także jako osobny przycisk poza grupami.

#### Zwinięty przycisk grupy a rozwinięta ramka
* **Stan zwinięty**: Przycisk ma wysokość standardowego przycisku widoku i pokazuje nazwę grupy wielkimi literami (oraz nazwę aktywnego widoku pod spodem, jeśli należy on do tej grupy).
* **Stan rozwinięty**: Animowany kontener z nagłówkiem, ikoną pinezki, strzałką zwijania (`▾`) i przyciskami wszystkich przypisanych widoków.

#### Przypinanie pinezką i opcja „Domyślnie zwinięta” ({ICON:pin})
* **Przypięta pionowo (opcja wyłączona)**: Grupa pozostaje rozwinięta na stałe do ręcznego zwinięcia.
* **Domyślnie zwinięta (opcja włączona)**: Grupa zwija się automatycznie po kliknięciu poza jej obszar, opuszczeniu paska górnego, zwinięciu paska lub rozwinięciu innej grupy domyślnie zwiniętej.

#### Kolejność przeciąganiem i separatory nowej linii (`↵`)
* Przeciągaj kafelki w poziomie w sekcji **Kolejność na górnym pasku**, aby ułożyć kolejność widoków, grup i separatorów.
* Kliknij **Dodaj separator**, aby wstawić znacznik `↵ Nowa linia` (rozdziela wiersze, gdy sąsiadująca grupa jest rozwinięta).
* Wszystkie zmiany synchronizują się na żywo między oknem głównym i oknami pomocniczymi bez przerywania odtwarzania.

---

## 6. Panel Statystyk Systemowych (System Stats)

Wysuwany z lewej krawędzi ekranu Live View panel służy do monitorowania kondycji komputera oraz obciążenia generowanego przez aplikację:
* **Dwu-liniowe wykresy (Cały system vs KVision)**:
  * **CPU**: Całkowite zużycie procesora w systemie oraz osobna linia zużycia przez proces `kvision` i jego podprocesy.
  * **GPU / VRAM**: Obciążenie karty graficznej oraz zajęta pamięć VRAM (cały system vs KVision), wraz ze wskaźnikiem aktywnych slotów GPU. Obsługuje karty dedykowane (np. NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) oraz **zintegrowane układy graficzne** (Intel `i915`/`xe`, AMD APU oraz współdzielona pamięć GPU w Windows).
  * **RAM**: Zużycie pamięci operacyjnej przez proces `kvision` i powiązane procesy.
  * **SIEĆ (Network)**: Rzeczywista prędkość transferu ze wszystkich aktywnych odtwarzaczy na żywo, archiwum i procesów pobierania.
* **Wielowątkowość (Brak zacięć)**: Zbieranie statystyk odbywa się na osobnym wątku (`StatsWorker`), co zapobiega mikro-przycięciom wideo.
* **Funkcja Przypięcia**: Przycisk **„Nie chowaj”** (ikona pinezki) blokuje panel w stanie rozwiniętym.

---

## 7. Odtwarzacz Archiwum Nagrań (Playback Archive)

Dostępny po kliknięciu ikony odtwarzania przy danej kamerze lub rejestratorze. Pozwala na jednoczesne przeglądanie nagrań archiwalnych z wielu kamer Hikvision w pełnej synchronizacji czasowej.

### Oś Czasu (Timeline) i sterowanie:
* **Szybki start z konfigurowalnym cofnięciem**: Po otwarciu archiwum z widoku na żywo odtwarzacz automatycznie cofa się o czas ustawiony w *Ustawienia → Odtwarzanie* (`playbackOffsetSeconds`).
* **Domyślny zakres osi czasu**: Początkowy widoczny przedział godzin na osi czasu można skonfigurować w *Ustawienia → Odtwarzanie* (`playbackTimelineHours`).
* **Wstrzymywanie dużych siatek na żywo**: Opcja **Wstrzymuj podgląd na żywo na dużych siatkach przy otwartym archiwum** (`pauseLargeGridsOnArchive` wraz z progiem liczby kamer) pozwala odciążyć CPU/sieć podczas przeglądania nagrań.
* **Nawigacja**: Przeciągaj oś czasu w lewo lub w prawo lewym przyciskiem myszy; puszczona w ruchu sunie dalej i płynnie zwalnia (kliknięcie zatrzymuje ruch). Touchpad oraz `Shift` + kółko myszy przewijają oś poziomo, a zwykłe kółko płynnie skaluje (Zoom).
* **Podgląd obrazu podczas przeciągania**: Przeciągaj czerwoną linię, aby na żywo podejrzeć obraz z tego momentu na wszystkich otwartych kamerach (przytrzymanie przy krawędzi przesuwa oś automatycznie). Obejrzane klatki trafiają do pamięci podręcznej dla natychmiastowego powrotu; funkcję oraz szerokość podglądów (`160–1920 px`) i limit pamięci na kamerę (`8–1024 MB`) można zmienić w *Ustawienia → Odtwarzanie*. Uwaga: w rejestratorach NVR z dyskami mechanicznymi (HDD) płynność na niebuforowanych fragmentach może się różnić (zależy od czasu wyszukiwania dysku i klatek kluczowych); klatki z cache działają natychmiast.
* **Skróty szybkiego zoomu**: Przyciski **„1h”**, **„8h”**, **„24h”** oraz **ikona centrowania (celownik)**.
* **Nawigacja datami**: Przyciski **„<”**, **„>”**, **kalendarz**, **odświeżenie** (czyści cache i odpytuje rejestrator) oraz **dzisiejszy dzień**.
* **Prędkość i skoki VCR**: Prędkości **„1x”**, **„2x”**, **„4x”** oraz skoki wstecz/w przód o **15**, **45** i **60** sekund.
* **Paski Dostępności Nagrań i Auto-follow**: Kolorowe segmenty pod osią pokazują dostępne nagrania; wskaźnik odtwarzania (czerwona linia) jest stale monitorowany i automatycznie przesuwa widok osi po wyjściu poza zakres (blokowane podczas ręcznego przeciągania).

### Panel boczny kamer w oknie archiwum
Lista boczna prezentuje wszystkie aktywne (niewyłączone) kanały skonfigurowanych rejestratorów:
* **Dodawanie i przestawianie kamer (Drag & Drop i kliknięcie)**: Kliknij kanał na liście bocznej (albo ikonę **„+”**) lub przeciągnij go na dowolny slot odtwarzacza — bez przerywania pozostałych kamer. Możesz też przeciągać odtwarzacze między sobą na siatce, aby zamieniać je miejscami.
* **Menu podręczne kanałów**: Prawy przycisk myszy na slocie pozwala przełączać jakość (Main / Sub Stream) oraz zamknąć dany odtwarzacz.

---

## 8. Pobieranie Nagrań (Downloader)

Z poziomu okna Playback Archive możesz pobierać wybrane fragmenty nagrań bezpośrednio na dysk komputera do plików MP4:
1. Kliknij ikonę pobierania (strzałka w dół) przy wybranej kamerze.
2. Wybierz zakres czasu (początek i koniec nagrania).
3. Wybierz lokalizację zapisu pliku docelowego.
4. Kliknij **Pobierz**.

### Zaawansowane Funkcje Pobierania:
* **Sekwencyjne pobieranie części (1 GB)**: Program automatycznie dzieli długi zakres czasu na segmenty (ok. 1 GB na dysku rejestratora) i pobiera oraz konwertuje je po kolei (tymczasowe pliki `.pspart` remuxowane do `.mp4`).
* **Odszyfrowywanie w locie (Stream Encryption BETA)**: Dla rejestratorów z ustawionym kluczem `streamKey` program automatycznie odszyfrowuje nagrania i zapisuje gotowy plik `.mp4`.
* **Własny folder tymczasowy (`Default` / `Custom`)**: W *Ustawienia → Zapis* możesz wskazać osobny folder dla tymczasowych plików `.pspart` — przyspiesza to i porządkuje eksport np. na pendrive'y, dyski sieciowe NAS czy foldery synchronizowane w chmurze.
* **Wizualizacja postępu całkowitego**: Pasek postępu prezentuje postęp bieżącej części oraz łączny dla wszystkich segmentów.
* **Oczyszczanie nazw plików**: Nazwy pobieranych plików wideo (i stopklatek) są automatycznie oczyszczane z adresów IP rejestratorów (np. `4_Wejscie_glowne_2026-06-15.mp4`).

---

## 9. Zaawansowane Ustawienia i Personalizacja w Panelu Opcji

Panel boczny opcji podzielony jest na czytelne zakładki główne i podzakładki (*Szczegóły viewportu* oraz *Narzędzia układu i siatki* otwierają się kontekstowo z menu prawego przycisku myszy lub menu hamburgera):

### 1. Rejestratory (ikona serwera)
Pełny menedżer połączeń z rejestratorami Hikvision NVR/DVR, w tym porty SDK/HTTP/RTSP, klucz strumienia (`Stream key`), wyłączanie PTZ, przywracanie układu oraz lista kamer z kontrolą nieaktywnych kanałów (szczegóły w Sekcji 3).

### 2. Układy / Presety (ikona gwiazdki)
Zarządzanie zapisanymi siatkami kamer: tworzenie presetów, zmiana kolejności metodą **przeciągnij i upuść**, przełącznik widoczności na pasku górnym, wybór **koloru plakietki** oraz indywidualne nadpisanie **dekodowania wideo (`Domyślny` / `GPU` / `CPU`)** dla każdego układu.

#### 2a. Grupy układów (pod Układami)
Dwukolumnowy edytor z podglądem paska górnego na żywo: grupowanie widoków w zwijane ramki, tryb **Domyślnie zwinięta** / pinezka, separatory **Nowa linia** (`↵`), tryby *Ukryty / Tylko w grupie / Na pasku* oraz sortowanie przeciąganiem (szczegóły w Sekcji 5).

### 3. Ustawienia (ikona koła zębatego)
* **Ogólne**:
  * **Zezwalaj na uruchamianie wielu instancji aplikacji** (domyślnie tryb jednej instancji).
  * **Limit okien pomocniczych** (`0–3`).
  * **Pamiętaj położenie, monitory i otwarte okna po restarcie** (`rememberWindowPlacement`).
  * **Pamiętaj załadowany widok w oknach pomocniczych po restarcie** (`rememberAuxiliaryLayouts`).
  * **Przywróć domyślne położenie okien** — przenosi okno główne i wszystkie otwarte okna pomocnicze na główny monitor bez przerywania strumieni.
  * **Twórz pełne logi diagnostyczne** (`kvision_diagnostic.log`) — przełączane również na żywo (bez restartu) z poziomu WebUI.
  * **Automatyczne sprawdzanie aktualizacji** (co 12 godzin), **Wycisz pulsującą poświatę aktualizacji** oraz **Własny kanał aktualizacji** (`updateChannel`).
* **Stacja monitoringu (`Camera station`)**:
  * **Wyłącz usypianie komputera podczas pracy KVision** (domyślnie włączone).
  * **Wyłącz wygaszanie ekranu i wygaszacz podczas pracy KVision** (domyślnie włączone; na Linuksie automatycznie odnawia blokadę D-Bus, jeśli usługa wygaszacza lub powłoka pulpitu wystartuje później albo zostanie zrestartowana).
  * **Uruchamiaj KVision na pełnym ekranie po zalogowaniu** (Linux poza Flatpakiem przez autostart XDG oraz Windows przez rejestr `HKCU\...\Run`; domyślnie wyłączone).
* **Audio**:
  * **Wyłącz obsługę audio całkowicie**.
  * **Powiększenie kamery do pełnego ekranu nie wyłącza wyciszenia**.
* **Monitorowanie statusu rejestratorów (`NvrMonitoring`)**:
  * Niezależne przełączniki dla: stanu offline i błędów logowania, przeciążenia CPU (>85%), błędów sprzętowych, uszkodzeń dysków HDD, niesformatowanych dysków HDD oraz przepełnionych dysków HDD (bez nadpisywania).
* **Odtwarzanie**:
  * Domyślne cofnięcie czasu przy otwieraniu archiwum (`playbackOffsetSeconds`), domyślny zakres osi czasu (`playbackTimelineHours`) oraz wstrzymywanie dużych siatek na żywo przy otwartym archiwum (`pauseLargeGridsOnArchive` + próg liczby kamer).
* **Zapis**:
  * Domyślna ścieżka stopklatek, domyślna ścieżka nagrań oraz **folder tymczasowy pobierania (`Domyślny` / `Własny`)** dla plików `.pspart`.
* **Konfiguracja multimediów systemowych (FFmpeg)**:
  * Edycja globalnych opcji FFmpeg dla nowych kamer (zalecane: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) oraz przycisk **Zaktualizuj wszystkie kamery**.
  * > [!TIP]
  * > W starszych konfiguracjach zmień `-analyzeduration 0` na `-analyzeduration 100000` (0.1 s), aby kamery bez ścieżki audio nie czekały na 5-sekundowy timeout FFmpeg.
  * `-fflags nobuffer` zmniejsza opóźnienie kosztem większej wrażliwości na straty pakietów; `-flags low_delay` przyspiesza renderowanie, ale może powodować artefakty na strumieniach z B-frames.
  * Pole **„Nie uwzględniaj zmian w globalnych ustawieniach FFmpeg”** w ustawieniach pojedynczego viewportu wyłącza go z masowej aktualizacji.
* **Język**: Wybór języka interfejsu — domyślny systemowy oraz **22 dodatkowe języki** (łącznie 23 lokalizacje).

#### 3a. Interfejs użytkownika (pod Ustawieniami)
* **Ustawienia menu podręcznego (9 przełączników)**: Włącz menu podręczne prawego przycisku myszy, Zezwalaj na zamianę miejsc viewportów, Włącz „Usuń kamerę”, Włącz „Zmień nazwę”, Zezwalaj na zmianę ustawień viewportów, Włącz „Wybór strumienia”, Zezwalaj na zmianę proporcji okna (Video fit), Włącz łączenie i rozłączanie viewportów oraz Włącz „Dodaj kamerę”.
* **Dopasowanie obrazu (`Video fit`)**: Globalny tryb `Stretch` / `Fit` / `Fill` oraz przycisk **Resetuj viewporty**.
* **Nakładki viewportów**: Status kanału (lewy górny róg), informacja o kamerze (lewy dolny róg), **szczegóły dekodowania w plakietce**, ikony sterowania tylko po najechaniu, pola informacyjne tylko po najechaniu, **rozmiar czcionki plakietek viewportów (`viewportBadgeFontSize`)** oraz **przezroczystość tła paska akcji i głośności (`0%–100%`)**.
* **Pasek górny i zachowanie okna**: Domyślnie pokazuj pasek górny, **wysokość obszaru aktywacji najechaniem (px)**, **opóźnienie ukrywania (ms)**, **przezroczystość tła paska górnego (`0%–100%`)**, ukryj kursor w trybie pełnoekranowym oraz **wyłącz animację powiększania viewportu**.

#### 3b. Dekodowanie i jakość (pod Ustawieniami)
Wszystkie funkcje sprzętowe są **opcjonalne (opt-in)** — domyślnie KVision korzysta z dekodowania CPU:
* **Dekodowanie wideo (GPU / CPU)**:
  * Przełącznik globalny: `CPU` (domyślnie) lub `Auto (GPU)`.
  * Próg kamer dla trybu Auto (`maxGpuStreams`) oraz wspólny **limit równoczesnych slotów GPU (`1–64`, `maxGpuSlots`)** współdzielony między oknem głównym i pomocniczymi (zmiana w trakcie pracy płynnie rebalansuje aktywne kamery po 300 ms).
  * **Priorytet pełnego ekranu** oraz automatyczna **ochrona pamięci VRAM / RAM** (NVML, Linux DRM sysfs, Windows DXGI) z 30-sekundowym bezpiecznikiem sterownika i wyraźnym wskaźnikiem `VRAM limit`.
  * **Zezwalaj na dekodowanie GPU w oknach pomocniczych** oraz **Pokazuj szczegóły dekodowania w plakietce**.
  * Możliwość nadpisania trybu dla każdego układu osobno (*Domyślny / GPU / CPU*).
* **Profil wydajności (słabszy sprzęt)** (niezależny od CPU/GPU):
  * **Normal (Full)** — pełna natywna rozdzielczość, płynne skalowanie, brak limitu FPS (domyślny).
  * **Eco (Smooth)** — limit FPS w siatce (`5 / 8 / 10 / 12 / 15`), pomijanie B-frames, inteligentne skalowanie strumieni szerszych niż `960 px` do `640 px` (bez ruszania zwykłych sub-streamów) i wyłączone wygładzanie w siatce.
  * **Ultra-Eco (Keyframes)** — dekodowanie samych klatek kluczowych na siatkach powyżej 4 kamer.
  * Po wejściu w pełny ekran, tryb 1:1 lub szybki podgląd automatycznie przywracana jest pełna jakość i FPS.
* **Wstrzymaj dekodowanie i renderowanie wideo po zminimalizowaniu okna**: Niezależnie dla każdego okna (Windows, X11, Wayland/KWin) — utrzymuje połączenia RTSP przy niemal zerowym zużyciu CPU/GPU.
* **Globalny wybór strumienia kamer**: Jednym kliknięciem przełącza wszystkie kamery ustawione na *Auto* między `Auto`, `Main stream` i `Sub-stream` (kamery przypięte ręcznie zachowują swój wybór).

#### 3c. Zarządzanie zdalne — WebUI LAN (pod Ustawieniami)
Wbudowany panel zdalnego sterowania w przeglądarce dla sieci lokalnej (domyślnie **wyłączony**):
* **Protokół i zabezpieczenia**: Domyślnie **HTTPS (TLS 1.2+)** z automatycznie generowanym certyfikatem self-signed (lub własnymi plikami `.crt`/`.key`), uwierzytelnianie HTTP Digest, własna nazwa stacji roboczej oraz port (domyślnie `8787`).
* **Funkcje panelu WebUI**:
  * Sterowanie oknem głównym i każdym oknem pomocniczym (zmiana układu, pełny ekran, otwieranie/zamykanie okien pomocniczych, 3-sekundowe **Identyfikuj monitory**, przełączniki zapamiętywania położenia/widoków oraz reset położenia okien).
  * **Podgląd siatki na żywo (`Live Grid Preview`)**: obsługuje gęste siatki do `9×9` (81 kamer), migawki na żądanie z zachowaniem proporcji i trybu `Video fit` oraz przełącznik ukrywania plakietek.
  * Zdalna konfiguracja GPU/CPU, slotów, profili wydajności, rozmiaru czcionki plakietek, nakładek oraz menu kontekstowego.
  * Dwu-liniowe wykresy statystyk (CPU/GPU/VRAM/RAM/sieć).
  * Okno **Status NVR** (szczegóły błędów, wyciszanie alertów, *Sprawdź teraz*).
  * **Menedżer kopii zapasowych (`ConfigBackup`) oraz Eksport/Import**: automatyczne wykrywanie kopii z `backups/` oraz `KVision.conf.bak`, tworzenie nowych kopii (`0600`), lokalne przywracanie i import z **obowiązkową kopią bezpieczeństwa** i **podwójnym potwierdzeniem**. Pobieranie kopii/konfiguracji jest dozwolone wyłącznie przez **HTTPS** i oferuje tryb **bez haseł** (redakcja haseł WebUI, NVR, `streamKey` i danych z URL RTSP) lub **pełny** (po ostrzeżeniu).
  * Dynamiczne włączanie/wyłączanie **logów diagnostycznych** i pobieranie `kvision_diagnostic.log`, podgląd **dziennika audytu** (tylko do odczytu), sprawdzanie aktualizacji i zdalny restart.
* **Kontrola dostępu IP (tylko desktop/CLI, domyślnie blokuj wszystko)**: Domyślnie dozwolone są wyłącznie sieci prywatne LAN (RFC 1918) i localhost. Obsługuje pojedyncze IP, CIDR i zakresy IPv4 (lista blokowanych zawsze wygrywa), live tester IP, ostrzeżenia dla adresów publicznych/wildcard oraz listę ostatnio zablokowanych adresów z przyciskiem *+ Zezwól*.
* **30-dniowy dziennik audytu (`remote_audit.jsonl`)**: Trwały rejestr logowań, blokad, operacji serwera i akcji z WebUI z filtrami (*Wszystkie / Logowania / Akcje / Zablokowane*) i wyszukiwaniem. Retencja (domyślnie `30` dni, zakres `1–3650`) jest celowo konfigurowalna wyłącznie w `KVision.conf` lub przez CLI.

### 4. Import / Eksport (ikona kopii zapasowej)
Pozwala przenosić całą konfigurację (`KVision.conf` / `KVision.ini`) pomiędzy systemami Linux i Windows, z automatycznym czyszczeniem niekompatybilnych ścieżek folderów i certyfikatów TLS, kopią bezpieczeństwa przed importem oraz podglądem ścieżki aktywnego pliku konfiguracyjnego.

### 5. Lista zmian / Changelog (ikona dokumentu z zegarem)
Interaktywny rejestr historii wydań, nowych funkcji i poprawek błędów.

### 6. O programie / About (ikona informacji)
Wersja aplikacji, informacje o autorze i projekcie bazowym `cctv-viewer`, linki do repozytorium GitHub i wsparcia oraz odnośniki do przydatnych skryptów w katalogu `tools/`.

---

## 10. Skróty Klawiszowe i Sterowanie Myszami

### Skróty klawiszowe:
| Klawisz / Kombinacja | Działanie |
|---|---|
| **F** / **F11** | Włączenie / wyłączenie trybu pełnoekranowego (Full Screen). |
| **M** | Wyciszenie / odciszenie dźwięku (działa dla aktywnej kamery posiadającej audio). |
| **Spacja** | Start / Pauza odtwarzania w oknie Playback Archive. |
| **Alt + 1** do **Alt + 9** | Szybkie przełączenie na dany preset/układ o indeksie od 1 do 9. |
| **Alt + Strzałka w lewo** | Szybkie przełączenie na poprzedni preset/układ w kolekcji. |
| **Alt + Strzałka w prawo** | Szybkie przełączenie na kolejny preset/układ w kolekcji. |
| **Strzałki (Góra/Dół/Lewo/Prawo)** | Nawigacja i przenoszenie aktywnego zaznaczenia (focusa) pomiędzy kafelkami kamer (viewportami). |
| **Shift + Strzałki** | Zaznaczanie wielu sąsiadujących kafelków kamer jednocześnie (używane m.in. do scalania komórek). |
| **Ctrl + F** / **Ctrl + S** | Otwarcie / zamknięcie wyszukiwarki kamer. |
| **Ctrl + N** | Otwarcie nowego, niezależnego okna pomocniczego (Auxiliary Window). |
| **Ctrl + Q** | Zamykanie programu z oknem potwierdzenia. |
| **F2** | Edycja niestandardowego podziału siatki w oknie *Narzędzia układu i siatki*. |
| **+** / **-** | Zbliżenie / Oddalenie (kamery Hikvision obsługujące PTZ). |
| **Klawisze strzałek** (pełny ekran / układ 1x1 / otwarty panel PTZ) | Obrót/pochylenie (pan/tilt) kamer Hikvision obsługujących PTZ przy przytrzymaniu; zwolnij, aby zatrzymać. |
| **Shift** (podczas zaznaczania) | Wymusza proporcje zaznaczenia 16:9 podczas interaktywnego przybliżania (lupy). |
| **Esc** | Wyjście z trybu pełnoekranowego / zamknięcie aktywnych dialogów, panelu PTZ oraz okien *Opcje/Ustawienia*, *Kamery rejestratora* i *Narzędzia układu i siatki*. |

### Interakcja myszą:
* **Lewy przycisk myszy**:
  * **Dwukrotne kliknięcie (Double-Click)** na kafelek kamery w siatce powiększa go na pełny ekran. Kolejne dwukrotne kliknięcie przywraca widok siatki.
  * Przeciąganie osi czasu w oknie Playback w celu płynnej nawigacji.
* **Środkowy przycisk myszy (kliknięcie i przeciągnięcie kółka)**:
  * Przeciągaj, aby przesuwać i kadrować cyfrowo powiększony obraz (Pan Zoom) wewnątrz viewportu (działa na żywo, w archiwum i w mini-odtwarzaczu).
* **Prawy przycisk myszy (Context Menu)**:
  * Otwiera podręczne menu ustawień dla wybranego kafelka (usuwanie, zmiana nazwy, dodawanie kamery, zmiana strumienia Main/Sub, proporcje obrazu, łączenie/rozłączanie, indywidualne parametry).
* **Kółko myszy (Scroll Wheel)**:
  * Regulacja skali (Zoom) osi czasu w oknie odtwarzacza archiwum.

---

## 11. Wykonywanie Zrzutów Ekranu (Stopklatek) i Konfiguracja Ścieżek

Aplikacja umożliwia szybkie wykonywanie wysokiej jakości stopklatek z dowolnego kafelka kamery w trybie podglądu na żywo oraz odtwarzania archiwum.

### Wykonywanie Stopklatek:
1. W prawym dolnym rogu każdego kafelka kamery znajduje się ikona aparatu (szczegółowo opisana w Sekcji 4).
2. Kliknięcie ikony aparatu zapisuje zrzut ekranu jako obraz JPEG (jakość 98 — praktycznie bezstratna).
3. Pomyślne wykonanie zrzutu jest potwierdzane podświetleniem ikony aparatu na kolor pomarańczowy (`#ff7a00`) przez 1 sekundę.
4. **Pełna rozdzielczość**: W trybie odtwarzania archiwum stopklatki są zapisywane w pełnej, natywnej rozdzielczości strumienia z pamięci podręcznej dekodera, bez względu na wielkość kafelka i skalowanie okna.

### Konfiguracja Ścieżek Zapisu:
1. Przejdź do zakładki **Ustawienia** (ikona koła zębatego w panelu bocznym).
2. W sekcji **Zapis** znajdziesz pola tekstowe umożliwiające konfigurację domyślnych ścieżek:
   * **Domyślna ścieżka stopklatek**: Miejsce zapisu zrzutów (domyślnie systemowy folder Obrazy, np. `~/Obrazy/CCTV`).
   * **Domyślna ścieżka nagrań**: Miejsce zapisu pobieranych wideo (domyślnie systemowy folder Wideo, np. `~/Wideo/CCTV`).
   * **Folder tymczasowy pobierania (`Default` / `Custom`)**: Lokalizacja dla tymczasowych plików `.pspart` podczas eksportu nagrań.
3. Kliknięcie przycisku `...` obok pola tekstowego otwiera natywne okno wyboru folderu systemu operacyjnego.
4. **Działanie przycisku przeglądania**: Okno otwiera się w katalogu wpisanym w polu tekstowym (jeśli istnieje), a w przeciwnym razie w katalogu domowym użytkownika.

### Ustawienia Interfejsu Użytkownika (UI):
1. Przejdź do podzakładki **Ustawienia → Interfejs użytkownika**.
2. Możesz dostosować widoczność i styl elementów nakładanych na kafelki kamer:
   * **Pokazuj status kanału w lewym górnym rogu viewportu** (domyślnie włączony).
   * **Pokazuj informację o kamerze w dolnym lewym rogu viewportu** (domyślnie włączony).
   * **Pokazuj szczegóły dekodowania w plakietce** (domyślnie wyłączony) — wyświetla sterownik GPU/CPU i szacowane użycie VRAM.
   * **Pokazuj ikony sterowania tylko po najechaniu kursorem** (domyślnie włączony).
   * **Pokazuj pola informacyjne tylko po najechaniu kursorem** (domyślnie wyłączony).
   * **Rozmiar czcionki plakietek** oraz **Przezroczystość tła pasków akcji/głośności** (`0%–100%`).

---

## 12. Zdalne Sterowanie WebUI i Sprawdzanie Wersji z Konsoli / SSH (CLI)

KVision posiada tryb konsolowy (headless CLI), który działa **bez pulpitu (`DISPLAY` / Wayland)** — idealny do konfiguracji stanowiska kamer przez SSH. Polecenia łączą się z działającą instancją aplikacji po lokalnym sockecie IPC ograniczonym do właściciela procesu (`kvision-ctl-<hash>`). Na Linuxie biblioteka `libPlayCtrl.so` jest ładowana leniwie, dzięki czemu wyjście w terminalu i `--json` są całkowicie czyste (bez komunikatów `XOpenDisplay`).

### Podstawowe polecenia

```bash
# Sprawdzenie wersji binarki oraz wersji aktualnie działającej instancji (PID, uptime)
kvision version
kvision version --running          # wypisuje tylko wersję działającego procesu (exit 1 gdy nie działa)
kvision version --running --json

# Pełny status działającej instancji, nazwa stacji, ścieżka konfiguracji i adresy WebUI
kvision status
kvision status --json

# Podgląd stanu WebUI (na żywo lub zapisanego pliku KVision.conf gdy aplikacja jest wyłączona)
kvision remote status
kvision remote status --json

# Interaktywny kreator konfiguracji w terminalu (ukryte wpisywanie hasła)
kvision remote setup

# Włączenie i konfiguracja WebUI jedną komendą (bezpieczne przekazanie hasła przez stdin)
printf 'SilneHaslo123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Portiernia" --password-stdin

# Zmiana reguł dostępu IP lub wygenerowanie nowego certyfikatu TLS na żywo
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Natychmiastowe wyłączenie WebUI (kanał CLI/IPC zostaje dalej aktywny)
kvision remote disable
```

### Najważniejsze flagi

* `-c, --config <ścieżka>` — wskazanie własnego pliku `KVision.conf` / `KVision.ini`.
* `--demo` — skierowanie polecenia do izolowanej instancji `--demo`.
* `--json` — wyjście w formacie JSON (gotowe pod `jq`).
* `--require-running` — zwróć błąd, jeśli żadna pasująca instancja KVision aktualnie nie działa.
* `-u, --user <login>` — nazwa użytkownika HTTP Digest.
* `--password-prompt` / `--password-stdin` — bezpieczne podanie hasła bez zostawiania go w historii powłoki i `ps` (min. 8 znaków).
* `-p, --port <1024-65535>` — port nasłuchu WebUI (domyślnie `8787`).
* `--https` / `--http` — szyfrowanie TLS 1.2+ (domyślnie) lub zwykłe HTTP.
* `--cert <ścieżka>` / `--key <ścieżka>` / `--regen-cert` — własny certyfikat/klucz PEM albo wygenerowanie nowego certyfikatu self-signed.
* `--station-name <nazwa>` — własna nazwa stacji roboczej w nagłówku panelu webowego.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — zezwalanie na sieci lokalne LAN (RFC 1918) oraz localhost.
* `--allow-ip <reguły>` / `--block-ip <reguły>` — listy IP/CIDR/zakresów IPv4 (lista blokowanych ma zawsze wyższy priorytet).
* `--audit-retention <dni>` — czas przechowywania logów audytu (`1–3650` dni).

### Tryb offline i bezpieczeństwo

* **Gdy KVision nie działa**, polecenia `kvision remote enable|config|disable` walidują ustawienia i zapisują je bezpośrednio do `KVision.conf` (wraz z poprawnym `passwordHash`) — wejdą w życie przy następnym uruchomieniu. W skryptach możesz dodać `--require-running`, aby wymagać działającego procesu.
* **Gdy KVision działa**, zmiany są stosowane natychmiast i od razu synchronizują się z otwartą zakładką *Ustawienia → Zarządzanie zdalne*.
* **Uprawnienia użytkownika**: socket IPC jest dostępny wyłącznie dla użytkownika systemu, na którym działa KVision. Jeśli logujesz się przez SSH jako `root`, wywołaj komendę przez `sudo -u <użytkownik> kvision remote ...`.
* Działa tak samo dla paczek systemowych i pliku `.AppImage` (jeśli `.AppImage` nie jest w `$PATH`, podaj jego pełną ścieżkę).
