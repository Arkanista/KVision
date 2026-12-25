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
* {ICON:archive} **Archiwum**: Otwiera odtwarzacz archiwum nagrań (Playback Window).
* {ICON:instructions} **Instrukcja**: Wyświetla to okno z dokumentacją i pomocą techniczną.
* {ICON:stats} **Statystyki**: Włącza/wyłącza lewy panel monitorujący zasoby systemowe (CPU, RAM, GPU, Sieć).
* {ICON:lock} **Blokada Siatki**: Blokuje edycję i przypadkową zmianę układu siatki kamer.
* {ICON:hamburger} **Więcej Opcji**: Otwiera zaawansowane narzędzia asymetrycznego scalania i geometrii siatki.

### Nakładki Viewportów (Kamery)
* {ICON:snapshot} **Stopklatka**: Wykonuje bezstratny zrzut obrazu w pełnej rozdzielczości do pliku JPEG.
* {ICON:play} **Archiwum Kamery**: Przechodzi do odtwarzania archiwum tej kamery (offset -15 minut wstecz).
* {ICON:quick_play} **Szybki podgląd wstecz (Mini-odtwarzacz)**: Uruchamia odtwarzanie nagrań z ostatnich 30 minut bezpośrednio wewnątrz danego kafelka kamery, umożliwiając szybki przegląd niedawnych zdarzeń bez opuszczania widoku na żywo i bez otwierania pełnego okna archiwum.
* {ICON:grid_1x1} **Tryb 1:1**: Wyświetla wideo w jego oryginalnej, natywnej rozdzielczości (bez rozciągania).
* {ICON:zoom_in} **Powiększenie**: Włącza interaktywne zbliżenie wybranego prostokątem fragmentu wideo. Przytrzymanie klawisza `Shift` w trakcie zaznaczania wymusza proporcje 16:9. Przytrzymanie i przeciągnięcie wciśniętego kółka myszy pozwala na swobodne przesuwanie powiększonego obrazu (Pan Zoom).
* {ICON:zoom_out} **Reset Zoomu**: Wyłącza zbliżenie cyfrowe i przywraca oryginalny kadr kamery.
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

### Instalacja pakietu Arch Linux (Pacman)
Aby zainstalować program z przygotowanej paczki binarnej, przejdź do katalogu `packaging/arch/` i wykonaj:
```bash
sudo pacman -U kvision-2.8.5-1-x86_64.pkg.tar.zst
```
Pakiet automatycznie zainstaluje program, plik aktywacyjny `.desktop` oraz wymagane biblioteki Hikvision SDK w systemowej ścieżce `/usr/lib/kvision`.

> **Uwaga (FFmpeg 9):** Paczka jest w pełni kompatybilna z bibliotekami FFmpeg 9 (`libavutil.so.61`) oraz nowoczesnymi środowiskami Arch Linux / CachyOS.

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

### Instalacja na Ubuntu / Debian (oraz pochodnych)

#### Opcja A: Szybki skrypt instalacyjny (Zalecane)
Możesz skompilować i zainstalować KVision ze wszystkimi zależnościami jednym poleceniem przy użyciu dołączonego skryptu:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opcja B: Ręczna instalacja krok po kroku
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

### Uruchamianie
Program można uruchomić z menu systemowego lub wpisując w terminalu:
```bash
kvision
```

### 🔧 Rozwiązywanie problemów: Podgląd na żywo i strumienie wideo (Ubuntu / Debian)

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
   * W KVision otwórz **Ustawienia NVR** (ikona zębatki na pasku bocznym) i przejdź do edycji rejestratora.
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
   * **Port**: Port sieciowy SDK (domyślnie `8000`).
   * **Użytkownik**: Nazwa użytkownika (np. `admin`).
   * **Hasło**: Hasło dostępowe do rejestratora.
3. Kliknij **Połącz** (lub **Zapisz**).
4. Po pomyślnym połączeniu aplikacja automatycznie wykryje wszystkie aktywne kamery (kanały) podłączone do NVR/DVR i doda je do listy.
5. Kliknięcie przycisku **Generuj siatkę** automatycznie utworzy gotowy układ (preset) zawierający wszystkie działające kamery z danego NVR w optymalnym układzie siatki.
6. **Wyświetlanie list kamer (NvrCamerasWindow)**: Kliknięcie przycisku z ikoną monitora komputerowego na kafelku danego rejestratora otwiera dedykowane okno z kafelkową listą wykrytych kamer.
7. **Generowanie miniatur (Generate thumbnails)**: W oknie kamer rejestratora dostępny jest przycisk *„Generate thumbnails”* (Generuj miniatury). Po jego kliknięciu program pobiera w tle pojedyncze klatki ze strumieni pomocniczych (Sub Stream) z rejestratora i ustawia je jako miniatury tła kafelków kamer, co pozwala na szybką orientację wizualną bez uruchamiania pełnego odtwarzania.
8. **Przypisywanie kamer do podglądu (Drag & Drop oraz Kliknij i Przypisz)**: Możesz chwycić dowolny kafelek kamery z okna listy kamer rejestratora (albo wiersz w **Wyszukiwarce kamer**) i przeciągnąć go bezpośrednio na wybrany viewport w oknie podglądu na żywo. Tradycyjnie możesz też najpierw kliknąć lewym przyciskiem myszy wybrany viewport w siatce głównej, aby go zaznaczyć, a następnie kliknąć zielony przycisk **„+” (Przypisz do aktywnego podglądu)** na wybranej kamerze — strumień natychmiast załaduje się we wskazanym slocie.
9. **Statusy zalogowania SDK (Wskaźnik kropki)**: Obok nazwy każdego rejestratora na liście znajduje się kolorowa kropka statusu:
   * **Zielona (LOGGED IN)**: Oznacza aktywne połączenie sesyjne SDK Hikvision (wymagane do operacji PTZ, obsługi archiwum i pobierania).
   * **Czerwona (NOT LOGGED IN)**: Brak aktywnego połączenia sesyjnego SDK (np. przed pierwszym żądaniem lub po wylogowaniu). Warto pamiętać, że strumienie na żywo (RTSP) działają niezależnie od statusu sesji SDK.
10. **Lokalna zmiana nazw kamer**: Na kafelku kamery na liście kamer rejestratora NVR kliknij ikonę **Edycji** (ołówka). Otworzy to okno dialogowe, w którym możesz wpisać nową nazwę dla danej kamery. Zmiana ta jest zapisywana lokalnie w programie i natychmiast aktualizuje nazwę na kafelku, na żywo w odtwarzaczach oraz na osi czasu odtwarzacza archiwalnego, bez modyfikacji fizycznych ustawień na urządzeniu NVR. W dowolnej chwili nazwę można przywrócić do domyślnej, klikając przycisk „Resetuj”.
11. **Usuwanie rejestratora z listy**: Na liście skonfigurowanych rejestratorów obok każdego urządzenia znajduje się czerwona ikona kosza. Kliknięcie jej uruchamia dwuetapową procedurę bezpieczeństwa mającą zapobiec przypadkowemu usunięciu:
    * **Krok 1 (Potwierdzenie usunięcia)**: Wyświetla się okno dialogowe *„Confirm NVR Deletion”* z zapytaniem, czy na pewno chcesz usunąć rejestrator.
    * **Krok 2 (Ostrzeżenie)**: Wyświetla się drugie okno ostrzegawcze *„Warning!”* z pytaniem, czy jesteś w pełni świadomy konsekwencji usunięcia.
    * **Skutek usunięcia**: Po zatwierdzeniu drugiego dialogu program wylogowuje się z danego rejestratora w tle, usuwa jego dane z konfiguracji aplikacji, a także **automatycznie czyści kolekcję presetów**, usuwając z niej wszystkie siatki wideo wygenerowane dynamicznie dla tego urządzenia.

---

## 4. Podgląd na Żywo (Live View) i Nakładki Viewportów

Okno główne programu odpowiada za wyświetlanie obrazu na żywo:
* **Siatka kamer**: Wyświetla jednocześnie strumienie RTSP lub bezpośrednio z SDK Hikvision.
* **Wybór jakości strumienia**: Klikając prawym przyciskiem myszy na dany kafelek kamery, możesz wybrać strumień główny (**Main Stream**) o najwyższej rozdzielczości lub pomocniczy (**Sub Stream**) w celu zmniejszenia obciążenia sieci i karty graficznej.
* **Szybkie przełączanie pełnego ekranu (Double-Click)**: Dwukrotne kliknięcie lewym przyciskiem myszy na dowolny kafelek kamery w siatce natychmiast maksymalizuje go na cały obszar wyświetlania (pełny ekran pojedynczego kafelka). Ponowne dwukrotne kliknięcie przywraca poprzednią siatkę wielu kamer.
* **Auto-ukrywanie paska górnego**: Pasek górny (topToolBar) może automatycznie zwijać się do górnej krawędzi ekranu po zjechaniu z niego kursorem myszy (opcja konfigurowalna w zakładce Ustawienia -> *„Automatycznie zwijaj pasek górny”* lub bezpośrednio za pomocą przycisku pinezki na pasku górnym).
* **Obsługa wielu monitorów i okien pomocniczych**: Aplikacja pozwala na otwieranie niezależnych, dodatkowych okien pomocniczych (tzw. Auxiliary Windows), co ułatwia jednoczesny podgląd różnych siatek kamer na wielu monitorach lub ekranach. Aby otworzyć nowe okno pomocnicze, użyj skrótu klawiszowego `Ctrl+N` lub kliknij przycisk **„NOWE OKNO”** na pasku narzędzi u góry ekranu. Każde z okien może mieć własny rozmiar siatki oraz wybrany układ presetów. W celu zapewnienia maksymalnej stabilności na konfiguracjach wielomonitorowych, wszystkie okna uruchamiają się rygorystycznie wycentrowane na głównym ekranie w rozmiarze stanowiącym 90% jego rozdzielczości.

### Przyciski Sterujące na Kafelkach (Viewportach)
W prawym dolnym rogu każdego kafelka kamery po najechaniu na niego kursorem myszy (zależnie od ustawień interfejsu) wyświetla się nakładkowy panel zawierający do sześciu funkcjonalnych ikon sterowania:
1. **Ikona Aparatu (Stopklatka)**: Umożliwia wykonanie zrzutu ekranu z kamery. Zrzut jest zapisywany w pełnej, natywnej rozdzielczości strumienia bezpośrednio z dekodera, bez strat wynikających z aktualnego rozmiaru okna lub skalowania na ekranie. Pomyślne zapisanie stopklatki potwierdzane jest rozbłyskiem ikony aparatu na kolor pomarańczowy (`#ff7a00`) przez dokładnie 1 sekundę.
2. **Ikona Play (Archiwum)**: Służy do szybkiego przejścia do odtwarzacza archiwalnego. Po kliknięciu automatycznie uruchamia okno osi czasu `PlaybackWindow` dla tej konkretnej kamery, rozpoczynając odtwarzanie **dokładnie 15 minut przed aktualnym czasem systemowym** (wygodny offset wsteczny).
3. **Ikona Zakręconej Strzałki (Szybki podgląd wstecz / Mini-odtwarzacz)**: Uruchamia błyskawiczne odtwarzanie nagrań archiwalnych z ostatnich 30 minut bezpośrednio wewnątrz kafelka danej kamery, bez konieczności opuszczania widoku na żywo i otwierania pełnego okna archiwum.
   * **Panel Sterowania**: Po aktywacji u dołu kafelka pojawia się wysuwany mini-panel kontrolny zawierający:
     * **Odtwarzaj/Pauza**: Wstrzymuje lub wznawia odtwarzanie nagrania.
     * **Wskaźnik Czasu i Przesunięcia**: Pokazuje aktualny czas odtwarzania oraz jego wiek względny wobec czasu rzeczywistego (np. `-12:34` oznacza nagranie sprzed 12 minut i 34 sekund).
     * **Interaktywny Suwak Osi Czasu**: Umożliwia klikanie i przeciąganie w celu przewinięcia nagrania w dowolne miejsce 30-minutowego bufora. Dostępne fragmenty nagrań są wyróżnione turkusowymi paskami tła, a czerwona kreska wskazuje aktualną pozycję.
     * **Prędkość Odtwarzania**: Przełącza mnożnik prędkości (`1x`, `2x`, `4x`) w celu szybkiego przeglądania materiału.
     * **Zamknij (✕)**: Wyłącza szybki podgląd i natychmiast przywraca widok kamery na żywo.
   * **Obsługa Zoomu i Przesuwania**: Wewnątrz mini-odtwarzacza w pełni działa interaktywne powiększanie lupą oraz przesuwanie powiększonego obrazu środkowym przyciskiem myszy (Pan Zoom).
4. **Ikona 1:1 (Skalowanie natywne)**: Przełącza tryb wyświetlania wideo piksel-w-piksel. Po włączeniu obraz nie jest rozciągany do granic kafelka, lecz wyświetlany w swojej oryginalnej, niezniekształconej rozdzielczości na środku obszaru viewportu. Gdy tryb jest aktywny, tło przycisku i napis podświetlają się na jaskrawy kolor jasnoturkusowy.
5. **Ikona Lupy (Interaktywne Powiększenie)**: Pozwala na przybliżenie wybranego regionu wideo:
   * **Aktywacja**: Kliknięcie ikony przełącza przycisk w stan aktywny (podświetlenie na turkusowo). Kursor zmienia kształt, a tooltip instruuje: *“Kliknij i przeciągnij po obrazie kamery, aby przybliżyć”*.
   * **Działanie**: Użytkownik zaznacza lewym przyciskiem myszy prostokątny obszar na obrazie. Viewport automatycznie kadruje i powiększa wybrany fragment tak, by wypełnił cały kafelek.
     * **Proporcjonalny zoom**: Przytrzymanie klawisza **Shift** w trakcie rysowania prostokąta powiększenia wymusza zablokowanie proporcji zaznaczenia do formatu 16:9, ściśle ograniczonego do obszaru kafelka.
     * **Przesuwanie powiększonego obrazu (Pan Zoom)**: Po przybliżeniu obrazu możesz przytrzymać **środkowy przycisk myszy (kółko przewijania)** i przeciągać kursor, aby swobodnie przesuwać powiększony widok w polu widzenia kamery. Funkcja ta działa w trybie podglądu na żywo, archiwum Playback oraz w mini-odtwarzaczu.
   * **Reset**: Gdy obraz jest przybliżony, ikona lupy zmienia swój wygląd (czerwona obwódka i minus w środku). Kliknięcie jej natychmiast resetuje przybliżenie i przywraca pełen kadr kamery.
6. **Ikona z czterema strzałkami (Sterowanie PTZ)**: Wyświetlana tylko na kanałach obsługujących PTZ (wykrywane automatycznie przez ISAPI `PTZCtrlProxy` / `PTZCtrl`; jeśli nie można ustalić możliwości kanału, ikona pozostaje widoczna). Można ją również wyłączyć dla wybranego rejestratora w **Ustawieniach rejestratorów** lub dla pojedynczej kamery w oknie **Kamery rejestratora** (przydatne dla rejestratorów analogowych DVR ze stałymi kamerami). Kliknięcie włącza lub ukrywa ekranowy panel PTZ po lewej stronie kafelka:
   * **Przyciski kierunkowe**: Naciśnij i przytrzymaj dowolną z ośmiu strzałek (góra, dół, lewo, prawo oraz skosy), aby obracać/pochylać kamerę; ruch zatrzymuje się natychmiast po puszczeniu przycisku.
   * **Prędkość (środek)**: Wyświetla prędkość PTZ (`1–7`, domyślnie `4`). Kliknięcie lewym przyciskiem myszy zwiększa prędkość, a prawym zmniejsza.
   * **+ / −**: Przybliżanie / oddalanie optyczne podczas przytrzymania przycisku.
   * **Przesuwanie panelu**: Przeciągnij uchwyt w lewym górnym narożniku panelu PTZ, aby ustawić go w dowolnym miejscu kafelka (dwukrotne kliknięcie uchwytu przywraca domyślną pozycję).
   * **Klawiatura**: Na pełnym ekranie, w układzie 1x1 lub przy otwartym panelu PTZ klawisze strzałek obracają i pochylają kamerę podczas przytrzymania (`Esc` zamyka panel PTZ w widoku siatki). Ruch zatrzymuje się również automatycznie po wyjściu z pełnego ekranu, zmianie kamery lub utracie fokusu.

---

## 5. Układy Ekranu, Presety oraz Pasek Narzędziowy

Układy pozwalają organizować rozmieszczenie kamer na ekranie. Z poziomu zakładki **Układy** (ikona gwiazdki) możesz:
* **Tworzyć nowe presety**: Dodaj własny układ o dowolnej konfiguracji kolumn i wierszy (np. 2x2, 3x3, 4x4).
* **Przypisywać i zamieniać kamery**: Chwyć kamerę z listy kamer rejestratora lub wyszukiwarki i upuść ją bezpośrednio na wybranym viewporcie w siatce głównej (albo zaznacz viewport i kliknij zielony przycisk **„+”**). Aby zamienić dwie kamery miejscami w widoku na żywo, chwyć kafelek i przeciągnij go bezpośrednio na inny slot na siatce — kursor zmieni się w chwytającą dłoń, a docelowe pole podświetli się przed upuszczeniem. Nadal dostępna jest też opcja **„Zamień miejscami”** w menu kontekstowym pod prawym przyciskiem myszy.

### Przyciski Paska Górnego (Top Tool Bar)
Pasek górny zawiera kompletny zestaw kontrolek nawigacyjnych i funkcyjnych aplikacji:
1. **Zamknięcie Okna (Czerwony przycisk ✕)**: Zamyka aktywne okno. W celu zapobieżenia przypadkowym kliknięciom przechwytuje zdarzenie zamknięcia i wyświetla okno dialogowe z prośbą o potwierdzenie wyjścia z programu.
2. **Pinezka (Pin Bar)**: Kontroluje mechanizm automatycznego zwijania paska górnego. Gdy pinezka jest ustawiona pionowo (stan przypięty), pasek górny jest stale zablokowany w pozycji wysuniętej. Gdy pinezka jest obrócona o -45 stopni (stan odpięty), pasek automatycznie wsuwa się pod górną krawędź ekranu po opuszczeniu go przez kursor myszy.
3. **Pełen Ekran (Zielona ikona strzałek)**: Służy do błyskawicznego przełączania aktywnego okna w tryb pełnoekranowy i z powrotem. W trybie pełnoekranowym strzałki są skierowane do wewnątrz (zwężenie), a w okienkowym na zewnątrz (rozszerzenie).
4. **Minimalizuj (Błękitna ikona minimalizacji)**: Minimalizuje okno programu na pasek zadań systemu operacyjnego. Po przywróceniu okno powraca dokładnie do swojego poprzedniego stanu (np. zmaksymalizowanego lub pełnoekranowego).
5. **⚙️ OPCJE**: Otwiera wysuwane z lewej krawędzi okno ustawień, rejestratorów, presetów i dziennika zmian. Jeżeli panel boczny jest już otwarty, przycisk zamyka go.
6. **📺 NOWE OKNO**: Otwiera nowe, niezależne i w pełni konfigurowalne okno pomocnicze (`Auxiliary Window`), idealne do rozciągnięcia podglądu kamer na konfiguracjach wielomonitorowych.
7. **ARCHIVE**: Otwiera pusty odtwarzacz archiwum nagrań (`PlaybackWindow`) z aktywną osią czasu i kalendarzem, umożliwiając ręczny wybór kanałów i kamer z poziomu listy bocznej.
8. **INSTRUKCJA**: Uruchamia to okno pomocy technicznej zawierające pełną dokumentację użytkownika w języku polskim lub angielskim (zależnie od wybranej lokalizacji).
9. **Przełącznik 📊 STATYSTYKI**: Suwak włączający/wyłączający wysuwany z lewej krawędzi ekranu panel monitoringu zużycia zasobów komputera.
10. **Przełącznik Blokady Siatki (Kłódeczka)**: Przełącznik, który po włączeniu (podświetlenie suwaka na jaskrawy pomarańczowy kolor) blokuje możliwość klikania i zmieniania rozmiaru siatki podglądu za pomocą sąsiednich przycisków siatki, zabezpieczając aktywny układ przed przypadkowym zniekształceniem.
11. **Przycisk Rozmiarów Siatki (od 1x1 do 9x9)**: Zestaw dziewięciu przycisków umożliwiających błyskawiczne zdefiniowanie liczby kolumn i wierszy siatki (od pojedynczej kamery 1x1, aż do jednoczesnego wyświetlania 81 kamer w układzie 9x9). Aktywny rozmiar podświetla się na pomarańczowo.
12. **Więcej Opcji (Hamburger Menu z trzema kreskami)**: Przycisk otwierający wyskakujące okienko `Layout & Grid Tools` (Narzędzia Układu i Siatki), umożliwiające zaawansowaną parametryzację siatki (szczegółowy opis poniżej).
13. **Przyciski Presetów/Widoków**: Dynamicznie renderowane przyciski na prawym skraju paska górnego, odzwierciedlające zdefiniowane i włączone w opcjach presety układów kamer (np. *📹 Rejestrator*, *Widok 1*, itp.). Kliknięcie przycisku natychmiast przełącza siatkę na przypisany preset. Aktywny widok podświetla się na jaskrawy turkusowy kolor.

### Zaawansowana parametryzacja siatki i proporcji (Layout & Grid Tools)
Po otwarciu panelu hamburgera (Więcej opcji) pojawia się dedykowany przybornik narzędziowy. Aby aktywować jego funkcje:
1. **Odblokowanie panelu (Unlock tools pane)**: Należy zaznaczyć przełącznik na samej górze panelu. Zabezpiecza to przed przypadkową zmianą zaawansowanych parametrów układu ekranu.
2. **Niestandardowy podział siatki (Window Division - F2 / Przytrzymanie)**: Panel wyświetla przyciski siatki od 1x1 do 9x9. Cechą unikalną tego okna jest możliwość **edytowania domyślnych rozmiarów podziału**. Jeśli klikniesz i przytrzymasz dany przycisk lewym klawiszem myszy (oraz zaznaczysz go i naciśniesz klawisz **F2**), otworzy się pole tekstowe. Możesz w nim wpisać własny, asymetryczny lub niestandardowy podział (np. `2x3`, `1x4` itp.) i zatwierdzić klawiszem Enter. Przycisk zostanie natychmiast przeprogramowany, a kliknięcie go zmieni siatkę na zdefiniowaną przez Ciebie.
3. **Proporcje geometrii siatki (Geometry Ratio)**: Umożliwia wymuszenie proporcji wyświetlania całej siatki:
   * **16:9 Aspect Ratio**: Blokuje i dopasowuje okno siatki do szerokiego formatu kinowego 16:9 (standard dla większości kamer IP).
   * **4:3 Aspect Ratio**: Dopasowuje siatkę do klasycznego formatu kwadratowego 4:3 (częsty dla starszych kamer analogowych/IP).
4. **Operacje na siatce (Merge Highlighted Cells)**: Umożliwia asymetryczne scalanie komórek (szczegółowo opisane w Sekcji 9.2).

### Grupy widoków, zwijane ramki na pasku górnym i sortowanie przeciąganiem
Przy większej liczbie kamer i widoków funkcja **Grupy układów** pozwala uporządkować górny pasek narzędziowy, łącząc dowolne **Układy własne**, **Widoki NVR** i **Siatki NVR** w estetyczne, zwijane ramki z podpisem — bez przerywania aktywnego podglądu kamer.

#### Tworzenie, zmiana nazwy i usuwanie grup
1. Otwórz panel boczny opcji (**{ICON:options}**) i wybierz zakładkę **Grupy układów** (czwarta pozycja pod **Układami**).
2. Wpisz nazwę w polu **Nazwa nowej grupy...** i kliknij **Utwórz grupę** (lub naciśnij **Enter**).
3. Kliknij bezpośrednio pole nazwy na karcie grupy, aby zmienić jej nazwę, a następnie zatwierdź klawiszem **Enter**.
4. Kliknięcie ikony kosza przy grupie usuwa jedynie samą grupę — przypisane do niej układy pozostają bezpiecznie zachowane. Przycisk **Rozwiąż grupę** usuwa wszystkie grupy jednocześnie, zachowując układy.

#### Przypisywanie układów i przełącznik „Pokaż też jako nieprzypisany”
* Rozwiń dolną listę **Wszystkie układy** / **Bez grupy** lub wybraną kartę grupy, aby dodawać albo usuwać układy z grupy.
* Dowolny widok (**Układ**, **Widok NVR**, **Siatka NVR**) może należeć jednocześnie do jednej lub wielu grup.
* Nawet jeśli układ należy już do grupy, włączenie przy nim przełącznika **Pokaż też jako nieprzypisany** sprawi, że na pasku górnym nadal będzie widoczny także jego osobny, niezależny przycisk poza grupami.

#### Zwinięty przycisk grupy a rozwinięta ramka
* **Stan zwinięty**: Przycisk zwiniętej grupy ma dokładnie taką samą wysokość jak standardowy przycisk pojedynczego widoku, wyświetla ikonę sieci NVR oraz nazwę grupy wielkimi literami. Jeżeli aktualnie włączony jest jeden z widoków znajdujących się w tej grupie, zwinięty przycisk podświetla się na turkusowo, a bezpośrednio pod nazwą grupy pojawia się **drobna, czytelna nazwa włączonego widoku**. Kliknięcie przycisku płynnie rozwija grupę.
* **Stan rozwinięty**: Grupa płynnie animuje się do obramowanego kontenera z nagłówkiem zawierającym ikonę sieci NVR, nazwę grupy, ikonę pinezki oraz przyciski wszystkich przypisanych widoków. Kliknięcie strzałki zwijania (`▾`) po lewej stronie nagłówka ręcznie zwija grupę z powrotem do pojedynczego przycisku.

#### Przypinanie pinezką i opcja „Domyślnie zwinięta” ({ICON:pin})
Każda grupa posiada w ustawieniach przełącznik **Domyślnie zwinięta**, który jest na stałe zsynchronizowany z ikoną **{ICON:pin} pinezki** na belce tytułowej rozwiniętej grupy:
* **Przypięta pionowo (turkusowa pinezka / opcja „Domyślnie zwinięta” WYŁĄCZONA)**: Grupa pozostaje rozwinięta na stałe aż do jej ręcznego zwinięcia strzałką (`▾`) lub odpięcia pinezką.
* **Domyślnie zwinięta (pochylona szara pinezka / opcja „Domyślnie zwinięta” WŁĄCZONA)**: Po rozwinięciu takiej grupy możesz swobodnie korzystać z jej widoków, natomiast **zwinie się ona automatycznie**, gdy klikniesz poza jej obszar, wyjedziesz kursorem poza obszar górnego paska, zwiniesz sam pasek górny albo rozwiniesz inną grupę domyślnie zwiniętą. Kliknięcie pinezki w celu odpięcia otwartej grupy zmienia jej tryb na domyślnie zwiniętą bez natychmiastowego zamykania — zamknie się dopiero po kliknięciu w inne miejsce lub opuszczeniu paska górnego.

#### Kolejność metodą przeciągnij i upuść oraz separatory nowej linii (`↵`)
* **Kolejność nadrzędna na pasku górnym**: Na górze zakładki **Grupy układów** przeciągaj kafelki w poziomie w sekcji **Kolejność na górnym pasku**, aby ustalić dokładną kolejność niepogrupowanych widoków, całych grup oraz separatorów.
* **Kolejność grup i widoków wewnątrz grup**: Karty grup możesz przeciągać w pionie (lub użyć strzałek ↑/↓), a po rozwinięciu karty grupy w ustawieniach możesz przeciągać poszczególne widoki wewnątrz niej. Również w samej zakładce **Układy** możesz zmieniać kolejność presetów przeciąganiem.
* **Dodawanie separatora (`Dodaj separator`)**: Kliknij **Dodaj separator**, aby wstawić fioletowy kafelek `↵ Nowa linia` w dowolnym miejscu paska (kliknij `×` na separatorze, aby go usunąć).
* **Zasada działania separatora**: Gdy grupy sąsiadujące z separatorem są **zwinięte**, pozostają jako przyciski w tej samej linii co pozostałe widoki z pełnym zachowaniem ustawionej kolejności; dopiero po **rozwinięciu** grupy sąsiadującej z separatorem wiersze paska rozdzielają się przed i/lub za grupą, dzięki czemu rozwinięte ramki układają się czytelnie i nie burzą układu przycisków.
* Wszystkie zmiany w grupach i kolejności synchronizują się na żywo pomiędzy oknem głównym oraz oknami pomocniczymi (`Nowe okno`) i nie przerywają trwającego odtwarzania strumieni z kamer.

---

## 6. Panel Statystyk Systemowych (System Stats)

Wysuwany z lewej krawędzi ekranu Live View panel służy do monitorowania kondycji komputera oraz obciążenia generowanego przez aplikację:
* **Monitorowane parametry**:
  * **CPU / RAM**: Zużycie procesora głównego (w % wszystkich rdzeni) oraz pamięci RAM zużywanej bezpośrednio przez proces `kvision` i powiązane z nim podprocesy pobierające.
  * **GPU / VRAM**: Zużycie rdzenia karty graficznej (w %) oraz ilość pamięci graficznej VRAM zajmowanej przez renderowanie i sprzętowe dekodowanie (obsługuje pełny wykaz procesów graficznych za pomocą parsera XML z `nvidia-smi`).
  * **SIEĆ (Network)**: Rzeczywista prędkość transferu pobieranego przez aplikację ze wszystkich aktywnych odtwarzaczy na żywo, odtwarzaczy archiwum oraz procesów pobierania nagrań.
* **Wielowątkowość (Brak zacięć)**: Zbieranie danych o procesach i karcie GPU odbywa się na osobnym wątku systemowym (`StatsWorker`). Zapobiega to jakimkolwiek mikro-przycięciom w wyświetlaniu wideo (brak gubienia klatek).
* **Funkcja Przypięcia**: Kliknięcie przycisku **„Nie chowaj”** (ikona pineski) blokuje panel w stanie rozwiniętym.
* **Estetyka**: Wykresy posiadają jasne, neonowo-zielone obwódki, wypełnienie gradientowe pod krzywą wykresu oraz tło o zrównoważonej przezroczystości 35% zapewniające czytelność tekstu.

---

## 7. Odtwarzacz Archiwum Nagrań (Playback Archive)

Dostępny po kliknięciu ikony zegara/odtwarzania przy danej kamerze lub rejestratorze. Pozwala na jednoczesne przeglądanie nagrań archiwalnych z wielu kamer Hikvision w pełnej synchronizacji czasowej.

### Oś Czasu (Timeline) i sterowanie:
* **Szybki start (15 minut wstecz)**: Przy otwarciu archiwum z widoku live, odtwarzacz automatycznie startuje od momentu wypadającego **dokładnie 15 minut przed aktualnym czasem systemowym** (zamiast od północy). Pozwala to na natychmiastowy podgląd zdarzenia, które przed chwilą miało miejsce.
* **Nawigacja**: Oś czasu można przesuwać w lewo i w prawo poprzez przeciąganie jej lewym klawiszem myszy.
* **Zoom (Skalowanie)**: Kółkiem myszy (lub przyciskami Zoom) można płynnie zmieniać skalę osi czasu – od widoku całego dnia do precyzyjnego podglądu z dokładnością do 10 minut.
* **Skróty szybkiego zoomu**: Na dolnym pasku kontrolnym znajdują się dedykowane okrągłe przyciski ikonowe pozwalające na błyskawiczne przeskalowanie widoku:
  * **Ikona „1h”**: Skaluje widok osi czasu do szczegółowego podglądu z rozdzielczością 1 godziny.
  * **Ikona „8h”**: Skaluje oś czasu do wycinka 8-godzinnego.
  * **Ikona „24h”**: Resetuje zbliżenie i pokazuje pełne 24 godziny na jednym ekranie.
  * **Ikona Centrowania (celownik)**: Natychmiast przesuwa oś czasu tak, aby czerwona linia odtwarzania znalazła się dokładnie na środku ekranu (zastępuje dawny przycisk tekstowy).
* **Nawigacja datami (Kalendarz i Dni)**: Obok wyświetlanej daty znajdują się przyciski sterujące:
  * **Przyciski „<” (Poprzedni dzień)** oraz **„>” (Następny dzień)**: Pozwalają na szybkie przeskoczenie o 24 godziny wstecz lub w przód bez otwierania kalendarza.
  * **Ikona kalendarza**: Otwiera wyskakujące okno kalendarza w celu wyboru konkretnej daty.
  * **Ikona odświeżenia**: Wymusza ponowne wyszukiwanie nagrań. Czyści lokalną pamięć podręczną (cache) i wysyła nowe zapytania do rejestratora (zastępuje dawny przycisk tekstowy „Odśwież”).
  * **Ikona dzisiejszego dnia (numer dnia)**: Natychmiast przestawia aktywną datę i kalendarz na bieżący dzień dzisiejszy (zastępuje dawny przycisk tekstowy „Dzisiaj”).
* **Skróty prędkości odtwarzania**:
  * **Ikony „1x”, „2x” oraz „4x”**: Pozwalają na natychmiastową zmianę mnożnika prędkości odtwarzania (zastępują dawne przyciski tekstowe).
* **Przyciski skoku VCR**:
  * **Ikony ze strzałkami „15”, „45” oraz „60” sekund**: Pozwalają na szybkie cofnięcie lub przewinięcie nagrania o wskazaną liczbę sekund.
* **Paski Dostępności Nagrań**: Pod osią czasu renderowane są kolorowe paski reprezentujące znalezione segmenty wideo na dysku rejestratora. System cache zapobiega ich migotaniu podczas przesuwania osi.
* **Auto-follow (Śledzenie wskaźnika)**: Wskaźnik odtwarzania (pionowa czerwona linia) is stale monitorowany. Jeśli wskaźnik wyjdzie poza widoczny zakres osi czasu, widok automatycznie się przesunie i wyśrodkuje. Opcja ta jest inteligentnie blokowana na czas ręcznego przeciągania wskaźnika przez użytkownika.

### Panel boczny kamer w oknie archiwum
W prawej części okna odtwarzacza archiwum znajduje się pionowa lista zawierająca wszystkie dodane do programu rejestratory NVR wraz z ich kamerami:
* **Dodawanie i przestawianie kamer (Drag & Drop i kliknięcie)**: Kliknij kanał na liście bocznej (albo jego ikonę **„+”**), aby dodać go do aktywnego pola na siatce, lub chwyć kamerę z listy bocznej i przeciągnij ją na dowolne pole odtwarzacza — w tym na puste miejsca — bez przerywania i przeładowywania już odtwarzanych kamer. Możesz też przeciągać odtwarzacze między sobą bezpośrednio na siatce archiwum, aby zamieniać je miejscami; ponowne kliknięcie aktywnej kamery na liście bocznej usuwa ją z siatki.
* **Menu podręczne kanałów**: Kliknięcie prawym przyciskiem myszy na aktywnym slocie wideo w oknie archiwum pozwala na:
  * Przełączanie jakości odtwarzanego wideo (Main Stream / Sub Stream).
  * Całkowite zamknięcie (usunięcie) danego odtwarzacza z siatki archiwalnej.

---

## 8. Pobieranie Nagrań (Downloader)

Z poziomu okna Playback Archive możesz pobierać wybrane fragmenty nagrań bezpośrednio na dysk komputera do plików MP4:
1. Kliknij ikonę pobierania (strzałka w dół) przy wybranej kamerze.
2. Wybierz zakres czasu (początek i koniec nagrania).
3. Wybierz lokalizację zapisu pliku docelowego.
4. Kliknij **Pobierz**.

### Zaawansowane Funkcje Pobierania:
* **Sekwencyjne pobieranie części (1GB)**: Program automatycznie dzieli zapytanie na fizyczne części (o rozmiarze ok. 1GB na dysku rejestratora) i pobiera oraz konwertuje je po kolei (jeden plik po drugim, za pomocą tymczasowych plików `.pspart` konwertowanych natychmiast na format `.mp4`). Pozwala to na stabilne pobieranie bardzo długich zakresów czasu bez ryzyka przepełnienia pamięci RAM lub zawieszenia konwersji FFmpeg.
* **Wizualizacja postępu całkowitego**: Pasek postępu (w kolorze jasnoturkusowym) prezentuje całkowity postęp pobierania dla danej kamery (dla wszystkich części łącznie). Status opisowy nałożony na pasek wskazuje aktualną część, np. `Pobieranie części 1 z 3... 45% (Całkowity: 15%)`, a specjalna czcionka z obrysem zapewnia pełną czytelność tekstu.
* **Oczyszczanie nazw plików**: Nazwy pobieranych plików wideo (oraz zrzutów ekranu) są automatycznie oczyszczane z adresów IP rejestratorów, pozostawiając czytelną nazwę i datę (np. `4_Wejscie_glowne_2026-06-15.mp4` zamiast `<IP_REJESTRATORA>_4_Wejscie...`).

---

## 9. Zaawansowane Ustawienia i Personalizacja w Oknie Opcji

Dedykowane okno opcji i ustawień (`SideBar`) dzieli się na sześć sekcji konfiguracji:

### 1. Szczegóły Viewportu (Viewport Details - ikona monitora)
Wyświetla zaawansowane parametry wybranego kafelka siatki. Umożliwia:
* Wpisanie własnego adresu **głównego strumienia RTSP** (Primary Stream URL) oraz **strumienia zapasowego** (Secondary Backup URL).
* Włączenie/wyłączenie wyciszenia audio dla wybranej kamery.
* Wprowadzenie zaawansowanych parametrów dekodowania za pomocą pola **Nadpisanie parametrów FFmpeg** (FFmpeg Options Override).
  > [!TIP]
  > Dla najszybszego łączenia ze strumieniem i maksymalnej stabilności dla protokołu RTSP, zalecane parametry to:
  > ```ini
  > -analyzeduration 0 -probesize 500000 -fflags nobuffer -flags low_delay -rtsp_transport tcp
  > ```

### 2. Układy i Siatka (Layout & Grid Tools - ikona suwaków)
Zaawansowane opcje manipulacji siatką ekranu:
* Szybkie przełączanie pełnego ekranu.
* **Asymetryczne Scalanie Komórek (Merge Highlighted Cells)**: Jedna z najbardziej zaawansowanych funkcji aplikacji. Umożliwia użytkownikowi zaznaczenie kilku sąsiadujących kafelków w siatce (poprzez kliknięcie z przytrzymanym klawiszem **Ctrl** lub **Shift**, bądź za pomocą klawiatury trzymając **Shift** i nawigując strzałkami), a następnie scalenie ich w jedną, dużą komórkę. Pozwala to na projektowanie dowolnych asymetrycznych układów, gdzie np. jedna ważna kamera jest ogromna, a poboczne są mniejsze.

### 3. Rejestrator (Recorders - ikona serwera)
Pełny menedżer konfiguracji połączeń z urządzeniami NVR/DVR Hikvision (szczegółowo opisany w Sekcji 3).

### 4. Presety (Presets - ikona gwiazdki)
Zarządzanie zapisanymi siatkami i konfiguracjami kamer. Umożliwia tworzenie pustych presetów o zadanym rozmiarze siatki, zmianę ich kolejności **metodą przeciągnij i upuść**, ukrywanie ich na pasku górnym (przełącznik „Visible”) oraz ich aktywowanie w bieżącym oknie.

### 4a. Grupy układów (ikona grup pod Układami)
Dedykowany panel pozwalający grupować własne układy, widoki NVR i siatki NVR w zwijane ramki na pasku górnym, ustawiać tryb **Domyślnie zwinięta** / przypięcie pinezką, wstawiać separatory **Nowa linia** (`↵`), włączać przełącznik **Pokaż też jako nieprzypisany** oraz układać kolejność paska górnego przez przeciąganie (szczegółowa instrukcja krok po kroku w Sekcji 5).

### 5. Ustawienia Systemowe (Settings - ikona koła zębatego)
Pozwala dostosować parametry globalne programu:
* **Uruchamianie wielu instancji**: Opcja *„Zezwalaj na uruchamianie wielu instancji aplikacji”* pozwala na jednoczesne otwarcie wielu kopii programu (domyślnie program działa w trybie pojedynczej instancji).
* **Automatyczne zwijanie i przezroczystość paska górnego**: Opcje regulacji zachowania autozwijania paska górnego oraz panelu statystyk, a także suwak **Przezroczystość tła paska górnego (`0%–100%`)** (zsynchronizowany na żywo między oknami; `0%` = pełne tło, `100%` = całkowicie przezroczyste).
* **Zamiana kafelków miejscami**: Opcja *„Zezwalaj na zamianę kafelków miejscami”* pozwala na intuicyjne przestawianie układu kamer w siatce (klikasz prawym na kafelek źródłowy -> Wybierasz "Zamień miejscami" -> Klikasz lewym na kafelek docelowy).
* **Zezwolenia menu podręcznego**: Zestaw przełączników pozwalający zablokować lub odblokować funkcje dostępne pod prawym przyciskiem myszy na kafelku (Włącz menu podręczne, Zezwalaj na zamianę kafelków miejscami, Włącz usuwanie kamer z siatki, Zezwalaj na edycję parametrów strumieni, Włącz szybką jakość Main/Sub).
* **Automatyczne odciszanie**: Funkcja automatycznie odciszająca audio kamery po wejściu w tryb pełnoekranowy.
* **Ukrywanie kursora w trybie pełnoekranowym**: Opcja *„Ukryj kursor w trybie pełnoekranowym”* automatycznie ukrywa kursor myszy po okresie bezczynności, gdy obraz jest wyświetlany w trybie pełnoekranowym, aby nie przesłaniać monitorowanego kadru.
* **Wybór Języka (Language)**: Pozwala na natychmiastową zmianę języka aplikacji (Domyślny systemowy, Polski, Angielski).
* **Ustawienia Interfejsu (UI)**: Opisane w Sekcji 11 opcje dostosowania widoczności nakładek informacyjnych na viewportach (np. ukrywanie kontrolek w prawym dolnym rogu viewportu tylko po najechaniu kursorem).
* **Domyślne opcje FFmpeg i masowa aktualizacja**: Umożliwia edycję globalnych parametrów FFmpeg dla nowych kamer (zalecane: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`).
  * > **[ZALECENIE]** Jeśli używasz starszej konfiguracji KVision (sprzed wersji 2.4.5), zdecydowanie zalecamy zmianę parametru `-analyzeduration 0` na `-analyzeduration 100000` i kliknięcie przycisku "Zaktualizuj wszystkie kamery". Ustawienie wartości "0" na kamerach pozbawionych strumienia audio powoduje opóźnienia przy przełączaniu, gdyż FFmpeg bezskutecznie próbuje "wyszukać" niedostępne pakiety dźwiękowe aż do upłynięcia sztywnego, pięciosekundowego limitu czasowego. Ustawienie bardzo niskiej wartości (np. 100000 mikrosekund = 0.1 sekundy) niweluje ten błąd i zapewnia błyskawiczne wczytywanie strumieni RTSP.
  * **Przycisk Zaktualizuj wszystkie kamery**: Pozwala na natychmiastowe przepisanie tych globalnych opcji do wszystkich wcześniej skonfigurowanych kamer.
  * **Działanie flag niskiego opóźnienia (`nobuffer`, `low_delay`)**:
    * `-fflags nobuffer` wyłącza buforowanie demuxera, dzięki czemu strumień LIVE nie "rozjeżdża się" w czasie, ale na niestabilnych sieciach może powodować drobne przycięcia.
    * `-flags low_delay` zmusza dekoder do natychmiastowego renderowania klatek, ale na kamerach ze specyficzną kompresją B-frames przy szybkim ruchu może wywoływać drobne artefakty (smużenie).
  * **Pominięcie aktualizacji**: Zaznaczenie pola **"Nie uwzględniaj zmian w globalnych ustawieniach FFMpeg"** w ustawieniach pojedynczej kamery zabezpiecza ją przed nadpisaniem opcji i dynamicznym nakładaniem wartości domyślnych na żywo.


### 6. Changelog (Dziennik zmian - ikona dokumentu z zegarem)
Prezentuje interaktywny i uporządkowany rejestr historycznych oraz bieżących aktualizacji, poprawek błędów i nowych funkcji aplikacji, dzięki czemu użytkownik ma zawsze pod ręką pełną wiedzę o zmianach w programie.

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
| **Ctrl + N** | Otwarcie nowego, niezależnego okna pomocniczego (Auxiliary Window). |
| **+** / **-** | Zbliżenie / Oddalenie (kamery Hikvision obsługujące PTZ). |
| **Klawisze strzałek** (pełny ekran / układ 1x1 / otwarty panel PTZ) | Obrót/pochylenie (pan/tilt) kamer Hikvision obsługujących PTZ przy przytrzymaniu; zwolnij, aby zatrzymać (`Esc` zamyka panel PTZ). |
| **Shift** (podczas zaznaczania) | Wymusza proporcje zaznaczenia 16:9 podczas interaktywnego przybliżania (lupy). |
| **Esc** | Wyjście z trybu pełnoekranowego / anulowanie aktywnego zaznaczenia kafelka. |

### Interakcja myszą:
* **Lewy przycisk myszy**:
  * **Dwukrotne kliknięcie (Double-Click)** na kafelek kamery w siatce powiększa go na pełny ekran. Kolejne dwukrotne kliknięcie przywraca widok siatki.
  * Przeciąganie osi czasu w oknie Playback w celu nauki i nawigacji.
* **Środkowy przycisk myszy (kliknięcie i przeciągnięcie kółka)**:
  * Przeciągaj, aby przesuwać i kadrować cyfrowo powiększony obraz (Pan Zoom) wewnątrz viewportu (działa na żywo, w archiwum i w mini-odtwarzaczu).
* **Prawy przycisk myszy (Context Menu)**:
  * Otwiera podręczne menu ustawień dla wybranego kafelka (umożliwia usuwanie kamery z siatki, zmianę strumienia Main/Sub czy wejście w indywidualne parametry wyświetlania).
* **Kółko myszy (Scroll Wheel)**:
  * Regulacja skali (Zoom) osi czasu w oknie odtwarzacza archiwum.

---

## 11. Wykonywanie Zrzutów Ekranu (Stopklatek) i Konfiguracja Ścieżek

Aplikacja umożliwia szybkie wykonywanie wysokiej jakości stopklatek z dowolnego kafelka kamery w trybie podglądu na żywo oraz odtwarzania archiwum.

### Wykonywanie Stopklatek:
1. W prawym dolnym rogu każdego kafelka kamery znajduje się ikona aparatu (szczegółowo opisana w Sekcji 4).
2. Kliknięcie ikony aparatu powoduje wykonanie zrzutu ekranu i zapisanie go jako obraz JPEG (jakość 98 - praktycznie bezstratna).
3. Pomyślne wykonanie zrzutu jest potwierdzane podświetleniem ikony aparatu na kolor pomarańczowy (`#ff7a00`) przez dokładnie 1 sekundę.
4. **Pełna rozdzielczość**: W trybie odtwarzania archiwum stopklatki są zapisywane w pełnej, natywnej rozdzielczości strumienia z pamięci podręcznej dekodera, bez względu na aktualną wielkość kafelka na ekranie i skalowanie okna.

### Konfiguracja Ścieżek Zapisu:
1. Przejdź do zakładki **Ustawienia** (ikona koła zębatego w panelu bocznym).
2. W sekcji **Zapis** znajdziesz pola tekstowe umożliwiające konfigurację domyślnych ścieżek zapisu:
   * **Domyślna ścieżka stopklatek**: Miejsce zapisu zrzutów (domyślnie `~/Obrazy/CCTV`).
   * **Domyślna ścieżka nagrań**: Miejsce zapisu pobieranych wideo (domyślnie `~/Wideo/CCTV`).
3. Kliknięcie przycisku `...` obok pola tekstowego otwiera natywne okno wyboru folderu systemu operacyjnego (Breeze w KDE).
4. **Działanie przycisku przeglądania**: Okno wyboru katalogu otwiera się bezpośrednio w katalogu wpisanym w polu tekstowym (jeśli istnieje). W przypadku braku wpisanej ścieżki, jej nieistnienia lub braku uprawnień, okno automatycznie startuje w katalogu domowym użytkownika (`~/`).

### Ustawienia Interfejsu Użytkownika (UI):
1. Przejdź do zakładki **Ustawienia** (ikona koła zębatego w panelu bocznym) lub otwórz okno **Opcje** u góry ekranu.
2. W nowo dodanej sekcji **Ustawienia interfejsu użytkownika** możesz dostosować widoczność elementów nakładanych na kafelki kamer (viewporty):
   * **Pokazuj status kanału w lewym górnym rogu viewportu** (domyślnie włączony) — wyświetla informacje o ładowaniu, odtwarzaniu i statusie połączenia strumienia.
   * **Pokazuj informację o kamerze w dolnym lewym rogu viewportu** (domyślnie włączony) — wyświetla nazwę kamery pobraną z rejestratora Hikvision.
   * **Pokazuj ikony sterowania w dolnym prawym rogu viewportu tylko po najechaniu kursorem na viewport** (domyślnie włączony) — automatycznie ukrywa panel przycisków sterujących (stopklatka, archiwum, tryb 1:1, powiększenie regionu), gdy kursor myszy znajduje się poza danym kafelkiem kamery. Ikony pokazują się natychmiast po przesunięciu wskaźnika myszy nad dany viewport (bez konieczności klikania), co zwiększa estetykę podglądu i nie przesłania detali obrazu. Po opuszczeniu kafelka ikony natychmiast znikają.
   * **Pokazuj pola informacyjne tylko po najechaniu kursorem na viewport** (domyślnie wyłączony) — analogiczna funkcja ukrywająca status w lewym górnym rogu oraz nazwę w lewym dolnym rogu viewportu, pozostawiając czysty kadr kamery, dopóki kursor myszy nie znajdzie się nad danym kafelkiem.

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
* **Gdy KVision działa**, zmiany są stosowane natychmiast i od razu synchronizują się z otwartą zakładką *Ustawienia → Zdalne sterowanie*.
* **Uprawnienia użytkownika**: socket IPC jest dostępny wyłącznie dla użytkownika systemu, na którym działa KVision. Jeśli logujesz się przez SSH jako `root`, wywołaj komendę przez `sudo -u <użytkownik> kvision remote ...`.
* Działa tak samo dla paczek systemowych i pliku `.AppImage` (jeśli `.AppImage` nie jest w `$PATH`, podaj jego pełną ścieżkę).
