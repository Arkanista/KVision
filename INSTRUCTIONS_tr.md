# KVision Kullanım Kılavuzu

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **KVision'ı destekleyin:** Bu yazılımı yararlı buluyorsanız ve kullanmaktan keyif alıyorsanız, [bana bir kahve satın alarak](https://buymeacoffee.com/arkanis) gelişimini destekleyebilirsiniz! ☕

> [!NOTE]
> Bu kullanım kılavuzu Yapay Zeka (AI) yardımıyla otomatik olarak çevrilmiş ve biçimlendirilmiştir.

**KVision**, canlı video akışlarının (RTSP/ONVIF) eşzamanlı olarak görüntülenmesi ve Hikvision NVR/DVR kayıt cihazlarıyla (hem Canlı modda hem de Oynatma arşiv modunda) entegrasyon için tasarlanmış gelişmiş bir VMS (Video Yönetim Sistemi) sınıfı masaüstü uygulamasıdır.

Program kararlılık, sorunsuz çalışma (60 FPS) ve minimum sistem kaynağı tüketimi için optimize edilmiştir.

---

## İçindekiler
1. [Düğme Eylemlerinin Açıklaması](#1-description-of-button-actions)
2. [Kurulum ve Başlatma](#2-installation-and-launching)
3. [NVR/DVR Kayıt Cihazlarını Yönetme](#3-managing-nvrdvr-recorders)
4. [Canlı Görüntü ve Görüntü Alanı Katmanları](#4-live-view-and-viewport-overlays)
5. [Ekran Düzenleri, Ön Ayarlar ve Araç Çubuğu](#5-screen-layouts-presets-and-toolbar)
6. [Sistem İstatistikleri Paneli (Sistem İstatistikleri)](#6-system-statistics-panel-system-stats)
7. [Oynatma Arşiv Oynatıcısı](#7-playback-archive-player)
8. [Kayıtlar İndiriliyor (İndirici)](#8-downloading-recordings-downloader)
9. [Seçenekler Penceresinde Gelişmiş Ayarlar ve Özelleştirme](#9-advanced-settings-and-customization-in-options-window)
10. [Klavye Kısayolları ve Fare Kontrolleri](#10-keyboard-shortcuts-and-mouse-controls)
11. [Anlık Görüntü Alma ve Yol Yapılandırması](#11-taking-snapshots-and-path-configuration)
12. [Başsız CLI Uzaktan Kumanda ve Sürüm Denetimi (SSH / Konsol)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Düğme Eylemlerinin Açıklaması

Bu bölümde uygulamada kullanılan tüm simge ve düğmelerin anlamları açıklanmaktadır.

### Üst Araç Çubuğu
* {ICON:quit} **Pencereyi Kapat**: Onay ister ve uygulamadan temiz bir şekilde çıkar.
* {ICON:pin} **Sabitleme Çubuğu**: Üst çubuğu genişletilmiş olarak kilitler veya işaretçi ayrıldığında otomatik olarak gizlenmesine olanak tanır.
* {ICON:fullscreen} **Tam Ekran**: Etkin pencere için tam ekran moduna geçiş yapar.
* {ICON:minimize} **Küçült**: Sistem görev çubuğu penceresini küçültür.
* {ICON:options} **Seçenekler**: Kaydedicilerin, düzenlerin, ayarların ve araçların bulunduğu yan paneli açar veya kapatır.
* {ICON:new_window} **Yeni Pencere**: Çoklu monitör kamera görüntülemesi için bağımsız bir yardımcı pencere açar.
* {ICON:search} **Kamera Arama (`Ctrl+F` / `Ctrl+S`)**: Tüm kayıt cihazları ve düzenlerde ada veya IP'ye göre hızlı kamera aramasını açar.
* {ICON:nvr_status} **NVR Sağlık Durumu**: Yeşil (Tamam) veya yanıp sönen kırmızı (hata) izleme göstergesi — `NvrStatusDialog`'ı açmak için tıklayın.
* {ICON:archive} **Arşiv**: Oynatma Arşivi penceresini açar.
* {ICON:instructions} **Manuel**: Bu kullanım kılavuzu penceresini açar.
* {ICON:stats} **İstatistikler**: Sol sistem izleme paneline (CPU, RAM, GPU, VRAM, Ağ) geçiş yapar.
* {ICON:lock} **Izgarayı Kilitle**: Kamera ızgarasının yanlışlıkla düzenlenmesini veya yeniden boyutlandırılmasını önler.
* {ICON:hamburger} **Daha Fazla Seçenek**: Gelişmiş Düzen ve Izgara Araçlarını açar (en boy oranı, kod çözme, asimetrik hücre birleştirme).

### Görüntü Alanı Kaplamaları (Kameralar)
* {ICON:snapshot} **Anlık görüntü**: Doğrudan kod çözücüden tam çözünürlüklü bir JPEG karesi yakalar.
* {ICON:play} **Kamera Arşivi**: Yapılandırılmış geri sarma ofsetine sahip kamera için arşiv oynatmayı açar.
* {ICON:quick_play} **Hızlı Oynatma (Mini oynatıcı)**: Son 30 dakikayı, Canlı Görünüm'den çıkmadan veya tam arşiv penceresini açmadan doğrudan kamera döşemesi içinde oynatır.
* {ICON:grid_1x1} **1:1 Modu**: Videoyu uzatmadan yerel piksel çözünürlüğünde görüntüler.
* {ICON:zoom_in} **Yakınlaştır**: Etkileşimli çerçeve yakınlaştırmayı etkinleştirir. 16:9 oranını kilitlemek için sürüklerken `Shift` tuşunu basılı tutun. Yakınlaştırılmış görünümü kaydırmak için orta fare düğmesini basılı tutun ve sürükleyin.
* {ICON:zoom_out} **Yakınlaştırmayı Sıfırla**: Dijital yakınlaştırmadan çıkar ve tüm kamera çerçevesini geri yükler.
* {ICON:ptz} **PTZ Kontrolü**: PTZ özellikli Hikvision kameralar için ekrandaki 8 yönlü D-pad'i, hız seçiciyi (`1–7`), optik yakınlaştırmayı (`+` / `−`), sürükleme tutamacını ve kapatma düğmesini (`×`) açar.
* {ICON:speaker_unmute} **Sesi Kapat**: Aktif sesi belirtir; sessize almak için tıklayın.
* {ICON:speaker_mute} **Sesin Sesini Aç**: Sesi kapatıldığını gösterir; Sesi açmak için tıklayın.

### İzleme Arşivi Penceresi

**Üst Çubuk:**
* {ICON:close} **Kapat**: Oynatma Arşivi penceresini kapatır.
* {ICON:pin} **Sabitleme Çubuğu**: Üst çubuğu genişletilmiş olarak kilitler veya otomatik gizlemeye izin verir.
* {ICON:fullscreen} **Tam Ekran**: Tam ekran moduna geçiş yapar.
* {ICON:sidebar} **Kenar Çubuğunu Göster/Gizle**: Kamera ve kaydedici listesi kenar çubuğunu değiştirir.
* {ICON:timeline_show} / {ICON:timeline_hide} **Zaman Çizelgesini Göster/Gizle**: Alttaki zaman çizelgesini ve gezinme kontrollerini değiştirir.
* {ICON:video_folder} **Videolar Klasörü**: İndirilen MP4 kliplerini içeren sistem klasörünü açar.
* {ICON:photo_folder} **Anlık Görüntüler Klasörü**: Kaydedilen anlık görüntüleri içeren sistem klasörünü açar.
* Izgara düğmeleri `1x1`, `1x2`, `2x1`, `2x2`: Eş zamanlı oynatmayı 1, 2 (yatay/dikey) veya 4 kamera arasında değiştirin.

**Alt Çubuk ve Zaman Çizelgesi:**
* {ICON:prev_day} **Önceki Gün**: Önceki günün kayıtlarına atlar.
* {ICON:calendar_select} **Tarih Seçici (Takvim)**: Tarih seçmek için etkileşimli bir takvim açar.
* {ICON:next_day} **Sonraki Gün**: Bir sonraki günün kayıtlarına atlar.
* {ICON:today} **Bugün**: Doğrudan bugünün kayıtlarına geri döner.
* {ICON:refresh_recordings} **Kayıtları Yenile**: Önbelleği temizler ve mevcut bölümler için kaydediciyi yeniden sorgular.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zaman Çizelgesi Yakınlaştırma**: Görünür zaman çizelgesi aralığını 1 saat, 8 saat veya 24 saat olarak ayarlar.
* {ICON:timeline_center} **Zaman Çizelgesini Ortala**: Zaman çizelgesi görünümünü geçerli oynatma kafasına ortalar.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Oynatma Hızı**: 1x, 2x ve 4x hız arasında geçiş yapar.
* {ICON:download} **İndir**: Bir klibi diske kaydetmek için kayıt dışa aktarma aracını açar.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Geri Git**: 60, 45 veya 15 saniye geri sarar.
* {ICON:play} / {ICON:pause} **Oynat / Duraklat**: Arşiv oynatmayı başlatır veya duraklatır.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **İleri Atla**: 15, 45 veya 60 saniye ileri atlar.

**Diğer Tanılama ve Kontrol Simgeleri:**
* {ICON:calendar} **Takvim**: Takvimle ilgili işlemler.
* {ICON:clock} **Zaman**: Zamanda gezinme ve aralık seçimi.
* {ICON:zoom} **Ölçeklendirme**: Görünümleri ve zaman çizelgelerini yakınlaştırma.
* {ICON:timeline_toggle} **Zaman Çizelgesi Geçişi**: Zaman çizelgesi görünürlüğü ve yenileme.
* {ICON:trash} **Sil**: Yapılandırılmış kaydedicileri veya düzenleri güvenli bir şekilde kaldırır.
* {ICON:warning} **Uyarı**: Önemli sistem bildirimleri ve onay iletişim kutuları.

---

## 2. Kurulum ve Başlatma

Desteklenen tüm platformlar için önceden oluşturulmuş paketler [GitHub Sürümleri](https://github.com/Arkanista/KVision/releases) adresinde yayınlanır.

### Windows (x64)
* **Yükleyici:** `KVision-windows-x64-setup.exe`'ı indirin ve çalıştırın.
* **Taşınabilir:** `KVision-windows-x64.zip` dosyasını herhangi bir klasöre çıkarın ve `kvision.exe` dosyasını çalıştırın.

### Arch Linux / CachyOS / Manjaro (Pacman)
Önceden oluşturulmuş paketten yüklemek için:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Bu, uygulamayı, `.desktop` başlatıcıyı ve Hikvision SDK kitaplıklarını `/usr/lib/kvision` altına yükler.

### Debian / Ubuntu (önceden oluşturulmuş `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Taşınabilir (AppImage)
Yürütülebilir hale getirin ve çalıştırın (delta güncellemeleri, eşlik eden `.zsync` dosyası aracılığıyla desteklenir):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux Flatpak'ı
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Kaynaktan Oluşturma (Linux)
Manuel olarak oluşturmayı tercih ederseniz:

1. Derleme ve çalışma zamanı bağımlılıklarını yükleyin. Arch Linux/CachyOS'ta:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. CMake ile yapılandırın:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Derle:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Düzenlemek:
   ```bash
   sudo cmake --install build
   ```

### Ubuntu / Debian (ve Türevleri) üzerine inşa etmek

#### Seçenek A: Hızlı Kurulum Komut Dosyası (Önerilir)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Seçenek B: Adım Adım Manuel Oluşturma
1. `universe` deposunu etkinleştirin (Qt5 multimedya paketleri için Ubuntu 22.04 / 24.04'te gereklidir) ve bağımlılıkları yükleyin:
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
2. Yapılandırın ve oluşturun:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Düzenlemek:
   ```bash
   sudo cmake --install build
   ```

### Başlatma ve Faydalı CLI Bayrakları
KVision'ı uygulama menünüzden veya çalıştırarak başlatın:
```bash
kvision
```

Yaygın başlangıç işaretleri:
* `--full-screen` — hemen tam ekran modunda başlar (aynı zamanda oturum açmanın otomatik başlatılması tarafından da kullanılır).
* `-c, --config <path>` — özel bir `KVision.conf` / `KVision.ini` yapılandırma dosyası kullanın.
* `--verbose` — ayrıntılı tanılama günlüklerini konsola (`[PTZ]`, GPU, WebUI vb.) yazdırır.
* `--demo` — sanal kameralar ve PTZ simülasyonu ile izole Demo Modunu başlatın (gerçek yapılandırmanıza dokunmaz).
* `--auxiliary` — yardımcı çoklu monitör pencerelerini oluştururken kullanılan dahili bayrak.

Görüntü sunucusu olmadan çalışan başsız CLI komutları (`kvision version`, `kvision status`, `kvision remote ...`), [Bölüm 12](#12-headless-cli-remote-control--version-inspection-ssh--console)'de belgelenmiştir.

### Sorun Giderme: Canlı Görüntü ve Video Akışları (Ubuntu / Debian)

#### Kameralar algılanıyor ancak döşemelerde siyah ekran veya ünlem işareti görünüyor
1. **Ubuntu'da eksik QtMultimedia eklentileri:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   `libqt5multimedia5-plugins` olmadan, Qt Quick `VideoOutput` kodu çözülmüş kareleri oluşturamaz.

2. **RTSP aktarım protokolü (UDP engellendi):**
   Çoğu yönlendirici (özellikle NAT/bağlantı noktası yönlendirmeli) ve birçok Hikvision kaydedici, UDP paketlerini engeller. **Kaydedicileri** açın, kaydediciyi düzenleyin ve **RTSP Aktarımı**'nı `Auto` veya `UDP` yerine **`TCP`** olarak değiştirin.

3. **Tam kurulum gerekli (`sudo cmake --install build`):**
   KVision'ı yüklemeden doğrudan `build/`'dan çalıştırmayın. `sudo cmake --install build`, Hikvision SDK kitaplıklarını arşiv oynatma için gerekli olan `/usr/lib/x86_64-linux-gnu/kvision`'ye kopyalar.

4. **RTSP akışını KVision dışında test edin:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   KVision siyah ekran gösterirken `ffplay`, `-rtsp_transport tcp` ile düzgün şekilde oynatılıyorsa, `libqt5multimedia5-plugins`'yi yükleyin.

5. **Yerleşik NVR simülatörüyle yerel olarak test edin:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   IP `127.0.0.1`, HTTP bağlantı noktası `17080`, RTSP bağlantı noktası `17554`, kullanıcı `admin`, şifre `12345` ve aktarım `TCP` kullanarak KVision'a bir kaydedici ekleyin, ardından **Kameraları algıla** seçeneğine tıklayın ve kaydedin. Canlı saatleri içeren test grafikleri görünürse, KVision düzgün çalışıyor demektir ve sorun ağda veya fiziksel NVR ayarlarındadır.

### Ekran Ölçeklendirme Sorunlarını Giderme (KDE Plazma)

v2.4.4'ten bu yana KVision, KDE Plazma'da yapılandırılmış kesirli masaüstü ölçeklendirmesini (%125, %145, %150) otomatik olarak algılar ve uygular.

#### Yerel Wayland Desteği
Wayland altında optimum ölçeklendirme ve performans için `qt5-wayland` (Arch / Manjaro / CachyOS) veya `qtwayland5` (Debian / Ubuntu / Linux Mint) yükleyin:
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manuel Ölçeklendirmeyi Geçersiz Kılma
Belirli bir ölçek faktörünü zorlamak için (ör. **%150**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. NVR/DVR Kayıt Cihazlarını Yönetme

Hikvision kayıt cihazını yapılandırmak için:
1. Yan seçenekler panelini açın ve **Kayıt Cihazları** sekmesini (sunucu simgesi) seçin.
2. Cihaz bağlantı ayarlarını girin:
   * **IP Adresi**: Kaydedici ağ adresi.
   * **SDK Bağlantı Noktası**: Hikvision SDK bağlantı noktası (varsayılan `8000`).
   * **HTTP / ISAPI Bağlantı Noktası**: Kamera keşfi ve PTZ yetenek kontrolleri için HTTP/ISAPI bağlantı noktası (varsayılan `80`).
   * **RTSP Bağlantı Noktası**: RTSP video akışı bağlantı noktası (varsayılan `554`).
   * **RTSP Aktarımı**: `TCP`, `UDP` veya `Auto` (`TCP` önerilir).
   * **Kullanıcı adı**: Kaydedici kullanıcı adı (ör. `admin`).
   * **Şifre**: Kaydedici şifresi.
   * **Yayın Anahtarı (BETA, isteğe bağlı)**: Hikvision *Akış Şifrelemesi* etkinleştirilmiş kayıt cihazları için, büyük/küçük harfe duyarlı doğrulama kodunu girin (göster/gizle geçişi içerir). Canlı görüntüleme (SDK aracılığıyla), arşiv oynatma, küçük resimler ve anında şifresi çözülmüş MP4 indirmeleri için AES-128 şifre çözmeyi etkinleştirir. Şifrelenmiş videonun kodu GPU yerine CPU üzerinde çözüldüğünden, şifrelenmemiş kaydediciler için bu alanı boş bırakın.
   * **PTZ geçişini devre dışı bırak**: Bu kaydedicideki tüm kanallar için PTZ kontrollerini gizler (sabit kameralı analog DVR'ler için kullanışlıdır).
3. **Bağlan**'ı (veya **Kaydet**) tıklayın.
4. KVision, aktif kameraları (kanalları) otomatik olarak algılar ve bunları kayıt cihazı listesine ekler.
5. **Renk kodlu eylemler ve NVR'yi Geri Yükleme düzeni**: Kaydedici kartı eylem düğmeleri, hızlı tarama için renk kodludur. Kayıt cihazının önceden ayarlanmış ızgara düzeni silinmişse, yeniden oluşturmak için **NVR düzenini geri yükle** seçeneğine tıklayın (gizli olanlar da dahil olmak üzere bir düzen zaten mevcut olduğunda otomatik olarak devre dışı bırakılır).
6. **Kamera Listesi Penceresi (`NvrCamerasWindow`)**: Döşenmiş kamera listesini açmak için kayıt cihazı kartındaki monitör simgesine tıklayın. Buradan şunları yapabilirsiniz:
   * **Küçük resimler oluştur**: Kameraları hızlı bir şekilde tanıyabilmeniz için alt akışlardan arka plan anlık görüntülerini getirir.
   * **Etkin olmayan NVR/DVR kanallarını devre dışı bırak**: Kanal başına veya toplu geçişleri kullanın (*Tümünü seç/seçimi kaldır*, *Devre dışı kanalları göster*). Devre dışı bırakılan kanallar Arşiv kenar çubuğundan çıkarılır (gereksiz saklama ve hareket sorguları atlanır), Kamera Arama, toplu küçük resim oluşturma, *Tüm kanalları ekleme* ve NVR ön ayarlı ızgara boyutlandırma, yeniden keşfetme sırasında özel adlar korunur.
   * **Kamera başına PTZ'yi devre dışı bırak**: Tek bir kanal için PTZ kontrollerini gizlemek için hızlı geçiş.
   * **Kamera başına Video Sığdırma (`Fill` / `Fit` / `Stretch`)**: Seçilen kameralar için tek döşemeli geçiş simgesi ve toplu işlem.
   * **Kameraları atayın (Sürükle ve Bırak veya Tıkla ve Ata)**: Herhangi bir kamera döşemesini doğrudan bir görünüm alanına sürükleyin veya bir görünüm alanı seçip yeşil **+** düğmesini tıklayın.
   * **Kameraları yerel olarak yeniden adlandırın**: NVR'nin kendisini değiştirmeden yerel bir takma ad atamak için kalem simgesini tıklayın (varsayılan adı geri yüklemek için **Sıfırla** seçeneğini tıklayın).
7. **SDK Giriş Durumu Noktası**:
   * **Yeşil (OTURUM AÇIK)**: Aktif Hikvision SDK oturumu (PTZ, arşiv oynatma ve indirmeler için gereklidir).
   * **Kırmızı (OTURUM AÇILMADI)**: Aktif SDK oturumu yok. Şifrelenmemiş RTSP canlı yayınları bağımsız olarak çalışmaya devam eder (şifrelenmiş `streamKey` kanallar SDK gerektirir).
8. **NVR Sağlık Durumu İzleme (`NvrStatusDialog`)**: KVision, çevrimdışı/oturum açma hataları, CPU aşırı yükü (>%85), donanım hataları, HDD/S.M.A.R.T. için arka planda kaydedicileri yoklar. hatalar, biçimlendirilmemiş sürücüler ve döngü üzerine yazma özelliği olmayan tam sürücüler. Duruma üst çubuktan ve WebUI'dan, kaydedici başına uyarı sesini kapatma ve manuel **Şimdi kontrol et** ile erişilebilir.
9. **Kaydediciyi kaldırma**: Kırmızı çöp kutusu simgesine tıklayın ve iki adımlı onayı tamamlayın (*NVR Silmeyi Onayla* -> *Uyarı!*). KVision oturumu kapatır, kayıt cihazını yapılandırmadan kaldırır ve otomatik olarak oluşturulan önceden ayarlanmış ızgaraları temizler.

---

## 4. Canlı Görünüm ve Görünüm Penceresi Kaplamaları

Ana pencere canlı video akışlarını işler:
* **Kamera Izgarası**: RTSP akışlarını veya doğrudan Hikvision SDK akışlarını aynı anda görüntüler.
* **Akış Kalitesi Seçimi**: **Ana Akış** (en yüksek kalite) veya **Alt Akış** (daha düşük bant genişliği ve yük) seçimini yapmak için bir kutucuğa sağ tıklayın. Ayrıca tüm *Otomatik* kameraları *Ayarlar → Kod Çözme ve Kalite* bölümünden genel olarak değiştirebilirsiniz.
* **Video Sığdırması ve En Boy Oranı (`Stretch` / `Fit` / `Fill`)**: Kamera yayınlarının döşemelerini nasıl doldurduğunu üç düzeyde kontrol edin:
  * **Genel olarak** *Ayarlar → Kullanıcı Arayüzü* ve *Yerleşim ve Izgara Araçları*'nda.
  * **Kamera başına**, *Kaydedici Kameralar*'da.
  * **Görüntüleme alanı başına** sağ tıklama **En-Boy Oranı** alt menüsü, *Görüntüleme Ayarları* veya *Yerleşim ve Izgara Araçları* aracılığıyla (kaydedici düzeyindeki kamera ayarlarını etkilemeden manuel görüntüleme alanı geçersiz kılmalarını temizlemek için **Görünüm pencerelerini sıfırla** düğmesiyle).
* **Kamera Arama (`Ctrl+F` / `Ctrl+S`)**: Tüm kayıt cihazlarında ve düzenlerde ada veya IP'ye göre arama yapın. Bir sonuca tıklamak, o sonucun görünümüne atlar ve kutucuğu vurgular; ayrıca bir sonucu doğrudan herhangi bir görünüm alanına da sürükleyebilirsiniz.
* **Hızlı Tam Ekran Geçişi (Çift Tıklama)**: Herhangi bir kamera döşemesini tam ekran boyutuna getirmek için çift tıklayın; ızgarayı geri yüklemek için tekrar çift tıklayın.
* **Üst Çubuk Otomatik Gizleme**: Üst çubuğu sabitleyin veya otomatik olarak gizleyin (piksel cinsinden yapılandırılabilir tetik yüksekliği, ms cinsinden gecikmeyi gizleme ve *Ayarlar → Kullanıcı Arayüzü*'nde arka plan şeffaflığı).
* **Çoklu Monitör ve Yardımcı Pencereler**: Bağımsız yardımcı pencereleri `Ctrl+N` veya **Yeni Pencere** (sınır `0–3`) aracılığıyla açın. KVision, her pencerenin hedef monitörünü (seri numarası, çıkış adı, model veya dizin ile eşleştirilir - Linux Wayland / KDE KWin / GNOME dahil), normal boyutları, konumu, durumu (`windowed`/`maximized`/`fullscreen`), açık yardımcı pencerelerin listesini ve yeniden başlatmalar sırasında her yardımcı pencerenin son yüklenen düzenini hatırlar. **Pencere konumlarını varsayılana sıfırla** seçeneğine tıklamak, canlı akışları kesintiye uğratmadan ana pencereyi ve tüm açık yardımcı pencereleri aynı anda birincil monitöre geri taşır.

### Görünüm Penceresi Kontrol Kaplamaları
Her kamera döşemesinin sağ alt köşesinde (kullanıcı arayüzü ayarlarına bağlı olarak her zaman görünür veya fareyle üzerine gelindiğinde), altı adede kadar kontrol içeren **birleşik bölümlere ayrılmış eylem çubuğu** (arka plan şeffaflığı ayarlanabilir) bulunur. Sol üst köşede ayrıca bağlantı durumu ve **GPU/CPU kod çözme etiketi** (isteğe bağlı sürücü ve tahmini VRAM ayrıntılarıyla birlikte) görüntülenebilir.

1. **Kamera Simgesi (Anlık Görüntü)**: Doğrudan kod çözücüden yerel çözünürlükte bir JPEG karesi (kalite 98) çeker ve 1 saniye boyunca turuncu renkte (`#ff7a00`) yanıp söner.
2. **Oynat Simgesi (Arşiv)**: Yapılandırılmış geri sarma dengesinden başlayarak söz konusu kamera için `PlaybackWindow` öğesini açar (*Ayarlar → Oynatma*).
3. **Eğimli Ok Simgesi (Hızlı Oynatma / Mini oynatıcı)**: Son 30 dakikayı, Canlı Görünüm'den ayrılmadan doğrudan kamera döşemesi içinde oynatır.
   * **Kontroller**: Oynat/Duraklat, zaman damgası ve göreli dengeleme (ör. `-12:34`), deniz mavisi kayıt bölümlerine sahip etkileşimli zaman çizelgesi kaydırıcısı, hız geçişi (`1x`, `2x`, `4x`) ve kapatma düğmesi (`✕`).
   * **Yakınlaştırma ve Kaydırma**: Mini oynatıcının içinde tam etkileşimli çerçeve yakınlaştırma ve orta tıklatmayla kaydırma çalışması.
4. **1:1 Simge (Yerel Ölçek)**: Videoyu piksel piksel, esnemeden kendi doğal çözünürlüğünde görüntüler (etkin olduğunda parlak deniz mavisi renkle vurgulanır).
5. **Büyüteç Simgesi (Etkileşimli Yakınlaştırma)**: Bir bölgeyi dijital olarak yakınlaştırmak için bir dikdörtgeni sürükleyin:
   * **Orantılı yakınlaştırma**: 16:9 en boy oranını kilitlemek için sürüklerken **Shift** tuşunu basılı tutun.
   * **Pan Zoom**: **orta fare düğmesini** basılı tutun ve yakınlaştırılan görüntünün (Canlı, Arşiv ve Mini oynatıcı) etrafında kaydırma yapmak için sürükleyin.
   * **Sıfırla**: Tam çerçeveye dönmek için kırmızı kenarlı eksi büyüteci tıklayın.
6. **Dört Ok Simgesi (PTZ Kontrolü)**: Yalnızca PTZ özellikli kanallarda gösterilir (ISAPI `PTZCtrlProxy` / `PTZCtrl` aracılığıyla otomatik olarak incelenir; yetenekler belirlenemezse görünür kalır). Kaydedici veya kamera başına devre dışı bırakılabilir. Ekrandaki PTZ pedini değiştirmek için tıklayın:
   * **8 yönlü D-pad**: Çapraz olarak kaydırmak/eğmek/hareket ettirmek için basılı tutun; durdurmak için bırakın.
   * **Hız seçici (orta)**: `1–7` (varsayılan `4`). Daha hızlı sol tıklayın, daha yavaş sağ tıklayın.
   * **+ / −**: Basılı tutulduğunda optik yakınlaştırma/uzaklaştırma.
   * **Sürükleme kolu ve Kapatma düğmesi**: Pedi yeniden konumlandırmak için köşedeki tutma tutamacını sürükleyin (sıfırlamak için çift tıklayın). Hareketi durdurmak, pedi gizlemek ve klavye odağını görünüm portuna döndürmek için sağ üst köşedeki dairesel kapatma (`×`) düğmesine tıklayın.
   * **Klavye**: Tam ekranda, 1x1 düzende veya PTZ paneli açıkken ok tuşları pan/tilt yapar (`Esc` paneli ızgara görünümünde kapatır). Odak kaybolduğunda, kaynak değiştirildiğinde veya tam ekrandan çıkıldığında hareket otomatik olarak durur.

---

## 5. Ekran Düzenleri, Ön Ayarlar ve Araç Çubuğu

**Ön Ayarlar** sekmesinde (yıldız simgesi) kayıtlı düzenleri yönetin:
* **Yeni hazır ayarlar oluşturun**: İstediğiniz sütun/satır sayısına sahip (ör. 2x2, 3x3, 4x4) özel düzenler ekleyin.
* **Özel rozet rengi ve kod çözme modu**: Özel bir rozet rengi atayın ve düzen başına **Video Kod Çözme (`Default` / `GPU` / `CPU`)**'yi geçersiz kılın.
* **Kameraları atama ve değiştirme**: Kameraları *Kaydedici Kameralar* veya *Kamera Arama*'dan herhangi bir görünüm alanına sürükleyin (veya bir kutucuk seçip **+** öğesine tıklayın). Değiştirmek için bir görünüm penceresini diğerine sürükleyin veya **Görünüm pencerelerini değiştir** seçeneğini sağ tıklayın.

### Üst Araç Çubuğu Kontrolleri
1. **Pencereyi Kapat (kırmızı ✕)**: Çıkış onayı ister.
2. **Sabitleme Çubuğu**: Üst çubuğu görünür şekilde kilitler veya otomatik gizlemeyi etkinleştirir.
3. **Tam Ekran**: Tam ekran moduna geçiş yapar.
4. **Küçült**: Pencereyi simge durumuna küçültür ve önceki durumuna geri yükler.
5. **SEÇENEKLER**: Sol taraftaki paneli açar (kaydediciler, düzenler, gruplar, ayarlar, içe/dışa aktarma, değişiklik günlüğü, hakkında).
6. **YENİ PENCERE**: Yardımcı bir çoklu monitör penceresi açar.
7. **SEARCH**: Kamera Aramayı açar (`Ctrl+F` / `Ctrl+S`).
8. **NVR DURUMU**: Yeşil veya yanıp sönen kırmızı sağlık göstergesi açılıyor `NvrStatusDialog`.
9. **ARŞİV**: Oynatma Arşivi penceresini açar.
10. **MANUEL**: Bu dokümantasyon penceresini açar.
11. **İSTATİSTİKLER**: Sol Sistem İstatistikleri paneline geçiş yapar.
12. **Izgarayı Kilitle (Asma Kilit)**: Izgara boyutlarını yanlışlıkla yapılan değişikliklere karşı kilitler.
13. **Izgara Boyutu Düğmeleri (1x1 - 9x9)**: 1 ile 81 eşzamanlı döşeme arasında geçiş yapar.
14. **Diğer Seçenekler (Hamburger Menüsü)**: `Layout & Grid Tools` öğesini açar.
15. **Ön Ayar / Görünüm ve Grup Düğmeleri**: Dinamik olarak oluşturulmuş düzen ve grup düğmeleri.

### Düzen ve Izgara Araçları (`ToolsWindow`)
Yenilenen `ToolsWindow` aktif görünüm başlığını gösterir, yardımcı pencereler için tam ekranı destekler ve `Esc` ile kapanır:
1. **Araçlar bölmesinin kilidini açın**: Yanlışlıkla yapılan düzenlemeleri önleyen güvenlik düğmesi.
2. **Özel Izgara Bölümü (`F2` / Basılı tutun)**: Özel bir asimetrik bölmeyle yeniden programlamak için bir ızgara boyutu düğmesini basılı tutun veya seçin ve **`F2`** tuşuna basın (örn. `2x3`, `1x4`).
3. **Geometri Oranı**: Kuvvet **16:9** veya **4:3** ızgara geometrisi.
4. **Video Sığdır ve Görüntü Alanlarını Sıfırla**: Entegre `Stretch` / `Fit` / `Fill` seçici ve **Görüntü pencerelerini sıfırla** düğmesi.
5. **Yerleşim Başına Kod Çözme Modu**: Etkin düzeni *Varsayılan*, *GPU* ve *CPU* arasında değiştirin.
6. **Izgara Kilidi ve Hücre İşlemleri**: Senkronize ızgara kilidi geçişi, **Vurgulanan Hücreleri Birleştir** ve **Seçili Hücreyi Böl**.

### Düzen Grupları, Katlanabilir Bağlantı Kutuları ve Sürükle ve Bırak Siparişi
Yeniden tasarlanan **Düzen Grupları** düzenleyicisi, **canlı üst çubuk önizlemesi**, sürükle ve bırak sıralaması, ayırıcılar ve temiz **Gizli / Yalnızca grup / Çubukta** geçişlerini içeren iki sütunlu bir düzene sahiptir.

#### Grup Oluşturma, Yeniden Adlandırma ve Silme
1. Seçenekler'i (**{ICON:options}**) açın ve **Düzen Grupları**'nı seçin (**Ön Ayarlar**'ın altında).
2. **Yeni grup adı...** alanına bir ad yazın ve **Grup oluştur**'a tıklayın (veya **Enter** tuşuna basın).
3. Yeniden adlandırmak için grup adı alanını tıklayın ve **Enter** ile onaylayın.
4. Çöp kutusu simgesi yalnızca grubu siler (düzenler bozulmadan kalır). **Grubu dağıtma** tüm grupları aynı anda kaldırır.

#### Düzenleri Atama ve "Gruplanmamış olarak da göster"
* Herhangi bir düzen (**Özel**, **NVR Görünümü** veya **NVR Izgarası**) bir veya daha fazla gruba ait olabilir.
* **Gruplanmamış olarak da göster** seçeneğinin etkinleştirilmesi, grup üyeliğine ek olarak söz konusu düzen için üst çubukta bağımsız bir düğme tutar.

#### Daraltılmış Düğme ve Genişletilmiş Kutu
* **Daraltılmış**: Grup adını büyük harflerle görüntüleyen standart görünüm düğmesinin yüksekliğiyle eşleşir (artı üye görünümü etkin olduğunda altta etkin görünüm adı).
* **Genişletilmiş**: Bir raptiye simgesi, daraltma oku (`▾`) ve atanmış tüm görünümler için düğmelerle kenarlıklı bir kapsayıcıya sorunsuz bir şekilde animasyon uygular.

#### Sabitleme ve "Varsayılan olarak daraltılmış" ({ICON:pin})
* **Dikey olarak sabitlendi (kapalı)**: Manuel olarak daraltılıncaya kadar genişletilmiş durumda kalır.
* **Varsayılan olarak daraltılmış (açık)**: Dışarıya tıklandığında, üst çubuğun dışına çıkıldığında, üst çubuk gizlendiğinde veya otomatik olarak daraltılan başka bir grup genişletildiğinde otomatik olarak daraltılır.

#### Sürükle ve Bırak Sıralaması ve Satır Sonu Ayırıcıları (`↵`)
* Gruplandırılmamış görünümleri, grupları ve ayırıcıları düzenlemek için döşemeleri **Üst çubuk sırasına göre** yatay olarak sürükleyin.
* Bir `↵ New line` işaretçisi eklemek için **Ayırıcı ekle**'yi tıklayın (bitişik gruplar genişletildiğinde satırları böler).
* Tüm değişiklikler, video akışlarını kesintiye uğratmadan ana ve yardımcı pencereler arasında canlı olarak senkronize edilir.

---

## 6. Sistem İstatistikleri Paneli (Sistem İstatistikleri)

Bilgisayarın sağlığını ve uygulama yükünü izlemek için Canlı Görünüm'ün sol kenarından dışarı doğru kayar:
* **Çift Hatlı Grafikler (Toplam Sistem ve KVision)**:
  * **CPU**: KVision'ın kendi proses CPU kullanımının yanı sıra genel sistem CPU kullanımı.
  * **GPU / VRAM**: Grafik kartı çekirdek yükü ve VRAM kullanımı (toplam sistem - KVision karşılaştırması) artı aktif GPU yuvaları. Özel GPU'ları (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) ve **tümleşik GPU'ları** (Intel `i915`/`xe`, AMD APU, Windows paylaşımlı GPU belleği) destekler.
  * **RAM**: `kvision` ve alt süreçlerin bellek kullanımı.
  * **Ağ**: Tüm etkin canlı, arşiv ve indirme oturumlarındaki gerçek gelen bit hızı.
* **Çok iş parçacıklı (`StatsWorker`)**: Veri toplama, video karesi düşüşlerini önlemek için özel bir iş parçacığında çalıştırılır.
* **Pin Değiştirme**: Paneli genişletilmiş olarak kilitlemek için **Açık tut**'u (pin simgesi) tıklayın.

---

## 7. Kayıttan Yürütme Arşiv Oynatıcısı

Birden fazla kanaldaki senkronize Hikvision kayıtlarını incelemek için herhangi bir kamera veya kaydedicideki oynat/arşivle simgesini kullanarak açın.

### Zaman Çizelgesi ve Kontroller:
* **Yapılandırılabilir Geri Sarma Ofseti**: Canlı Görünüm'den arşiv oynatmanın açılması, *Ayarlar → Oynatma* (`playbackOffsetSeconds`) bölümünde yapılandırılan ofset kadar geriye atlar.
* **Yapılandırılabilir Varsayılan Zaman Çizelgesi Aralığı**: *Ayarlar → Oynatma* bölümünde varsayılan görünür zaman çizelgesi süresini (`playbackTimelineHours`) ayarlayın.
* **Arşivde Büyük Izgaraları Duraklat**: Arşiv görüntülerini incelerken yoğun canlı ızgaraları duraklatmak için `pauseLargeGridsOnArchive`'ı (kamera eşiğiyle) etkinleştirin.
* **Gezinme ve Yakınlaştırma**: Zaman çizelgesini fareyle sola/sağa sürükleyin ve kaydırma tekerleğiyle sorunsuz bir şekilde yakınlaştırın.
* **Hızlı Yakınlaştırma Kısayolları**: Yuvarlak **1h**, **8h** ve **24h** düğmeleri ve **Merkez (artı işareti)** simgesi.
* **Tarihte Gezinme**: **<** (previous day), **>** (ertesi gün), **Takvim**, **Yenile** (önbelleği temizler ve yeniden sorgulamalar) ve **Bugün**.
* **Hız ve VCR Atlamaları**: **1x**, **2x**, **4x** oynatma hızları ve **15**, **45**, **60** saniye atlama düğmeleri.
* **Kullanılabilirlik Çubukları ve Otomatik Takip**: Renkli çubuklar, diskte kayıtlı bölümleri gösterir. Kırmızı oynatma kafası sürekli olarak izlenir ve görünümden çıkarken otomatik olarak ortalanır (manuel olarak sürüklerken duraklatılır).

### Arşiv Kamera Kenar Çubuğu
Yapılandırılmış kayıt cihazlarındaki tüm aktif (devre dışı olmayan) kanalları listeler:
* **Ekle ve Değiştir (Sürükle ve Bırak veya Tıkla)**: Bir kanalı (veya onun **+** düğmesini) tıklayın veya çalışan oyuncuları kesintiye uğratmadan herhangi bir oynatıcı yuvasına sürükleyin. Oyuncuları değiştirmek için yuvalar arasında sürükleyin.
* **İçerik Menüsü**: Ana/Alt akışı değiştirmek veya oynatıcıyı kapatmak için bir yuvaya sağ tıklayın.

---

## 8. Kayıtların İndirilmesi (İndirici)

Seçilen kayıt aralıklarını Oynatma Arşivi penceresinden doğrudan MP4'e aktarın:
1. Kameranın indirme simgesine (aşağı ok) tıklayın.
2. Başlangıç ve bitiş zaman aralığını seçin.
3. Hedef yolunu seçin.
4. **İndir**'i tıklayın.

### Gelişmiş İndirme Özellikleri:
* **Sıralı Segment İndirme (1 GB parçalar)**: Uzun aralıkları otomatik olarak ~1 GB segmentlere böler ve bunları geçici `.pspart` dosyaları aracılığıyla sırayla `.mp4` içine indirir/yeniden düzenler.
* **Anında Şifre Çözme (Akış Şifreleme BETA)**: Yapılandırılmış `streamKey` özelliğine sahip kaydediciler otomatik olarak şifreyi çözer ve oynatılabilir `.mp4` dosyalarının çıktısını alır.
* **Özel Geçici İndirme Klasörü (`Default` / `Custom`)**: *Ayarlar → Kaydetme* bölümünden geçici `.pspart` dosyaları için özel bir dizin seçin; USB sürücüler, NAS paylaşımları veya bulutla senkronize edilmiş klasörler için idealdir.
* **Genel İlerleme Görselleştirmesi**: Tüm segmentlerdeki hem mevcut parça ilerlemesini hem de genel yüzdeyi görüntüler.
* **Dosya Adı IP Temizleme**: Kaydedici IP adreslerini video ve anlık görüntü dosya adlarından otomatik olarak çıkarır (ör. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Seçenekler Penceresinde Gelişmiş Ayarlar ve Özelleştirme

Seçenekler kenar çubuğu anlaşılır ana sekmeler ve alt sekmeler halinde düzenlenmiştir (*Görüntüleme Ayrıntıları* ve *Yerleşim ve Izgara Araçları* sağ tıklama veya hamburger menüsü aracılığıyla bağlamsal olarak açılır):

### 1. Kayıt Cihazları (Sunucu Simgesi)
Tam Hikvision NVR/DVR bağlantı yöneticisi; SDK/HTTP/RTSP bağlantı noktaları, Yayın Anahtarı, PTZ geçişi, düzen geri yükleme ve etkin olmayan kanal geçişiyle kamera yönetimini içerir (bkz. Bölüm 3).

### 2. Ön Ayarlar / Görünümler (Yıldız Simgesi)
Kaydedilmiş ızgara düzenleri oluşturun, **sürükle ve bırak** yoluyla yeniden sıralayın, üst çubuğun görünürlüğünü değiştirin, bir **rozet rengi** seçin ve düzen başına **Video Kod Çözme (`Default` / `GPU` / `CPU`)** geçersiz kılın.

#### 2a. Düzen Grupları (Ön Ayarlar altında)
Canlı üst çubuk önizlemeli iki sütunlu düzenleyici: daraltılabilir çerçeveli gruplar, **Varsayılan olarak daraltılmış** / varsayılanları sabitle, **Satır sonu** (`↵`) ayırıcılar, *Gizli / Yalnızca grup / Çubukta* geçişler ve sürükle ve bırak sıralaması (bkz. Bölüm 5).

### 3. Ayarlar (Dişli Simgesi)
* **Genel**:
  * **Birden fazla uygulama örneğinin çalıştırılmasına izin ver** (varsayılan olarak tek örnek modu).
  * **Yardımcı pencere sınırı** (`0–3`).
  * **Yeniden başlatmanın ardından pencere konumlarını, monitörleri ve açık pencereleri hatırla** (`rememberWindowPlacement`).
  * **Yeniden başlatmanın ardından yardımcı pencerelerde yüklü görünümü hatırla** (`rememberAuxiliaryLayouts`).
  * **Pencere konumlarını varsayılana sıfırla** — canlı akışları kesintiye uğratmadan ana pencereyi ve tüm açık yardımcı pencereleri birincil monitöre geri taşır.
  * **Tam teşhis günlükleri oluşturun** (`kvision_diagnostic.log`) — ayrıca WebUI'dan yeniden başlatmaya gerek kalmadan canlı olarak değiştirilebilir.
  * **Güncellemeleri otomatik olarak kontrol et** (her 12 saatte bir), **Sessiz yanıp sönen güncelleme parlaması** ve **Özel güncelleme kanalı** (`updateChannel`).
* **Kamera İstasyonu**:
  * **KVision açıkken bilgisayarın uyku moduna geçmesini önleyin** (varsayılan olarak etkindir).
  * **KVision açıkken ekranın karartılmasını ve ekran koruyucuyu önleyin** (varsayılan olarak etkindir; Linux'ta, masaüstü hizmetleri geç başlarsa veya yeniden başlarsa D-Bus engelleyicilerini otomatik olarak yeniden alır).
  * **Oturum açtığımda KVision'ı tam ekran başlat** (Flatpak dışında Linux XDG otomatik başlatma; Windows `HKCU\...\Run` kayıt defteri anahtarı; varsayılan olarak devre dışıdır).
* **Ses**:
  * **Sesi tamamen devre dışı bırakın**.
  * **Kamerayı tam ekrana büyütmek sesi açmaz**.
* **NVR Durum İzleme (`NvrMonitoring`)**:
  * Çevrimdışı/oturum açma hataları, aşırı CPU yükü (>%85), kaydedici donanım hataları, HDD hataları, biçimlendirilmemiş sürücüler ve döngü üzerine yazma olmadan tam sürücüler için ayrı ayrı geçişler.
* **Oynatma**:
  * Varsayılan geri sarma uzaklığı (`playbackOffsetSeconds`), varsayılan zaman çizelgesi aralığı (`playbackTimelineHours`) ve **Arşiv açıkken büyük ızgaralarda canlı görüntüyü duraklat** (`pauseLargeGridsOnArchive` + eşik).
* **Kaydediliyor**:
  * Varsayılan anlık görüntü yolu, varsayılan kayıt yolu ve `.pspart` dosyaları için **Geçici indirme klasörü (`Default` / `Custom`)**.
* **Sistem Medya Yapılandırması (FFmpeg)**:
  * Yeni kameralar için genel varsayılan FFmpeg seçenekleri (önerilen: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) ve **Tüm kameraları güncelle** düğmesi.
  * > [!İPUCU]
  * > Daha eski yapılandırmalarda, `-analyzeduration 0`'ı `-analyzeduration 100000` (0,1s) olarak değiştirin, böylece ses parçaları olmayan kameralar FFmpeg'in 5 saniyelik zaman aşımı boyunca durmaz.
  * `-fflags nobuffer` gecikmeyi azaltır ancak kararsız bağlantılarda kekemelik yapabilir; `-flags low_delay` oluşturmayı hızlandırır ancak hızlı çekimde B-kare akışlarını lekeleyebilir.
  * İlgili kutucuğu toplu güncellemelerden hariç tutmak için ayrı bir Görüntüleme Ayarları iletişim kutusunda **"Genel FFmpeg ayarlarını yoksay"** seçeneğini işaretleyin.
* **Dil**: Sistem varsayılanı artı **22 ek dil** (toplam 23 yerel ayar).

#### 3a. Kullanıcı Arayüzü (Ayarlar altında)
* **İçerik Menüsü Ayarları (9 geçiş)**: Sağ tıklama menüsünü etkinleştir, Görünüm pencerelerinin değiştirilmesine izin ver, *Kamerayı kaldır*'ı etkinleştir, *Yeniden adlandır*'ı etkinleştir, Görüntü alanı ayarlarının değiştirilmesine izin ver, *Akış seçimini* etkinleştir, Görüntü alanı en boy oranını değiştirmeye izin ver (*Video sığdırma*), Görüntü pencerelerini birleştirmeyi ve bölmeyi etkinleştir ve *Kamera ekle*'yi etkinleştir.
* **Video Sığdır**: Global `Stretch` / `Fit` / `Fill` modu ve **Görüntü pencerelerini sıfırla** düğmesi.
* **Görüntüleme Katmanları**: Kanal durumu (sol üst), kamera bilgileri (sol alt), **rozette kod çözme ayrıntıları**, yalnızca fareyle üzerine gelindiğinde kontrol simgeleri, yalnızca fareyle üzerine gelindiğinde bilgi alanları, **görüntü alanı rozeti yazı tipi boyutu (`viewportBadgeFontSize`)** ve **eylem ve ses çubuğu arka plan şeffaflığı (`0%–100%`)**.
* **Üst Çubuk ve Pencere Davranışı**: Üst çubuğu varsayılan olarak göster, **vurgu tetikleyici yüksekliğini (px)**, **gecikmeyi gizle (ms)**, **üst çubuk arka plan şeffaflığını (`0%–100%`)**, tam ekranda fare imlecini gizle ve **görüntü alanı yakınlaştırma animasyonunu devre dışı bırak**.

#### 3b. Kod Çözme ve Kalite (Ayarlar altında)
Donanım hızlandırma **kesinlikle isteğe bağlıdır** — KVision varsayılan olarak CPU kod çözmeyi kullanır:
* **Video Kod Çözme (GPU / CPU)**:
  * Genel mod: `CPU` (varsayılan) veya `Auto (GPU)`.
  * Otomatik düzen kamera eşiği (`maxGpuStreams`) ve tüm pencerelerde paylaşılan eşzamanlı **GPU yuvası sınırı (`1–64`, `maxGpuSlots`)** (canlı değişiklikler 300 ms'den sonra sorunsuz bir şekilde yeniden dengelenir).
  * **Tam ekran önceliği** ve 30 saniyelik sürücü devre kesicisi ve `VRAM limit` durum göstergesi ile otomatik **VRAM / RAM güvenlik koruması** (NVML, Linux DRM sysfs, Windows DXGI).
  * **Yardımcı pencerelerde GPU kod çözme işlemine izin ver** ve **Görünüm alanı rozetinde kod çözme ayrıntılarını göster**.
  * Düzen başına geçersiz kılmalar (*Varsayılan / GPU / CPU*).
* **Performans Profili (Zayıf Donanım)** (CPU/GPU kod çözmeden bağımsız):
  * **Normal (Tam)**: Yerel çözünürlük, düzgün ölçeklendirme, sınırlanmamış FPS (varsayılan).
  * **Eco (Pürüzsüz)**: Yapılandırılabilir ızgara FPS sınırı (`5 / 8 / 10 / 12 / 15`), B-kare atlama, `960 px`'den `640 px`'ye daha geniş akışların akıllı ölçek küçültülmesi (normal alt akışlara dokunulmadan bırakılır) ve ızgara yumuşatmanın devre dışı bırakılması.
  * **Ultra Eco (Anahtar Kareler)**: Yalnızca 4'ten fazla kameranın bulunduğu ızgaralardaki ana kareler.
  * Tam yerel kalite ve FPS, tam ekran, 1:1 modunda ve hızlı oynatmada otomatik olarak geri yüklenir.
* **Pencere simge durumuna küçültüldüğünde video kod çözmeyi ve oluşturmayı duraklatın**: RTSP bağlantılarını canlı tutarken Windows, X11 ve Wayland/KWin genelinde pencere başına duraklatma.
* **Küresel Kamera Akışı**: Tüm *Otomatik* kameraları küresel olarak `Auto`, `Main stream` ve `Sub-stream` arasında değiştirin (manuel olarak sabitlenen kameraların tercihi kalır).

#### 3c. Uzaktan Kumanda — LAN WebUI (Ayarlar altında)
Yerleşik yerel ağ web kontrol paneli (**varsayılan olarak devre dışıdır**):
* **Protokol ve Güvenlik**: Varsayılan olarak otomatik oluşturulan kendinden imzalı sertifika (veya özel `.crt`/`.key`), HTTP Digest kimlik doğrulaması, yapılandırılabilir iş istasyonu adı ve bağlantı noktası (varsayılan `8787`) ile **HTTPS (TLS 1.2+)** şeklindedir.
* **WebUI Özellikleri**:
  * Ana ve her bir Yardımcı pencere için pencere başına kontroller (düzen anahtarı, tam ekran, yardımcı pencereleri açma/kapama, 3 saniyelik **monitörleri tanımlama** katmanı, yerleştirme/görüntüleme kalıcılığı geçişleri, pencere konumlarını sıfırlama).
  * **Canlı Izgara Önizlemesi**: En fazla `9×9` (81 kamera), en boy oranını koruyan isteğe bağlı anlık görüntüleri ve `Video fit` ve **Rozetleri gizle** geçişini destekler.
  * Uzak GPU/CPU, yuva sınırları, performans profili, rozet yazı tipi boyutu, katman ve içerik menüsü kontrolleri.
  * Gerçek zamanlı çift hatlı İstatistik çizelgeleri (CPU/GPU/VRAM/RAM/ağ).
  * **NVR Durumu modu** (hata ayrıntıları, kaydedici başına sessize alma, *Şimdi kontrol edin*).
  * **Yedekleme Yöneticisi (`ConfigBackup`) ve Dışa Aktarma/İçe Aktarma**: `backups/` ve `KVision.conf.bak`'yi keşfeder, yeni yedeklemeler oluşturur (`0600`), **zorunlu güvenlik yedeklemesi** ve **çift onay** ile yerel ana bilgisayar tarafında geri yükleme ve içe aktarmayı destekler. İndirmeler **HTTPS** gerektirir ve **şifre gerektirmez** (WebUI şifrelerini/karmalarını, NVR şifrelerini, `streamKey` ve RTSP URL kimlik bilgilerini düzenler) veya **tam** (bir güvenlik uyarısından sonra) sunar.
  * Canlı **Teşhis Günlüğü geçişi** ve günlük indirme, salt okunur **Denetim Günlüğü görüntüleyici**, güncelleme kontrolü ve uzaktan yeniden başlatma.
* **IP Erişim Kontrolü (yalnızca masaüstü/CLI, Varsayılan Reddet)**: Varsayılan olarak özel LAN ağlarına (RFC 1918) ve localhost'a izin verir. Tek tıklamayla *+ İzin Ver* ile bireysel IP'leri, CIDR alt ağlarını ve IPv4 aralıklarını (engelleme listesi her zaman izin verilenler listesini geçersiz kılar), canlı bir IP test cihazını, genel/joker karakter uyarılarını ve yakın zamanda engellenen IP'leri destekler.
* **30 Günlük Denetim Günlüğü (`remote_audit.jsonl`)**: Kategori filtreleme (*Tümü / Girişler / Eylemler / Engellenen*) ve arama ile oturum açma işlemlerinin, kilitlenmelerin, engellenen IP'lerin, sunucu etkinliklerinin ve WebUI eylemlerinin yalnızca sahibine ait kalıcı günlüğü. Saklama (varsayılan `30` gün, aralık `1–3650`), yalnızca `KVision.conf` veya CLI aracılığıyla kasıtlı olarak düzenlenebilir.

### 4. İçe / Dışa Aktarma (Yedekleme Simgesi)
Otomatik yol temizleme, uyumsuz klasör/TLS sertifika yolu temizleme, içe aktarmadan önce bir güvenlik yedeklemesi ve etkin yapılandırma dosyası yol bilgisi ile Linux ve Windows arasında tüm yapılandırmaları (`KVision.conf` / `KVision.ini`) aktarın.

### 5. Değişiklik Günlüğü (Belge/Saat Simgesi)
KVision sürümlerinin etkileşimli yayın geçmişi, yeni özellikler ve hata düzeltmeleri.

### 6. Hakkında (Bilgi Simgesi)
Sürüm bilgisi, yazar katkıları, orijinal `cctv-viewer` kredisi, GitHub/destek bağlantıları ve `tools/` altındaki yararlı depo komut dosyalarına bağlantılar.

---

## 10. Klavye Kısayolları ve Fare Kontrolleri

### Klavye Kısayolları:
| Tuş / Kısayol | Aksiyon |
|---|---|
| **F** / **F11** | Tam Ekran moduna geçiş yapın. |
| **M** | Sesi kapat / aç (sesli aktif kamera). |
| **Uzay** | Oynatma Arşivi penceresinde Oynat / Duraklat. |
| **Alt + 1** ila **Alt + 9** | Ön ayar/düzen indeksi 1'den 9'a kadar geçiş yapın. |
| **Alt + Sol Ok** | Önceki ön ayara/düzene geçin. |
| **Alt + Sağ Ok** | Sonraki ön ayara/düzene geçin. |
| **Ok tuşları (Yukarı/Aşağı/Sol/Sağ)** | Kamera görünüm alanları arasında aktif seçimde gezinin. |
| **Üst Karakter + Ok tuşları** | Birden fazla bitişik görünüm alanı seçin (örn. hücre birleştirme için). |
| **Ctrl + F** / **Ctrl + S** | Kamera Aramayı açın / değiştirin. |
| **Ctrl + N** | Yeni bir yardımcı pencere açın. |
| **Ctrl + Q** | KVision'dan çıkın (onay istemiyle). |
| **F2** | *Yerleşim ve Izgara Araçları*'nda özel ızgara bölümünü düzenleyin. |
| **+** / **-** | Optik yakınlaştırma/uzaklaştırma (PTZ özellikli Hikvision kameralar). |
| **Ok tuşları** (tam ekran / 1x1 / PTZ paneli açık) | Tutulurken PTZ özellikli Hikvision kameraları çevirin / yatırın; durdurmak için bırakın. |
| **Shift** (seçim çerçevesini sürükleyin) | Etkileşimli yakınlaştırma sırasında 16:9 en boy oranını kilitleyin. |
| **Esc** | Tam ekrandan çıkın / etkin diyalogları kapatın, PTZ tuş takımını, *Seçenekler/Ayarlar*, *Kaydedici Kameralar* veya *Yerleşim ve Izgara Araçları*'nı kapatın. |

### Fare Etkileşimi:
* **Sol fare düğmesi**:
  * Tam ekrana büyütmek için bir kamera döşemesine **çift tıklayın**; ızgarayı geri yüklemek için tekrar çift tıklayın.
  * Sorunsuz gezinme için zaman çizelgesini Oynatma Arşivi'ne sürükleyin.
* **Orta fare düğmesi (tekerlek tıklama ve sürükleme)**:
  * Dijital olarak yakınlaştırılmış videoyu kaydırın (Canlı, Arşiv ve Mini oynatıcı).
* **Sağ fare düğmesi (İçerik Menüsü)**:
  * Tıklanan döşeme için hızlı eylemleri açar (kaldırma, yeniden adlandırma, kamera ekleme, Ana/Alt akış seçimi, en boy oranı, birleştirme/bölme, görünüm ayarları).
* **Fare kaydırma tekerleği**:
  * Oynatma Arşivi'nde zaman çizelgesini yakınlaştırın.

---

## 11. Anlık Görüntü Alma ve Yol Yapılandırması

Canlı Görünüm veya Oynatma Arşivi'ndeki herhangi bir görünüm noktasından yüksek kaliteli anlık görüntüler yakalayın.

### Anlık Görüntü Alma:
1. Herhangi bir görünümün sağ alt köşesindeki kamera simgesi kaplamasına tıklayın.
2. Çerçeve JPEG olarak kaydedilir (kalite 98 — neredeyse kayıpsız).
3. Onaylamak için kamera simgesi 1 saniye boyunca turuncu renkte (`#ff7a00`) yanıp söner.
4. **Tam Çözünürlük**: Arşiv anlık görüntüleri, döşeme boyutuna veya ekran ölçeklendirmesine bakılmaksızın akışın tam yerel kod çözücü çözünürlüğünde yakalanır.

### Yol Yapılandırmalarını Kaydetme:
1. **Ayarlar**'a (dişli simgesi) gidin.
2. **Kaydetme** altında şunları yapılandırın:
   * **Varsayılan anlık görüntü yolu**: Anlık görüntüler için klasör (varsayılan olarak OS Pictures klasörüdür, ör. `Pictures/CCTV`).
   * **Varsayılan kayıt yolu**: İndirilen MP4 klipleri için klasör (varsayılan olarak OS Videolar klasörüdür, ör. `Videos/CCTV`).
   * **Geçici indirme klasörü (`Default` / `Custom`)**: MP4 dışa aktarma sırasında oluşturulan geçici `.pspart` dosyaları için klasör.
3. `...` öğesine tıklamak yerel işletim sistemi klasör seçicisini açar.
4. **Tarayıcı Düğmesi Davranışı**: Varsa yapılandırılan yolda açılır; aksi takdirde ana dizininize geri döner.

### Kullanıcı Arayüzü Ayarları (UI):
1. **Ayarlar → Kullanıcı Arayüzü**'ne gidin.
2. Döşeme kaplamalarını ve okunabilirliğini özelleştirin:
   * **Kanal durumunu sol üst köşede göster** (varsayılan olarak etkindir).
   * **Kamera bilgilerini sol alt köşede göster** (varsayılan olarak etkindir).
   * **Kod çözme ayrıntılarını görüntü alanı işaretinde göster** (varsayılan olarak devre dışıdır) — GPU/CPU sürücüsünü ve tahmini VRAM'i gösterir.
   * **Kontrol simgelerini yalnızca fareyle üzerine gelindiğinde göster** (varsayılan olarak etkindir).
   * **Bilgi alanlarını yalnızca fareyle üzerine gelindiğinde göster** (varsayılan olarak devre dışıdır).
   * **Görünüm rozeti yazı tipi boyutu** ve **Eylem ve ses çubuğu arka plan şeffaflığı** (`0%–100%`).

---

## 12. Başsız CLI Uzaktan Kumanda ve Sürüm Denetimi (SSH / Konsol)

KVision, **masaüstü görüntü sunucusu (`DISPLAY` / Wayland)** olmadan çalışan başsız bir konsol modu içerir, bu da onu SSH üzerinden bir kamera iş istasyonunu yönetmek için ideal kılar. Çalışan masaüstü örneğiyle kullanıcı kapsamlı bir yerel IPC soketi (`kvision-ctl-<hash>`) üzerinden iletişim kurar - Linux'ta, `libPlayCtrl.so` tembel olarak yüklenir, dolayısıyla stdout ve `--json` çıkışı hiçbir `XOpenDisplay` gürültüsü içermez.

### Temel Komutlar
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

### Ortak Seçenekler

* `-c, --config <path>` — özel bir `KVision.conf` / `KVision.ini` dosyasını hedefleyin.
* `--demo` — yalıtılmış bir `--demo` modu örneğini hedefleyin.
* `--json` — makine tarafından okunabilen JSON çıktısı verir (`jq` ile temiz çalışır).
* `--require-running` — eşleşen bir KVision örneği çalışmıyorsa hatayla çıkın.
* `-u, --user <name>` — HTTP Digest kullanıcı adı.
* `--password-prompt` / `--password-stdin` — parolayı kabuk geçmişinde veya `ps` (en az 8 karakter) içinde bırakmadan güvenli bir şekilde girin.
* `-p, --port <1024-65535>` — WebUI dinleme bağlantı noktası (varsayılan `8787`).
* `--https` / `--http` — TLS 1.2+ (varsayılan) veya düz HTTP üzerinden hizmet verir.
* `--cert <path>` / `--key <path>` / `--regen-cert` — özel PEM sertifikası/anahtar dosyaları kullanın veya otomatik olarak kendinden imzalı sertifikayı yeniden oluşturun.
* `--station-name <name>` — WebUI başlığında gösterilen özel iş istasyonu adı.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — RFC 1918 LAN ve localhost erişimini değiştirir.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4 aralığı izin verilenler listesi ve engellenenler listesi (engellenenler listesi her zaman izin verilenler listesini geçersiz kılar).
* `--audit-retention <days>` — denetim günlüğü saklama süresi (`1–3650` gün).

### Çevrimdışı Geri Dönüş ve Güvenlik Notları

* **KVision çalışmadığında**, `kvision remote enable|config|disable` tüm girişleri doğrular ve bunları çevrimdışı olarak `KVision.conf`'e kaydeder (Digest `passwordHash` dahil), böylece bir sonraki başlatmada otomatik olarak uygulanırlar. Canlı bir örnek gerektirmek için otomasyon komut dosyalarında `--require-running` iletin.
* **KVision çalışırken**, güncellemeler hemen uygulanır ve Ayarlar penceresi açıksa *Ayarlar → Uzaktan Kumanda* ile canlı olarak senkronize edilir.
* **Kullanıcı sahipliği**: Yerel IPC soketi, masaüstünde KVision'ı çalıştıran aynı işletim sistemi kullanıcısıyla sınırlıdır. SSH aracılığıyla `root` olarak bağlanıyorsanız, `sudo -u <desktop-user> kvision remote ...` komutunu çalıştırın.
* Paketlenmiş ikili dosyalar ve `.AppImage` dosyalarıyla aynı şekilde çalışır (`$PATH` içinde değilse, `.AppImage`'in tam yolunu kullanın).
