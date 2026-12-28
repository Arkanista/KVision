# Manual de usuario para KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Soporte KVision:** Si encuentra útil este software y disfruta usándolo, puede apoyar su desarrollo [invitándome un café](https://buymeacoffee.com/arkanis). ☕

> [!NOTE]
> Este manual de instrucciones ha sido traducido y formateado automáticamente con la ayuda de Inteligencia Artificial (IA).

**KVision** es una aplicación de escritorio avanzada de clase VMS (Sistema de gestión de video) diseñada para la visualización simultánea de transmisiones de video en vivo (RTSP/ONVIF) y la integración con grabadoras NVR/DVR de Hikvision (tanto en modo en vivo como en modo de archivo de reproducción).

El programa ha sido optimizado para brindar estabilidad, funcionamiento fluido (60 FPS) y consumo mínimo de recursos del sistema.

---

## Tabla de contenidos
1. [Descripción de las acciones del botón](#1-description-of-button-actions)
2. [Instalación y lanzamiento](#2-installation-and-launching)
3. [Administración de grabadoras NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Vista en vivo y superposiciones de ventana gráfica](#4-live-view-and-viewport-overlays)
5. [Diseños de pantalla, ajustes preestablecidos y barra de herramientas](#5-screen-layouts-presets-and-toolbar)
6. [Panel de estadísticas del sistema (Estadísticas del sistema)](#6-system-statistics-panel-system-stats)
7. [Reproductor de archivo de reproducción](#7-playback-archive-player)
8. [Descargando grabaciones (Descargador)](#8-downloading-recordings-downloader)
9. [Configuración avanzada y personalización en la ventana de opciones](#9-advanced-settings-and-customization-in-options-window)
10. [Atajos de teclado y controles del mouse](#10-keyboard-shortcuts-and-mouse-controls)
11. [Tomar instantáneas y configurar la ruta](#11-taking-snapshots-and-path-configuration)
12. [Control remoto CLI sin cabeza e inspección de versión (SSH/consola)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Descripción de las acciones de los botones

Esta sección describe el significado de todos los iconos y botones utilizados en la aplicación.

### Barra de herramientas superior
* {ICON:quit} **Cerrar ventana**: Solicita confirmación y sale de la aplicación limpiamente.
* {ICON:pin} **Pin Bar**: bloquea la barra superior expandida o permite que se oculte automáticamente cuando el puntero se retira.
* {ICON:fullscreen} **Pantalla completa**: alterna el modo de pantalla completa para la ventana activa.
* {ICON:minimize} **Minimizar**: Minimiza la ventana a la barra de tareas del sistema.
* {ICON:options} **Opciones**: Abre o cierra el panel lateral con grabadoras, diseños, configuraciones y herramientas.
* {ICON:new_window} **Nueva ventana**: Abre una ventana auxiliar independiente para la visualización de cámaras en varios monitores.
* {ICON:search} **Búsqueda de cámara (`Ctrl+F` / `Ctrl+S`)**: abre una búsqueda rápida de cámaras por nombre o IP en todas las grabadoras y diseños.
* {ICON:nvr_status} **Estado de salud del NVR**: Indicador de monitoreo verde (OK) o rojo intermitente (error): haga clic para abrir `NvrStatusDialog`.
* {ICON:archive} **Archivo**: Abre la ventana Archivo de reproducción.
* {ICON:instructions} **Manual**: Abre esta ventana de manual de usuario.
* {ICON:stats} **Estadísticas**: alterna el panel izquierdo de monitoreo del sistema (CPU, RAM, GPU, VRAM, Red).
* {ICON:lock} **Bloquear cuadrícula**: evita la edición accidental o el cambio de tamaño de la cuadrícula de la cámara.
* {ICON:hamburger} **Más opciones**: abre herramientas avanzadas de diseño y cuadrícula (relación de aspecto, decodificación, fusión de celdas asimétricas).

### Superposiciones de ventanas gráficas (cámaras)
* {ICON:snapshot} **Instantánea**: Captura un cuadro JPEG de resolución completa directamente desde el decodificador.
* {ICON:play} **Archivo de cámara**: abre la reproducción de archivos para esa cámara con el desplazamiento de rebobinado configurado.
* {ICON:quick_play} **Reproducción rápida (minirreproductor)**: reproduce los últimos 30 minutos directamente dentro del mosaico de la cámara sin salir de Live View ni abrir la ventana de archivo completa.
* {ICON:grid_1x1} **Modo 1:1**: muestra el vídeo en su resolución nativa de píxeles sin estirarlo.
* {ICON:zoom_in} **Acercar**: habilita el zoom de marquesina interactivo. Mantenga presionado `Shift` mientras arrastra para bloquear una proporción de 16:9. Mantenga presionado y arrastre el botón central del mouse para desplazarse por la vista ampliada.
* {ICON:zoom_out} **Restablecer zoom**: sale del zoom digital y restaura el fotograma completo de la cámara.
* {ICON:ptz} **Control PTZ**: Abre el D-pad de 8 direcciones en pantalla, el selector de velocidad (`1–7`), el zoom óptico (`+` / `−`), el controlador de arrastre y el botón de cierre (`×`) para cámaras Hikvision con capacidad PTZ.
* {ICON:speaker_unmute} **Silenciar audio**: Indica audio activo; haga clic para silenciar.
* {ICON:speaker_mute} **Activar audio**: Indica audio silenciado; haga clic para activar el sonido.

### Ventana de archivo de reproducción

**Barra superior:**
* {ICON:close} **Cerrar**: Cierra la ventana del Archivo de Reproducción.
* {ICON:pin} **Pin Bar**: bloquea la barra superior expandida o permite ocultarla automáticamente.
* {ICON:fullscreen} **Pantalla completa**: alterna el modo de pantalla completa.
* {ICON:sidebar} **Mostrar/Ocultar barra lateral**: alterna la barra lateral de la lista de cámaras y grabadoras.
* {ICON:timeline_show} / {ICON:timeline_hide} **Mostrar/Ocultar línea de tiempo**: alterna la línea de tiempo inferior y los controles de navegación.
* {ICON:video_folder} **Carpeta de videos**: abre la carpeta del sistema que contiene los clips MP4 descargados.
* {ICON:photo_folder} **Carpeta de instantáneas**: abre la carpeta del sistema que contiene las instantáneas guardadas.
* Botones de cuadrícula `1x1`, `1x2`, `2x1`, `2x2`: cambian la reproducción simultánea entre 1, 2 (horizontal/vertical) o 4 cámaras.

**Barra inferior y línea de tiempo:**
* {ICON:prev_day} **Día anterior**: salta a las grabaciones del día anterior.
* {ICON:calendar_select} **Selector de fecha (Calendario)**: Abre un calendario interactivo para elegir una fecha.
* {ICON:next_day} **Día siguiente**: salta a las grabaciones del día siguiente.
* {ICON:today} **Hoy**: regresa directamente a las grabaciones de hoy.
* {ICON:refresh_recordings} **Actualizar grabaciones**: borra el caché y vuelve a consultar la grabadora para detectar segmentos disponibles.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zoom de línea de tiempo**: establece el intervalo de línea de tiempo visible en 1 hora, 8 horas o 24 horas.
* {ICON:timeline_center} **Centrar línea de tiempo**: centra la vista de la línea de tiempo en el cabezal de reproducción actual.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Velocidad de reproducción**: Cambia entre velocidad 1x, 2x y 4x.
* {ICON:download} **Descargar**: abre la herramienta de exportación de grabaciones para guardar un clip en el disco.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Retroceder**: retrocede 60, 45 o 15 segundos.
* {ICON:play} / {ICON:pause} **Reproducir / Pausa**: Inicia o pausa la reproducción del archivo.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Saltar hacia adelante**: avanza 15, 45 o 60 segundos.

**Otros íconos de diagnóstico y control:**
* {ICON:calendar} **Calendario**: Acciones relacionadas con el calendario.
* {ICON:clock} **Hora**: Navegación horaria y selección de rango.
* {ICON:zoom} **Escala**: Ampliación de vistas y líneas de tiempo.
* {ICON:timeline_toggle} **Alternar línea de tiempo**: Visibilidad y actualización de la línea de tiempo.
* {ICON:trash} **Eliminar**: Elimina de forma segura grabadoras o diseños configurados.
* {ICON:warning} **Advertencia**: Avisos importantes del sistema y cuadros de diálogo de confirmación.

---

## 2. Instalación y lanzamiento

Los paquetes prediseñados para todas las plataformas compatibles se publican en [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Ventanas (x64)
* **Instalador:** Descargue y ejecute `KVision-windows-x64-setup.exe`.
* **Portátil:** Extraiga `KVision-windows-x64.zip` a cualquier carpeta y ejecute `kvision.exe`.

### ArchLinux/CachyOS/Manjaro (Pacman)
Para instalar desde el paquete prediseñado:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Esto instala la aplicación, el iniciador `.desktop` y las bibliotecas SDK de Hikvision en `/usr/lib/kvision`.

### Debian/Ubuntu (prediseñado `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora/RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux portátil (AppImage)
Haga ejecutable y ejecútelo (las actualizaciones delta se admiten a través del archivo `.zsync` adjunto):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Paquete plano de Linux
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Construyendo desde la fuente (Linux)
Si prefieres construir manualmente:

1. Instale las dependencias de compilación y tiempo de ejecución. En Arch Linux/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configurar con CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compilar:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Instalar:
   ```bash
   sudo cmake --install build
   ```

### Construyendo sobre Ubuntu/Debian (y derivados)

#### Opción A: Script de instalación rápida (recomendado)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opción B: Construcción manual paso a paso
1. Habilite el repositorio `universe` (requerido en Ubuntu 22.04/24.04 para paquetes multimedia Qt5) e instale las dependencias:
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
2. Configurar y construir:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Instalar:
   ```bash
   sudo cmake --install build
   ```

### Lanzamiento y banderas CLI útiles
Inicie KVision desde el menú de su aplicación o ejecutando:
```bash
kvision
```

Banderas de inicio comunes:
* `--full-screen` — comienza inmediatamente en modo de pantalla completa (también utilizado por el inicio automático de inicio de sesión).
* `-c, --config <path>` — utiliza un archivo de configuración personalizado `KVision.conf` / `KVision.ini`.
* `--verbose`: imprime registros de diagnóstico detallados en la consola (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — inicia el modo de demostración aislado con cámaras virtuales y simulación PTZ (no afecta su configuración real).
* `--auxiliary` — bandera interna utilizada al generar ventanas auxiliares de múltiples monitores.

Los comandos CLI sin cabeza (`kvision version`, `kvision status`, `kvision remote ...`) que se ejecutan sin un servidor de visualización están documentados en la [Sección 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Solución de problemas: visualización en vivo y transmisiones de video (Ubuntu/Debian)

#### Se detectan cámaras, pero los mosaicos muestran una pantalla negra o un signo de exclamación
1. **Faltan complementos de QtMultimedia en Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Sin `libqt5multimedia5-plugins`, Qt Quick `VideoOutput` no puede renderizar fotogramas decodificados.

2. **Protocolo de transporte RTSP (UDP bloqueado):**
   La mayoría de los enrutadores (especialmente con NAT/reenvío de puertos) y muchas grabadoras Hikvision bloquean los paquetes UDP. Abra **Grabadoras**, edite la grabadora y cambie **Transporte RTSP** de `Auto` o `UDP` a **`TCP`**.

3. **Requiere instalación completa (`sudo cmake --install build`):**
   No ejecute KVision directamente desde `build/` sin instalarlo. `sudo cmake --install build` copia las bibliotecas del SDK de Hikvision en `/usr/lib/x86_64-linux-gnu/kvision`, que es necesario para la reproducción de archivos.

4. **Pruebe la transmisión RTSP fuera de KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Si `ffplay` se reproduce correctamente con `-rtsp_transport tcp` mientras KVision muestra una pantalla negra, instale `libqt5multimedia5-plugins`.

5. **Prueba localmente con el simulador NVR integrado:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Agregue una grabadora en KVision usando IP `127.0.0.1`, puerto HTTP `17080`, puerto RTSP `17554`, usuario `admin`, contraseña `12345` y transporte `TCP`, luego haga clic en **Detectar cámaras** y guarde. Si aparecen gráficos de prueba con relojes en vivo, KVision funciona correctamente y el problema radica en la red o la configuración física del NVR.

### Solución de problemas de escala de pantalla (KDE Plasma)

Desde v2.4.4, KVision detecta y aplica automáticamente el escalado fraccional del escritorio (125%, 145%, 150%) configurado en KDE Plasma.

#### Soporte nativo de Wayland
Para un escalado y rendimiento óptimos en Wayland, instale `qt5-wayland` (Arch/Manjaro/CachyOS) o `qtwayland5` (Debian/Ubuntu/Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Anulación de escala manual
Para forzar un factor de escala específico (por ejemplo, **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Gestión de grabadoras NVR/DVR

Para configurar una grabadora Hikvision:
1. Abra el panel de opciones lateral y seleccione la pestaña **Grabadoras** (icono de servidor).
2. Ingrese la configuración de conexión del dispositivo:
   * **Dirección IP**: Dirección de red de la grabadora.
   * **Puerto SDK**: Puerto SDK de Hikvision (predeterminado `8000`).
   * **Puerto HTTP/ISAPI**: Puerto HTTP/ISAPI para detección de cámaras y comprobaciones de capacidad PTZ (predeterminado `80`).
   * **Puerto RTSP**: Puerto de transmisión de video RTSP (predeterminado `554`).
   * **Transporte RTSP**: `TCP`, `UDP` o `Auto` (se recomienda `TCP`).
   * **Nombre de usuario**: nombre de usuario del registrador (por ejemplo, `admin`).
   * **Contraseña**: Contraseña de la grabadora.
   * **Clave de transmisión (BETA, opcional)**: para grabadoras con Hikvision *Stream Encryption* habilitado, ingrese el código de verificación que distingue entre mayúsculas y minúsculas (incluye un interruptor para mostrar/ocultar). Habilita el descifrado AES-128 para visualización en vivo (a través de SDK), reproducción de archivos, miniaturas y descargas MP4 descifradas sobre la marcha. Debido a que el vídeo cifrado se decodifica en la CPU en lugar de en la GPU, deje este campo vacío para grabadoras no cifradas.
   * **Desactivar alternancia de PTZ**: oculta los controles de PTZ para todos los canales de esta grabadora (útil para DVR analógicos con cámaras fijas).
3. Haga clic en **Conectar** (o **Guardar**).
4. KVision detecta automáticamente cámaras (canales) activos y las agrega a la lista de grabadoras.
5. **Acciones codificadas por colores y restauración del diseño del NVR**: Los botones de acción de la tarjeta grabadora están codificados por colores para un escaneo rápido. Si se eliminó el diseño de cuadrícula preestablecido de una grabadora, haga clic en **Restaurar diseño de NVR** para recrearlo (se desactiva automáticamente cuando ya existe un diseño, incluidos los ocultos).
6. **Ventana de lista de cámaras (`NvrCamerasWindow`)**: haga clic en el icono del monitor en una tarjeta de grabadora para abrir la lista de cámaras en mosaico. Desde aquí puedes:
   * **Generar miniaturas**: recupera instantáneas de fondo de subtransmisiones para que puedas reconocer las cámaras rápidamente.
   * **Deshabilitar canales NVR/DVR inactivos**: use alternancia por canal o masiva (*Seleccionar/deseleccionar todo*, *Mostrar canales deshabilitados*). Los canales deshabilitados se omiten en la barra lateral de Archivo (omitiendo consultas innecesarias de retención y movimiento), Búsqueda de cámara, generación de miniaturas por lotes, *Agregar todos los canales* y tamaño de cuadrícula preestablecido de NVR mientras se conservan los nombres personalizados durante el redescubrimiento.
   * **Desactivar PTZ por cámara**: alternancia rápida para ocultar los controles PTZ para un canal individual.
   * **Ajuste de video por cámara (`Fill` / `Fit` / `Stretch`)**: ícono de alternancia de un solo mosaico y acción masiva para cámaras seleccionadas.
   * **Asignar cámaras (Arrastrar y soltar o Hacer clic y asignar)**: arrastre cualquier mosaico de cámara directamente a una ventana gráfica o seleccione una ventana gráfica y haga clic en el botón verde **+**.
   * **Cambiar el nombre de las cámaras localmente**: haga clic en el ícono de lápiz para asignar un alias local sin cambiar el NVR (haga clic en **Restablecer** para restaurar el nombre predeterminado).
7. **Punto de estado de inicio de sesión del SDK**:
   * **Verde (INICIAR SESIÓN)**: Sesión activa del SDK de Hikvision (necesaria para PTZ, reproducción de archivos y descargas).
   * **Rojo (NO INICIAR SESIÓN)**: No hay sesión de SDK activa. Las transmisiones en vivo RTSP sin cifrar aún funcionan de forma independiente (los canales `streamKey` cifrados requieren SDK).
8. **Monitoreo del estado de salud de NVR (`NvrStatusDialog`)**: KVision sondea las grabadoras en segundo plano para detectar errores de conexión/inicio de sesión, sobrecarga de CPU (>85%), fallas de hardware, HDD/S.M.A.R.T. errores, unidades sin formato y unidades llenas sin sobrescritura de bucle. Se puede acceder al estado desde la barra superior y la interfaz de usuario web, con silenciamiento de alerta por grabadora y manual **Verificar ahora**.
9. **Eliminación de una grabadora**: Haga clic en el ícono de papelera rojo y complete la confirmación de dos pasos (*Confirmar eliminación de NVR* -> *¡Advertencia!*). KVision cierra sesión, elimina la configuración de la grabadora y limpia sus cuadrículas preestablecidas generadas automáticamente.

---

## 4. Vista en vivo y superposiciones de ventanas gráficas

La ventana principal muestra transmisiones de video en vivo:
* **Camera Grid**: muestra transmisiones RTSP o transmisiones directas del SDK de Hikvision simultáneamente.
* **Selección de calidad de transmisión**: haga clic derecho en un mosaico para elegir **Transmisión principal** (calidad más alta) o **Transmisión secundaria** (menor ancho de banda y carga). También puede cambiar todas las cámaras *Auto* globalmente en *Configuración → Decodificación y Calidad*.
* **Ajuste de vídeo y relación de aspecto (`Stretch` / `Fit` / `Fill`)**: controla cómo las transmisiones de la cámara llenan sus mosaicos en tres niveles:
  * **Globalmente** en *Configuración → Interfaz de usuario* y *Herramientas de diseño y cuadrícula*.
  * **Por cámara** en *Cámaras grabadoras*.
  * **Por ventana gráfica** mediante el clic derecho en el submenú **Relación de aspecto**, *Configuración de ventana gráfica* o *Herramientas de diseño y cuadrícula* (con un botón **Restablecer ventanas gráficas** para borrar las anulaciones manuales de ventana gráfica sin afectar la configuración de la cámara a nivel de grabadora).
* **Búsqueda de cámara (`Ctrl+F` / `Ctrl+S`)**: busque en todas las grabadoras y diseños por nombre o IP. Al hacer clic en un resultado, se salta a su vista y se resalta el mosaico; También puede arrastrar un resultado directamente a cualquier ventana gráfica.
* **Alternancia rápida de pantalla completa (doble clic)**: haga doble clic en cualquier mosaico de la cámara para maximizarlo a pantalla completa; haga doble clic nuevamente para restaurar la cuadrícula.
* **Ocultar automáticamente la barra superior**: fije u oculte automáticamente la barra superior (altura del disparador configurable en px, retraso de ocultación en ms y transparencia del fondo en *Configuración → Interfaz de usuario*).
* **Ventanas auxiliares y de monitores múltiples**: abra ventanas auxiliares independientes mediante `Ctrl+N` o **Nueva ventana** (límite `0–3`). KVision recuerda el monitor de destino de cada ventana (coincidente por número de serie, nombre de salida, modelo o índice, incluido Linux Wayland / KDE KWin / GNOME), dimensiones normales, posición, estado (`windowed`/`maximized`/`fullscreen`), lista de ventanas auxiliares abiertas y el último diseño cargado de cada ventana auxiliar durante los reinicios. Al hacer clic en **Restablecer las posiciones de las ventanas a las predeterminadas** se mueve la ventana principal y todas las ventanas auxiliares abiertas nuevamente al monitor principal simultáneamente sin interrumpir las transmisiones en vivo.

### Superposiciones de control de ventanas gráficas
En la esquina inferior derecha de cada mosaico de cámara (siempre visible o al pasar el mouse, según la configuración de la interfaz de usuario) se encuentra una **barra de acción segmentada unificada** (con transparencia de fondo ajustable) que contiene hasta seis controles. La esquina superior izquierda también puede mostrar el estado de la conexión y una **insignia de decodificación de GPU/CPU** (con controlador opcional y detalles de VRAM estimados).

1. **Icono de cámara (instantánea)**: captura un cuadro JPEG de resolución nativa (calidad 98) directamente desde el decodificador y parpadea en naranja (`#ff7a00`) durante 1 segundo.
2. **Icono de reproducción (Archivo)**: Abre `PlaybackWindow` para esa cámara comenzando en el desplazamiento de rebobinado configurado (*Configuración → Reproducción*).
3. **Icono de flecha curva (reproducción rápida/minirreproductor)**: reproduce los últimos 30 minutos directamente dentro del mosaico de la cámara sin salir de Live View.
   * **Controles**: Reproducir/Pausa, marca de tiempo y desplazamiento relativo (por ejemplo, `-12:34`), control deslizante de línea de tiempo interactivo con segmentos de grabación verde azulado, cambio de velocidad (`1x`, `2x`, `4x`) y botón de cierre (`✕`).
   * **Zoom y panorámica**: el zoom de marquesina interactivo completo y la panorámica con el botón central funcionan dentro del minirreproductor.
4. **Icono 1:1 (escala nativa)**: muestra el video píxel por píxel en su resolución nativa sin estirarlo (resaltado en verde azulado brillante cuando está activo).
5. **Icono de lupa (zoom interactivo)**: arrastre un rectángulo para ampliar digitalmente una región:
   * **Zoom proporcional**: Mantenga presionada la tecla **Shift** mientras arrastra para bloquear una relación de aspecto de 16:9.
   * **Pan Zoom**: Mantenga presionado el **botón central del mouse** y arrastre para desplazarse alrededor de la imagen ampliada (en vivo, archivo y minirreproductor).
   * **Restablecer**: haga clic en la lupa menos con borde rojo para volver al fotograma completo.
6. **Icono de cuatro flechas (control PTZ)**: se muestra solo en canales compatibles con PTZ (sondeo automático a través de ISAPI `PTZCtrlProxy` / `PTZCtrl`; permanece visible si no se pueden determinar las capacidades). Se puede desactivar por grabador o por cámara. Haga clic para alternar el panel PTZ en pantalla:
   * **Pad direccional de 8 direcciones**: manténgalo presionado para desplazarse/inclinarse/moverse en diagonal; suelte para parar.
   * **Selector de velocidad (centro)**: `1–7` (por defecto `4`). Haga clic izquierdo más rápido, haga clic derecho más lento.
   * **+ / −**: Acercar/alejar el zoom óptico mientras se mantiene presionado.
   * **Arrastrar controlador y botón Cerrar**: arrastre el controlador de agarre de la esquina para reposicionar el pad (haga doble clic para restablecer). Haga clic en el botón circular de cierre (`×`) en la esquina superior derecha para detener el movimiento, ocultar el teclado y devolver el foco del teclado a la ventana gráfica.
   * **Teclado**: las teclas de flecha se desplazan/inclinan mientras se mantienen en pantalla completa, diseño 1x1 o cuando el panel PTZ está abierto (`Esc` cierra el panel en la vista de cuadrícula). El movimiento se detiene automáticamente al perder el enfoque, cambiar de fuente o salir de la pantalla completa.

---

## 5. Diseños de pantalla, ajustes preestablecidos y barra de herramientas

Administre diseños guardados en la pestaña **Preajustes** (icono de estrella):
* **Cree nuevos ajustes preestablecidos**: agregue diseños personalizados con cualquier número de columnas/filas (por ejemplo, 2x2, 3x3, 4x4).
* **Color de insignia personalizado y modo de decodificación**: Asigne un color de insignia personalizado y anule **Decodificación de video (`Default` / `GPU` / `CPU`)** por diseño.
* **Asignar e intercambiar cámaras**: arrastre cámaras desde *Cámaras grabadas* o *Búsqueda de cámara* a cualquier ventana gráfica (o seleccione un mosaico y haga clic en **+**). Arrastre una ventana gráfica sobre otra para intercambiarlas, o haga clic con el botón derecho en **Intercambiar ventanas gráficas**.

### Controles de la barra de herramientas superior
1. **Cerrar ventana (rojo ✕)**: solicita confirmación de salida.
2. **Barra de pines**: bloquea la barra superior visible o habilita la ocultación automática.
3. **Pantalla completa**: alterna el modo de pantalla completa.
4. **Minimizar**: Minimiza la ventana y restaura su estado anterior.
5. **OPCIONES**: Abre el panel lateral izquierdo (grabadores, diseños, grupos, configuraciones, importación/exportación, registro de cambios, acerca de).
6. **NUEVA VENTANA**: Abre una ventana auxiliar de múltiples monitores.
7. **BÚSQUEDA**: abre la búsqueda de cámara (`Ctrl+F` / `Ctrl+S`).
8. **ESTADO DEL NVR**: Indicador de salud verde o rojo intermitente abriéndose `NvrStatusDialog`.
9. **ARCHIVO**: Abre la ventana Archivo de reproducción.
10. **MANUAL**: Abre esta ventana de documentación.
11. **ESTADÍSTICAS**: alterna el panel izquierdo de Estadísticas del sistema.
12. **Bloquear cuadrícula (candado)**: bloquea las dimensiones de la cuadrícula contra cambios accidentales.
13. **Botones de tamaño de cuadrícula (1x1 a 9x9)**: cambia entre 1 y 81 mosaicos simultáneos.
14. **Más opciones (Menú de hamburguesas)**: Abre `Layout & Grid Tools`.
15. **Botones preestablecidos/ver y grupo**: botones de diseño y grupo renderizados dinámicamente.

### Herramientas de diseño y cuadrícula (`ToolsWindow`)
El `ToolsWindow` actualizado muestra el encabezado de la vista activa, admite pantalla completa para ventanas auxiliares y se cierra con `Esc`:
1. **Panel de herramientas de desbloqueo**: palanca de seguridad que evita ediciones accidentales.
2. **División de cuadrícula personalizada (`F2` / Mantener)**: Mantenga presionado un botón de tamaño de cuadrícula o selecciónelo y presione **`F2`** para reprogramarlo con una división asimétrica personalizada (por ejemplo, `2x3`, `1x4`).
3. **Relación de geometría**: Fuerza la geometría de la cuadrícula **16:9** o **4:3**.
4. **Ajustar y restablecer ventanas gráficas de video**: Selector `Stretch` / `Fit` / `Fill` integrado y botón **Restablecer ventanas gráficas**.
5. **Modo de decodificación por diseño**: cambia el diseño activo entre *Predeterminado*, *GPU* y *CPU*.
6. **Bloqueo de cuadrícula y operaciones de celda**: alternar bloqueo de cuadrícula sincronizado, **Fusionar celdas resaltadas** y **Dividir celda seleccionada**.

### Grupos de diseño, cajas de muelle plegables y ordenación mediante arrastrar y soltar
El editor de **Grupos de diseño** rediseñado presenta un diseño de dos columnas con una **vista previa en vivo de la barra superior**, ordenación mediante arrastrar y soltar, separadores y opciones claras para **Oculto/Solo grupo/En la barra**.

#### Crear, cambiar el nombre y eliminar grupos
1. Abra Opciones (**{ICON:options}**) y seleccione **Grupos de diseño** (debajo de **Preajustes**).
2. Escriba un nombre en **Nuevo nombre de grupo...** y haga clic en **Crear grupo** (o presione **Entrar**).
3. Haga clic en el campo del nombre del grupo para cambiarle el nombre y confirme con **Intro**.
4. El ícono de la papelera elimina solo el grupo (los diseños permanecen intactos). **Disolver grupo** elimina todos los grupos a la vez.

#### Asignación de diseños y "Mostrar también como desagrupados"
* Cualquier diseño (**Personalizado**, **Vista NVR** o **Cuadrícula NVR**) puede pertenecer a uno o más grupos.
* Al habilitar **Mostrar también como desagrupado** se mantiene un botón independiente para ese diseño en la barra superior además de su membresía en el grupo.

#### Botón contraído versus cuadro expandido
* **Contraído**: coincide con la altura de un botón de vista estándar y muestra el nombre del grupo en mayúsculas (más el nombre de la vista activa debajo cuando una vista de miembro está activa).
* **Ampliado**: se anima suavemente en un contenedor con borde con un icono de alfiler, una flecha para contraer (`▾`) y botones para todas las vistas asignadas.

#### Fijar y "Contraer de forma predeterminada" ({ICON:pin})
* **Fijado verticalmente (desactivado)**: permanece expandido hasta que se contrae manualmente.
* **Contraído de forma predeterminada (activado)**: se contrae automáticamente al hacer clic afuera, salir de la barra superior, ocultar la barra superior o expandir otro grupo de contraer automáticamente.

#### Orden de arrastrar y soltar y separadores de salto de línea (`↵`)
* Arrastre los mosaicos horizontalmente en **orden de barra superior** para organizar vistas desagrupadas, grupos y separadores.
* Haga clic en **Agregar separador** para insertar un marcador `↵ New line` (divide las filas cuando se expanden los grupos adyacentes).
* Todos los cambios se sincronizan en vivo entre las ventanas principal y auxiliar sin interrumpir las transmisiones de video.

---

## 6. Panel de estadísticas del sistema (Estadísticas del sistema)

Se desliza desde el borde izquierdo de Live View para monitorear el estado de la computadora y la carga de aplicaciones:
* **Gráficos de dos líneas (sistema total frente a KVision)**:
  * **CPU**: uso general de la CPU del sistema junto con el uso de la CPU del proceso propio de KVision.
  * **GPU/VRAM**: Carga del núcleo de la tarjeta gráfica y uso de VRAM (sistema total frente a KVision), además de ranuras de GPU activas. Admite GPU dedicadas (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) y **GPU integradas** (Intel `i915`/`xe`, AMD APU, memoria GPU compartida de Windows).
  * **RAM**: Uso de memoria de `kvision` y procesos secundarios.
  * **Red**: tasa de bits entrante real en todas las sesiones activas en vivo, de archivo y de descarga.
* **Multiproceso (`StatsWorker`)**: la recopilación de datos se ejecuta en un hilo dedicado para evitar caídas de cuadros de video.
* **Alternar pin**: haga clic en **Mantener abierto** (icono de pin) para bloquear el panel expandido.

---

## 7. Reproductor de archivo de reproducción

Ábralo a través del ícono de reproducción/archivo en cualquier cámara o grabadora para revisar grabaciones Hikvision sincronizadas en múltiples canales.

### Línea de tiempo y controles:
* **Desplazamiento de rebobinado configurable**: Al abrir la reproducción del archivo desde Live View se retrocede según el desplazamiento configurado en *Configuración → Reproducción* (`playbackOffsetSeconds`).
* **Intervalo de línea de tiempo predeterminado configurable**: establece la duración de la línea de tiempo visible predeterminada (`playbackTimelineHours`) en *Configuración → Reproducción*.
* **Pausar cuadrículas grandes en archivo**: habilite `pauseLargeGridsOnArchive` (con un umbral de cámara) para pausar cuadrículas en vivo pesadas mientras revisa el material de archivo.
* **Navegación y zoom**: arrastre la línea de tiempo hacia la izquierda o hacia la derecha con el mouse y haga zoom suavemente con la rueda de desplazamiento.
* **Atajos de zoom rápido**: Botones redondos **1h**, **8h** y **24h** más el icono **Centro (cruz)**.
* **Navegación por fecha**: **<** (previous day), **>** (día siguiente), **Calendario**, **Actualizar** (borra el caché y vuelve a consultar) y **Hoy**.
* **Saltos de velocidad y VCR**: velocidades de reproducción **1x**, **2x**, **4x** y botones de salto de **15**, **45**, **60** segundos.
* **Barras de disponibilidad y seguimiento automático**: las barras de colores muestran segmentos grabados en el disco. El cabezal de reproducción rojo recibe un seguimiento continuo y se centra automáticamente al salir de la vista (se detiene mientras se arrastra manualmente).

### Barra lateral de cámara de archivo
Enumera todos los canales activos (no deshabilitados) en las grabadoras configuradas:
* **Agregar e intercambiar (arrastrar y soltar o hacer clic)**: haz clic en un canal (o en su botón **+**) o arrástralo a cualquier ranura de jugador sin interrumpir a los jugadores en ejecución. Arrastra jugadores entre tragamonedas para intercambiarlos.
* **Menú contextual**: haga clic derecho en una ranura para cambiar la transmisión principal/secundaria o cerrar el reproductor.

---

## 8. Descarga de grabaciones (descargador)

Exporte los rangos de grabación seleccionados directamente a MP4 desde la ventana Archivo de reproducción:
1. Haga clic en el icono de descarga (flecha hacia abajo) de la cámara.
2. Seleccione el rango de tiempo de inicio y finalización.
3. Elija la ruta de destino.
4. Haga clic en **Descargar**.

### Funciones de descarga avanzadas:
* **Descarga de segmentos secuenciales (partes de 1 GB)**: divide automáticamente rangos largos en segmentos de ~1 GB y los descarga/remuxiza secuencialmente a través de archivos temporales `.pspart` en `.mp4`.
* **Descifrado sobre la marcha (Stream Encryption BETA)**: Las grabadoras con un `streamKey` configurado descifran y generan automáticamente archivos `.mp4` reproducibles.
* **Carpeta de descarga temporal personalizada (`Default` / `Custom`)**: elija un directorio dedicado para archivos temporales `.pspart` en *Configuración → Guardar*: ideal para unidades USB, recursos compartidos NAS o carpetas sincronizadas en la nube.
* **Visualización del progreso general**: muestra tanto el progreso de la pieza actual como el porcentaje general en todos los segmentos.
* **Limpieza de IP de nombre de archivo**: elimina automáticamente las direcciones IP de la grabadora de los nombres de archivos de vídeo e instantáneas (por ejemplo, `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Configuración avanzada y personalización en la ventana de opciones

La barra lateral de Opciones está organizada en pestañas principales y subpestañas claras (*Detalles de la ventana gráfica* y *Herramientas de diseño y cuadrícula* se abren contextualmente haciendo clic con el botón derecho o el menú de hamburguesa):

### 1. Grabadoras (icono del servidor)
Administrador de conexión completo de Hikvision NVR/DVR que incluye puertos SDK/HTTP/RTSP, Stream Key, alternancia de PTZ, restauración de diseño y administración de cámara con alternancia de canales inactivos (consulte la Sección 3).

### 2. Presets/Vistas (Icono de estrella)
Cree diseños de cuadrícula guardados, reordene mediante **arrastrar y soltar**, alterne la visibilidad de la barra superior, elija un **color de insignia** y anule la **Decodificación de video (`Default` / `GPU` / `CPU`)** por diseño.

#### 2a. Grupos de diseño (en Presets)
Editor de dos columnas con vista previa en vivo de la barra superior: grupos enmarcados plegables, **contraído de forma predeterminada**/valores predeterminados de pin, separadores de **salto de línea** (`↵`), *oculto/solo grupo/en la barra* y ordenamiento mediante arrastrar y soltar (consulte la Sección 5).

### 3. Configuración (icono de engranaje)
* **Generalidades**:
  * **Permitir ejecutar múltiples instancias de aplicaciones** (modo de instancia única de forma predeterminada).
  * **Límite de ventana auxiliar** (`0–3`).
  * **Recuerde las posiciones de las ventanas, los monitores y las ventanas abiertas después del reinicio** (`rememberWindowPlacement`).
  * **Recuerde la vista cargada en ventanas auxiliares después del reinicio** (`rememberAuxiliaryLayouts`).
  * **Restablecer las posiciones de las ventanas a las predeterminadas**: mueve la ventana principal y todas las ventanas auxiliares abiertas al monitor principal sin interrumpir las transmisiones en vivo.
  * **Genere registros de diagnóstico completos** (`kvision_diagnostic.log`): también se puede alternar en vivo sin reiniciar desde la WebUI.
  * **Buscar actualizaciones automáticamente** (cada 12 horas), **Silenciar el brillo de actualización pulsante** y **Canal de actualización personalizado** (`updateChannel`).
* **Estación de cámara**:
  * **Evita que la computadora entre en suspensión mientras KVision está abierto** (habilitado de forma predeterminada).
  * **Evita que la pantalla se ponga en blanco y el protector de pantalla mientras KVision está abierto** (habilitado de forma predeterminada; en Linux, vuelve a adquirir inhibidores de D-Bus automáticamente si los servicios de escritorio se inician tarde o se reinician).
  * **Inicie KVision en pantalla completa cuando inicio sesión** (inicio automático de Linux XDG fuera de Flatpak; clave de registro de Windows `HKCU\...\Run`; deshabilitado de forma predeterminada).
* **Audio**:
  * **Desactiva el audio por completo**.
  * **Maximizar la cámara a pantalla completa no activa el silencio**.
* **Monitoreo de estado de NVR (`NvrMonitoring`)**:
  * Alternadores individuales para errores de inicio de sesión/fuera de línea, sobrecarga de CPU (>85%), fallas de hardware de la grabadora, errores de HDD, unidades sin formato y unidades llenas sin sobrescritura de bucle.
* **Reproducción**:
  * Desplazamiento de rebobinado predeterminado (`playbackOffsetSeconds`), intervalo de línea de tiempo predeterminado (`playbackTimelineHours`) y **Pausar la vista en vivo en cuadrículas grandes cuando el archivo está abierto** (`pauseLargeGridsOnArchive` + umbral).
* **Guardando**:
  * Ruta de instantáneas predeterminada, ruta de grabaciones predeterminada y **Carpeta de descarga temporal (`Default` / `Custom`)** para archivos `.pspart`.
* **Configuración de medios del sistema (FFmpeg)**:
  * Opciones globales de FFmpeg predeterminadas para cámaras nuevas (recomendado: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) y el botón **Actualizar todas las cámaras**.
  * > [!CONSEJO]
  * > En configuraciones anteriores, cambie `-analyzeduration 0` a `-analyzeduration 100000` (0,1 s) para que las cámaras sin pistas de audio no se detengan durante el tiempo de espera de 5 segundos de FFmpeg.
  * `-fflags nobuffer` reduce la latencia pero puede tartamudear en enlaces inestables; `-flags low_delay` acelera el renderizado, pero puede emborronar las secuencias de fotogramas B en cámara rápida.
  * Marque **"Ignorar la configuración global de FFmpeg"** en un cuadro de diálogo de Configuración de ventana gráfica individual para excluir ese mosaico de las actualizaciones masivas.
* **Idioma**: predeterminado del sistema más **22 idiomas adicionales** (23 idiomas en total).

#### 3a. Interfaz de usuario (en Configuración)
* **Configuración del menú contextual (9 alternancias)**: Habilitar el menú contextual, Permitir el intercambio de ventanas gráficas, Habilitar *Quitar cámara*, Habilitar *Cambiar nombre*, Permitir cambiar la configuración de las ventanas gráficas, Habilitar *Selección de transmisión*, Permitir cambiar la relación de aspecto de las ventanas gráficas (*Ajuste de video*), Habilitar fusionar y dividir ventanas gráficas y Habilitar *Agregar cámara*.
* **Video Fit**: Modo global `Stretch` / `Fit` / `Fill` y botón **Restablecer ventanas gráficas**.
* **Superposiciones de ventana gráfica**: estado del canal (arriba a la izquierda), información de la cámara (abajo a la izquierda), **detalles de decodificación en la insignia**, íconos de control solo al pasar el mouse, campos de información solo al pasar el mouse, **tamaño de fuente de la insignia de la ventana gráfica (`viewportBadgeFontSize`)** y **transparencia de fondo de la barra de acción y volumen (`0%–100%`)**.
* **Comportamiento de la ventana y la barra superior**: muestra la barra superior de forma predeterminada, **altura del disparador al pasar el mouse (px)**, **oculta demora (ms)**, **transparencia del fondo de la barra superior (`0%–100%`)**, oculta el cursor del mouse en pantalla completa y **deshabilita la animación de zoom de la ventana gráfica**.

#### 3b. Decodificación y calidad (en Configuración)
La aceleración de hardware es **estrictamente opcional**: KVision utiliza de forma predeterminada la decodificación de CPU:
* **Decodificación de vídeo (GPU/CPU)**:
  * Modo global: `CPU` (predeterminado) o `Auto (GPU)`.
  * Umbral de cámara de diseño automático (`maxGpuStreams`) y **límite de ranura de GPU concurrente compartido (`1–64`, `maxGpuSlots`)** en todas las ventanas (los cambios en vivo se reequilibran sin problemas después de 300 ms).
  * **Prioridad de pantalla completa** y **protección de seguridad VRAM/RAM** automática (NVML, Linux DRM sysfs, Windows DXGI) con un disyuntor de controlador de 30 segundos e indicador de estado `VRAM limit`.
  * **Permitir decodificación de GPU en ventanas auxiliares** y **Mostrar detalles de decodificación en la insignia de la ventana gráfica**.
  * Anulaciones por diseño (*Predeterminado/GPU/CPU*).
* **Perfil de rendimiento (hardware débil)** (independiente de la decodificación de CPU/GPU):
  * **Normal (completo)**: resolución nativa, escalado suave, FPS sin límite (predeterminado).
  * **Eco (Suave)**: Límite de FPS de cuadrícula configurable (`5 / 8 / 10 / 12 / 15`), salto de fotograma B, reducción de escala inteligente de transmisiones más anchas que `960 px` a `640 px` (sin modificar las subtransmisiones regulares) y suavizado de cuadrícula deshabilitado.
  * **Ultra-Eco (fotogramas clave)**: fotogramas clave solo en cuadrículas con más de 4 cámaras.
  * La calidad nativa completa y los FPS se restauran automáticamente en pantalla completa, modo 1:1 y reproducción rápida.
* **Pausar la decodificación y renderizado de video cuando la ventana está minimizada**: pausa por ventana en Windows, X11 y Wayland/KWin mientras mantiene activas las conexiones RTSP.
* **Transmisión global de cámaras**: cambia todas las cámaras *automáticas* globalmente entre `Auto`, `Main stream` y `Sub-stream` (las cámaras fijadas manualmente mantienen su elección).

#### 3c. Control remoto: LAN WebUI (en Configuración)
Panel de control web de red local integrado (**deshabilitado de forma predeterminada**):
* **Protocolo y seguridad**: El valor predeterminado es **HTTPS (TLS 1.2+)** con un certificado autofirmado generado automáticamente (o personalizado `.crt`/`.key`), autenticación HTTP Digest, nombre de estación de trabajo configurable y puerto (predeterminado `8787`).
* **Capacidades de la interfaz de usuario web**:
  * Controles por ventana para la ventana principal y cada ventana auxiliar (cambio de diseño, pantalla completa, abrir/cerrar ventanas auxiliares, superposición de **identificación de monitores** de 3 segundos, alternancia de persistencia de ubicación/vista, restablecimiento de posiciones de ventana).
  * **Vista previa de cuadrícula en vivo**: Admite hasta `9×9` (81 cámaras), instantáneas bajo demanda que conservan la relación de aspecto y `Video fit` y una opción para **Ocultar insignias**.
  * GPU/CPU remota, límites de ranuras, perfil de rendimiento, tamaño de fuente de la insignia, superposición y controles del menú contextual.
  * Gráficos de estadísticas de doble línea en tiempo real (CPU/GPU/VRAM/RAM/red).
  * **Modal de estado de NVR** (detalles del error, silencio por grabadora, *Verificar ahora*).
  * **Administrador de copias de seguridad (`ConfigBackup`) y exportación/importación**: descubre `backups/` y `KVision.conf.bak`, crea nuevas copias de seguridad (`0600`), admite la restauración e importación del lado del host local con una **copia de seguridad obligatoria** y una **confirmación doble**. Las descargas requieren **HTTPS** y ofrecen **sin contraseñas** (eliminación de contraseñas/hashes de WebUI, contraseñas de NVR, `streamKey` y credenciales de URL RTSP) o **completas** (después de una advertencia de seguridad).
  * **Alternancia de registro de diagnóstico** en vivo y descarga de registros, **visor de registros de auditoría** de solo lectura, verificación de actualizaciones y reinicio remoto.
* **Control de acceso IP (escritorio/solo CLI, denegación predeterminada)**: permite redes LAN privadas (RFC 1918) y localhost de forma predeterminada. Admite IP individuales, subredes CIDR y rangos de IPv4 (la lista bloqueada siempre anula la lista permitida), un probador de IP en vivo, advertencias públicas/comodín e IP bloqueadas recientemente con un solo clic *+ Permitir*.
* **Registro de auditoría de 30 días (`remote_audit.jsonl`)**: Registro persistente solo para el propietario de inicios de sesión, bloqueos, IP bloqueadas, eventos del servidor y acciones de WebUI con filtrado de categorías (*Todos/Inicios de sesión/Acciones/Bloqueados*) y búsqueda. La retención (`30` días predeterminados, rango `1–3650`) se puede editar intencionalmente solo a través de `KVision.conf` o CLI.

### 4. Importar/Exportar (icono de copia de seguridad)
Transfiera configuraciones completas (`KVision.conf` / `KVision.ini`) entre Linux y Windows con desinfección automática de rutas, limpieza de rutas de certificados TLS/carpetas incompatibles, una copia de seguridad de seguridad antes de la importación e información de ruta de archivo de configuración activa.

### 5. Registro de cambios (icono de documento/reloj)
Historial de lanzamientos interactivo de versiones de KVision, nuevas funciones y correcciones de errores.

### 6. Acerca de (icono de información)
Información de la versión, créditos del autor, crédito original de `cctv-viewer`, enlaces de GitHub/soporte y enlaces a scripts de repositorio útiles en `tools/`.

---

## 10. Atajos de teclado y controles del mouse

### Atajos de teclado:
| Tecla/atajo | Acción |
|---|---|
| **F** / **F11** | Alternar el modo de pantalla completa. |
| **METRO** | Silenciar/reactivar audio (cámara activa con audio). |
| **Espacio** | Reproducir/Pausar en la ventana Archivo de reproducción. |
| **Alt + 1** a **Alt + 9** | Cambie al índice de preajuste/diseño del 1 al 9. |
| **Alt + Flecha izquierda** | Cambia al diseño/preajuste anterior. |
| **Alt + Flecha derecha** | Cambie al siguiente preajuste/diseño. |
| **Teclas de flecha (arriba/abajo/izquierda/derecha)** | Navegue por la selección activa entre ventanas gráficas de la cámara. |
| **Mayús + teclas de flecha** | Seleccione varias ventanas gráficas adyacentes (por ejemplo, para fusionar celdas). |
| **Ctrl + F** / **Ctrl + S** | Abra/alterne la búsqueda de cámara. |
| **Ctrl + N** | Abra una nueva ventana auxiliar. |
| **Ctrl + Q** | Salga de KVision (con mensaje de confirmación). |
| **F2** | Edite la división de cuadrícula personalizada en *Herramientas de diseño y cuadrícula*. |
| **+** / **-** | Acercar/alejar el zoom óptico (cámaras Hikvision con capacidad PTZ). |
| **Teclas de flecha** (pantalla completa / 1x1 / teclado PTZ abierto) | Cámaras Hikvision con capacidad de giro/inclinación PTZ mientras se sostiene; suelte para parar. |
| **Mayús** (arrastrar marquesina) | Bloquee la relación de aspecto 16:9 durante el zoom interactivo. |
| **Esc** | Salga de la pantalla completa/cierre los cuadros de diálogo activos, cierre el panel PTZ, *Opciones/Configuración*, *Cámaras grabadoras* o *Herramientas de diseño y cuadrícula*. |

### Interacción del ratón:
* **Botón izquierdo del ratón**:
  * **Haga doble clic** en un mosaico de cámara para maximizarlo a pantalla completa; haga doble clic nuevamente para restaurar la cuadrícula.
  * Arrastre la línea de tiempo en Playback Archive para una navegación fluida.
* **Botón central del ratón (hacer clic con la rueda y arrastrar)**:
  * Panorámica de vídeo con zoom digital (en vivo, archivo y minirreproductor).
* **Botón derecho del ratón (Menú contextual)**:
  * Abre acciones rápidas para el mosaico en el que se hizo clic (eliminar, cambiar el nombre, agregar cámara, selección de transmisión principal/secundaria, relación de aspecto, fusionar/dividir, configuración de ventana gráfica).
* **Rueda de desplazamiento del ratón**:
  * Haga zoom en la línea de tiempo en Playback Archive.

---

## 11. Toma de instantáneas y configuración de rutas

Capture instantáneas de alta calidad desde cualquier ventana gráfica en Vista en vivo o Archivo de reproducción.

### Tomar instantáneas:
1. Haga clic en el icono de la cámara superpuesto en la esquina inferior derecha de cualquier ventana gráfica.
2. El fotograma se guarda como JPEG (calidad 98, prácticamente sin pérdidas).
3. El icono de la cámara parpadea en naranja (`#ff7a00`) durante 1 segundo para confirmar.
4. **Resolución completa**: las instantáneas de archivo se capturan con la resolución completa del decodificador nativo de la transmisión, independientemente del tamaño del mosaico o la escala de visualización.

### Guardar configuraciones de ruta:
1. Vaya a **Configuración** (icono de engranaje).
2. En **Guardando**, configure:
   * **Ruta de instantáneas predeterminada**: Carpeta para instantáneas (la carpeta predeterminada es la Imágenes del sistema operativo, por ejemplo, `Pictures/CCTV`).
   * **Ruta de grabación predeterminada**: Carpeta para clips MP4 descargados (la carpeta de videos del sistema operativo está predeterminada, por ejemplo, `Videos/CCTV`).
   * **Carpeta de descarga temporal (`Default` / `Custom`)**: Carpeta para archivos temporales `.pspart` creados durante las exportaciones MP4.
3. Al hacer clic en `...` se abre el selector de carpetas del sistema operativo nativo.
4. **Comportamiento del botón del navegador**: se abre en la ruta configurada si existe; de lo contrario, vuelve a su directorio de inicio.

### Configuración de la interfaz de usuario (UI):
1. Vaya a **Configuración → Interfaz de usuario**.
2. Personalice las superposiciones de mosaicos y la legibilidad:
   * **Mostrar el estado del canal en la esquina superior izquierda** (habilitado de forma predeterminada).
   * **Mostrar información de la cámara en la esquina inferior izquierda** (habilitado de forma predeterminada).
   * **Mostrar detalles de decodificación en la insignia de la ventana gráfica** (deshabilitado de forma predeterminada): muestra el controlador de GPU/CPU y la VRAM estimada.
   * **Mostrar íconos de control solo al pasar el cursor** (habilitado de forma predeterminada).
   * **Mostrar campos de información solo al pasar el cursor** (deshabilitado de forma predeterminada).
   * **Tamaño de fuente de la insignia de la ventana gráfica** y **Transparencia del fondo de la barra de acción y volumen** (`0%–100%`).

---

## 12. Control remoto CLI sin cabeza e inspección de versiones (SSH/consola)

KVision incluye un modo de consola sin cabeza que se ejecuta **sin un servidor de pantalla de escritorio (`DISPLAY` / Wayland)**, lo que lo hace ideal para administrar una estación de trabajo con cámara a través de SSH. Se comunica con la instancia de escritorio en ejecución a través de un socket IPC local con alcance de usuario (`kvision-ctl-<hash>`); en Linux, `libPlayCtrl.so` se carga de forma diferida, por lo que la salida estándar y la salida `--json` no contienen ruido `XOpenDisplay`.

### Comandos básicos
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

### Opciones comunes

* `-c, --config <path>` — apunta a un archivo personalizado `KVision.conf` / `KVision.ini`.
* `--demo` — apunta a una instancia de modo `--demo` aislada.
* `--json` — salida JSON legible por máquina (funciona limpiamente con `jq`).
* `--require-running` — sale con un error si no se está ejecutando ninguna instancia de KVision coincidente.
* `-u, --user <name>` — Nombre de usuario de resumen HTTP.
* `--password-prompt` / `--password-stdin`: ingresa la contraseña de forma segura sin dejarla en el historial del shell o `ps` (mínimo 8 caracteres).
* `-p, --port <1024-65535>` — Puerto de escucha WebUI (predeterminado `8787`).
* `--https` / `--http`: sirve a través de TLS 1.2+ (predeterminado) o HTTP simple.
* `--cert <path>` / `--key <path>` / `--regen-cert`: use archivos de clave/certificado PEM personalizados o regenere el certificado autofirmado.
* `--station-name <name>` — nombre de la estación de trabajo personalizada que se muestra en el encabezado de la WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — alternar RFC 1918 LAN y acceso al host local.
* `--allow-ip <rules>` / `--block-ip <rules>` — Lista de permitidos y lista de bloqueo de rango IP/CIDR/IPv4 (la lista de bloqueo siempre anula la lista de permitidos).
* `--audit-retention <days>` — período de retención del registro de auditoría (`1–3650` días).

### Notas de seguridad y respaldo sin conexión

* **Cuando KVision no se está ejecutando**, `kvision remote enable|config|disable` valida todas las entradas y las guarda sin conexión en `KVision.conf` (incluido el resumen `passwordHash`) para que se apliquen automáticamente en el siguiente inicio. Pase `--require-running` en scripts de automatización para requerir una instancia en vivo.
* **Cuando KVision se está ejecutando**, las actualizaciones se aplican inmediatamente y se sincronizan en vivo con *Configuración → Control remoto* si la ventana Configuración está abierta.
* **Propiedad del usuario**: el socket IPC local está restringido al mismo usuario del sistema operativo que ejecuta KVision en el escritorio. Si te conectas vía SSH como `root`, ejecuta `sudo -u <desktop-user> kvision remote ...`.
* Funciona de manera idéntica con archivos binarios empaquetados y archivos `.AppImage` (use la ruta completa al `.AppImage` si no está en `$PATH`).
