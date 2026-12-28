# Manual do usuário do KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Suporte ao KVision:** Se você acha este software útil e gosta de usá-lo, você pode apoiar seu desenvolvimento [comprando-me um café](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> Este manual de instruções foi traduzido e formatado automaticamente com o auxílio de Inteligência Artificial (IA).

**KVision** é um aplicativo de desktop avançado de classe VMS (Sistema de gerenciamento de vídeo) projetado para visualização simultânea de transmissões de vídeo ao vivo (RTSP/ONVIF) e integração com gravadores Hikvision NVR/DVR (tanto no modo Ao vivo quanto no modo de arquivo de reprodução).

O programa foi otimizado para estabilidade, operação suave (60 FPS) e consumo mínimo de recursos do sistema.

---

## Índice
1. [Descrição das ações do botão](#1-description-of-button-actions)
2. [Instalação e lançamento](#2-installation-and-launching)
3. [Gerenciando gravadores NVR/DVR](#3-managing-nvrdvr-recorders)
4. [Visualização ao vivo e sobreposições de viewport](#4-live-view-and-viewport-overlays)
5. [Layouts de tela, predefinições e barra de ferramentas](#5-screen-layouts-presets-and-toolbar)
6. [Painel de estatísticas do sistema (estatísticas do sistema)](#6-system-statistics-panel-system-stats)
7. [Reprodutor de arquivo de reprodução](#7-playback-archive-player)
8. [Baixando gravações (Downloader)](#8-downloading-recordings-downloader)
9. [Configurações avançadas e personalização na janela de opções](#9-advanced-settings-and-customization-in-options-window)
10. [Atalhos de teclado e controles de mouse](#10-keyboard-shortcuts-and-mouse-controls)
11. [Tirando instantâneos e configuração de caminho](#11-taking-snapshots-and-path-configuration)
12. [Controle remoto CLI headless e inspeção de versão (SSH / Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Descrição das ações dos botões

Esta seção descreve o significado de todos os ícones e botões usados no aplicativo.

### Barra de ferramentas superior
* {ICON:quit} **Fechar janela**: solicita confirmação e sai do aplicativo de forma limpa.
* {ICON:pin} **Pin Bar**: Bloqueia a barra superior expandida ou permite que ela seja ocultada automaticamente quando o ponteiro sai.
* {ICON:fullscreen} **Tela inteira**: Alterna o modo de tela inteira para a janela ativa.
* {ICON:minimize} **Minimizar**: Minimiza a janela na barra de tarefas do sistema.
* {ICON:options} **Opções**: abre ou fecha o painel lateral com gravadores, layouts, configurações e ferramentas.
* {ICON:new_window} **Nova Janela**: Abre uma janela auxiliar independente para visualização de câmeras multi-monitores.
* {ICON:search} **Pesquisa de câmera (`Ctrl+F` / `Ctrl+S`)**: Abre a pesquisa rápida de câmera por nome ou IP em todos os gravadores e layouts.
* {ICON:nvr_status} **Status de integridade do NVR**: Indicador de monitoramento verde (OK) ou vermelho pulsante (erro) — clique para abrir `NvrStatusDialog`.
* {ICON:archive} **Arquivo**: Abre a janela Arquivo de Reprodução.
* {ICON:instructions} **Manual**: Abre esta janela do manual do usuário.
* {ICON:stats} **Estatísticas**: Alterna o painel esquerdo de monitoramento do sistema (CPU, RAM, GPU, VRAM, Rede).
* {ICON:lock} **Bloquear grade**: evita edição ou redimensionamento acidental da grade da câmera.
* {ICON:hamburger} **Mais opções**: Abre ferramentas avançadas de layout e grade (proporção, decodificação, fusão assimétrica de células).

### Sobreposições de viewport (câmeras)
* {ICON:snapshot} **Instantâneo**: captura um quadro JPEG de resolução total diretamente do decodificador.
* {ICON:play} **Arquivo da câmera**: Abre a reprodução do arquivo daquela câmera com o deslocamento de retrocesso configurado.
* {ICON:quick_play} **Reprodução rápida (miniplayer)**: reproduz os últimos 30 minutos diretamente no bloco da câmera sem sair do Live View ou abrir a janela completa do arquivo.
* {ICON:grid_1x1} **Modo 1:1**: exibe o vídeo em sua resolução nativa de pixels sem esticar.
* {ICON:zoom_in} **Aumentar zoom**: ativa o zoom do letreiro interativo. Segure `Shift` enquanto arrasta para travar uma proporção de 16:9. Segure e arraste o botão do meio do mouse para deslocar a visualização ampliada.
* {ICON:zoom_out} **Redefinir Zoom**: Sai do zoom digital e restaura o quadro completo da câmera.
* {ICON:ptz} **Controle PTZ**: Abre o D-pad de 8 direções na tela, seletor de velocidade (`1–7`), zoom óptico (`+` / `−`), alça de arrastar e botão fechar (`×`) para câmeras Hikvision compatíveis com PTZ.
* {ICON:speaker_unmute} **Mute Audio**: Indica áudio ativo; clique para silenciar.
* {ICON:speaker_mute} **Ativar áudio**: Indica áudio silenciado; clique para ativar o som.

### Janela de arquivo de reprodução

**Barra superior:**
* {ICON:close} **Fechar**: Fecha a janela Arquivo de Reprodução.
* {ICON:pin} **Pin Bar**: Bloqueia a barra superior expandida ou permite ocultar automaticamente.
* {ICON:fullscreen} **Tela inteira**: Alterna o modo de tela inteira.
* {ICON:sidebar} **Mostrar/Ocultar barra lateral**: Alterna a barra lateral da lista de câmeras e gravadores.
* {ICON:timeline_show} / {ICON:timeline_hide} **Mostrar/Ocultar linha do tempo**: alterna a linha do tempo inferior e os controles de navegação.
* {ICON:video_folder} **Pasta de vídeos**: abre a pasta do sistema que contém os clipes MP4 baixados.
* {ICON:photo_folder} **Pasta de instantâneos**: Abre a pasta do sistema que contém os instantâneos salvos.
* Botões de grade `1x1`, `1x2`, `2x1`, `2x2`: alterna a reprodução simultânea entre 1, 2 (horizontal/vertical) ou 4 câmeras.

**Barra inferior e linha do tempo:**
* {ICON:prev_day} **Dia Anterior**: Salta para as gravações do dia anterior.
* {ICON:calendar_select} **Seletor de data (calendário)**: abre um calendário interativo para escolher uma data.
* {ICON:next_day} **Next Day**: Salta para as gravações do dia seguinte.
* {ICON:today} **Hoje**: Volta direto para as gravações de hoje.
* {ICON:refresh_recordings} **Atualizar gravações**: limpa o cache e consulta novamente o gravador em busca de segmentos disponíveis.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Zoom da linha do tempo**: define o intervalo visível da linha do tempo para 1 hora, 8 horas ou 24 horas.
* {ICON:timeline_center} **Center Timeline**: Centraliza a visualização da linha do tempo no playhead atual.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Velocidade de reprodução**: Alterna entre velocidade 1x, 2x e 4x.
* {ICON:download} **Download**: Abre a ferramenta de exportação de gravação para salvar um clipe no disco.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Pular para trás**: Retrocede em 60, 45 ou 15 segundos.
* {ICON:play} / {ICON:pause} **Reproduzir / Pausar**: inicia ou pausa a reprodução do arquivo.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Pular para frente**: avança 15, 45 ou 60 segundos.

**Outros ícones de diagnóstico e controle:**
* {ICON:calendar} **Calendário**: ações relacionadas ao calendário.
* {ICON:clock} **Tempo**: Navegação de tempo e seleção de intervalo.
* {ICON:zoom} **Escala**: Zoom em visualizações e cronogramas.
* {ICON:timeline_toggle} **Alternância da linha do tempo**: visibilidade e atualização da linha do tempo.
* {ICON:trash} **Excluir**: Remove com segurança gravadores ou layouts configurados.
* {ICON:warning} **Aviso**: Avisos importantes do sistema e caixas de diálogo de confirmação.

---

## 2. Instalação e lançamento

Pacotes pré-construídos para todas as plataformas suportadas são publicados em [Lançamentos do GitHub](https://github.com/Arkanista/KVision/releases).

### Janelas (x64)
* **Instalador:** Baixe e execute `KVision-windows-x64-setup.exe`.
* **Portátil:** Extraia `KVision-windows-x64.zip` para qualquer pasta e execute `kvision.exe`.

### Arch Linux/CachyOS/Manjaro (Pacman)
Para instalar a partir do pacote pré-construído:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
Isso instala o aplicativo, o inicializador `.desktop` e as bibliotecas Hikvision SDK em `/usr/lib/kvision`.

### Debian / Ubuntu (pré-construído `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora/RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portátil (AppImage)
Torne executável e execute (atualizações delta suportadas por meio do arquivo `.zsync` que o acompanha):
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

### Construindo a partir da fonte (Linux)
Se você preferir construir manualmente:

1. Instale dependências de compilação e tempo de execução. No Arch Linux/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configurar com CMake:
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

### Com base no Ubuntu/Debian (e derivados)

#### Opção A: Script de instalação rápida (recomendado)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Opção B: construção manual passo a passo
1. Habilite o repositório `universe` (obrigatório no Ubuntu 22.04/24.04 para pacotes multimídia Qt5) e instale as dependências:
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
2. Configurar e construir:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Instalar:
   ```bash
   sudo cmake --install build
   ```

### Lançamento e sinalizadores CLI úteis
Inicie o KVision no menu do seu aplicativo ou executando:
```bash
kvision
```

Sinalizadores de inicialização comuns:
* `--full-screen` — inicia imediatamente no modo de tela cheia (também usado pela inicialização automática de login).
* `-c, --config <path>` — use um arquivo de configuração personalizado `KVision.conf` / `KVision.ini`.
* `--verbose` — imprime logs de diagnóstico detalhados no console (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — inicia o Modo Demo isolado com câmeras virtuais e simulação PTZ (não altera sua configuração real).
* `--auxiliary` — sinalizador interno usado ao gerar janelas auxiliares de vários monitores.

Comandos Headless CLI (`kvision version`, `kvision status`, `kvision remote ...`) que são executados sem um servidor de exibição estão documentados na [Seção 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Solução de problemas: visualização ao vivo e transmissões de vídeo (Ubuntu/Debian)

#### As câmeras são detectadas, mas os blocos mostram uma tela preta ou um ponto de exclamação
1. **Plugins QtMultimedia ausentes no Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Sem `libqt5multimedia5-plugins`, o Qt Quick `VideoOutput` não pode renderizar quadros decodificados.

2. **Protocolo de transporte RTSP (UDP bloqueado):**
   A maioria dos roteadores (especialmente com NAT/encaminhamento de porta) e muitos gravadores Hikvision bloqueiam pacotes UDP. Abra **Recorders**, edite o gravador e alterne **RTSP Transport** de `Auto` ou `UDP` para **`TCP`**.

3. **Instalação completa necessária (`sudo cmake --install build`):**
   Não execute o KVision diretamente do `build/` sem instalar. `sudo cmake --install build` copia as bibliotecas Hikvision SDK em `/usr/lib/x86_64-linux-gnu/kvision`, que é necessário para a reprodução do arquivo.

4. **Teste o fluxo RTSP fora do KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   Se o `ffplay` funcionar corretamente com o `-rtsp_transport tcp` enquanto o KVision mostra uma tela preta, instale o `libqt5multimedia5-plugins`.

5. **Teste localmente com o simulador NVR integrado:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Adicione um gravador no KVision usando IP `127.0.0.1`, porta HTTP `17080`, porta RTSP `17554`, usuário `admin`, senha `12345` e transporte `TCP`, depois clique em **Detectar câmeras** e salvar. Se aparecerem gráficos de teste com relógios ao vivo, o KVision funciona corretamente e o problema está na rede ou nas configurações físicas do NVR.

### Solução de problemas de escala de exibição (KDE Plasma)

Desde a versão 2.4.4, o KVision detecta e aplica automaticamente o dimensionamento fracionário da área de trabalho (125%, 145%, 150%) configurado no KDE Plasma.

#### Suporte nativo ao Wayland
Para dimensionamento e desempenho ideais no Wayland, instale `qt5-wayland` (Arch/Manjaro/CachyOS) ou `qtwayland5` (Debian/Ubuntu/Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Substituição manual de escala
Para forçar um fator de escala específico (por exemplo, **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Gerenciando gravadores NVR/DVR

Para configurar um gravador Hikvision:
1. Abra o painel de opções lateral e selecione a guia **Gravadores** (ícone do servidor).
2. Insira as configurações de conexão do dispositivo:
   * **Endereço IP**: Endereço de rede do gravador.
   * **Porta SDK**: porta Hikvision SDK (padrão `8000`).
   * **Porta HTTP/ISAPI**: Porta HTTP/ISAPI para descoberta de câmera e verificações de capacidade PTZ (padrão `80`).
   * **Porta RTSP**: porta de streaming de vídeo RTSP (padrão `554`).
   * **Transporte RTSP**: `TCP`, `UDP` ou `Auto` (`TCP` é recomendado).
   * **Nome de usuário**: nome de usuário do gravador (por exemplo, `admin`).
   * **Senha**: Senha do gravador.
   * **Chave de transmissão (BETA, opcional)**: Para gravadores com Hikvision *Stream Encryption* ativado, insira o código de verificação que diferencia maiúsculas de minúsculas (inclui uma opção de mostrar/ocultar). Permite descriptografia AES-128 para visualização ao vivo (via SDK), reprodução de arquivos, miniaturas e downloads de MP4 descriptografados em tempo real. Como o vídeo criptografado é decodificado na CPU e não na GPU, deixe este campo vazio para gravadores não criptografados.
   * **Desativar alternância PTZ**: Oculta os controles PTZ para todos os canais neste gravador (útil para DVRs analógicos com câmeras fixas).
3. Clique em **Conectar** (ou **Salvar**).
4. O KVision detecta automaticamente as câmeras ativas (canais) e as adiciona à lista de gravadores.
5. **Ações codificadas por cores e restauração do layout do NVR**: Os botões de ação do cartão do gravador são codificados por cores para digitalização rápida. Se o layout de grade predefinido de um gravador tiver sido excluído, clique em **Restaurar layout do NVR** para recriá-lo (desativado automaticamente quando um layout já existir, incluindo os ocultos).
6. **Janela Lista de câmeras (`NvrCamerasWindow`)**: Clique no ícone do monitor em um cartão de gravador para abrir a lista lado a lado de câmeras. A partir daqui você pode:
   * **Gerar miniaturas**: busca instantâneos de fundo de subtransmissões para que você possa reconhecer câmeras rapidamente.
   * **Desativar canais NVR/DVR inativos**: Use alternâncias por canal ou em massa (*Selecionar/desmarcar todos*, *Mostrar canais desativados*). Os canais desativados são omitidos da barra lateral Arquivo (ignorando consultas desnecessárias de retenção e movimento), Pesquisa de câmera, geração de miniaturas em lote, *Adicionar todos os canais* e dimensionamento de grade predefinido do NVR, preservando nomes personalizados durante a redescoberta.
   * **Desativar PTZ por câmera**: alternância rápida para ocultar os controles PTZ de um canal individual.
   * **Ajuste de vídeo por câmera (`Fill` / `Fit` / `Stretch`)**: ícone de alternância de bloco único e ação em massa para câmeras selecionadas.
   * **Atribuir câmeras (arrastar e soltar ou clicar e atribuir)**: arraste qualquer bloco de câmera diretamente para uma janela de visualização ou selecione uma janela de visualização e clique no botão verde **+**.
   * **Renomear câmeras localmente**: Clique no ícone de lápis para atribuir um alias local sem alterar o próprio NVR (clique em **Redefinir** para restaurar o nome padrão).
7. **Ponto de status de login do SDK**:
   * **Verde (LOGGED IN)**: Sessão ativa do Hikvision SDK (necessária para PTZ, reprodução de arquivo e downloads).
   * **Vermelho (NÃO CONECTADO)**: Nenhuma sessão SDK ativa. As transmissões ao vivo RTSP não criptografadas ainda funcionam de forma independente (canais `streamKey` criptografados requerem SDK).
8. **Monitoramento do status de integridade do NVR (`NvrStatusDialog`)**: O KVision pesquisa os gravadores em segundo plano em busca de erros offline/de login, sobrecarga da CPU (>85%), falhas de hardware, HDD/S.M.A.R.T. erros, unidades não formatadas e unidades cheias sem substituição de loop. O status pode ser acessado na barra superior e na WebUI, com silenciamento de alerta por gravador e **Verifique agora** manual.
9. **Removendo um gravador**: Clique no ícone de lixeira vermelho e conclua a confirmação em duas etapas (*Confirmar exclusão do NVR* -> *Aviso!*). O KVision termina a sessão, remove o gravador da configuração e limpa as grelhas predefinidas geradas automaticamente.

---

## 4. Visualização ao vivo e sobreposições de viewport

A janela principal renderiza streams de vídeo ao vivo:
* **Camera Grid**: Exibe fluxos RTSP ou fluxos diretos do Hikvision SDK simultaneamente.
* **Seleção de qualidade de stream**: clique com o botão direito em um bloco para escolher **Fluxo principal** (qualidade mais alta) ou **Fluxo secundário** (largura de banda e carga mais baixas). Você também pode alternar todas as câmeras *Auto* globalmente em *Configurações → Decodificação e Qualidade*.
* **Ajuste de vídeo e proporção de aspecto (`Stretch` / `Fit` / `Fill`)**: controle como os feeds da câmera preenchem seus blocos em três níveis:
  * **Globalmente** em *Configurações → Interface do usuário* e *Ferramentas de layout e grade*.
  * **Por câmera** em *Câmeras gravadoras*.
  * **Por viewport** por meio do botão direito do mouse no submenu **Proporção de aspecto**, *Configurações de viewport* ou *Ferramentas de layout e grade* (com um botão **Redefinir viewports** para limpar substituições manuais de viewport sem afetar as configurações da câmera no nível do gravador).
* **Pesquisa de câmera (`Ctrl+F` / `Ctrl+S`)**: Pesquise todos os gravadores e layouts por nome ou IP. Clicar em um resultado acessa sua visualização e destaca o bloco; você também pode arrastar um resultado diretamente para qualquer viewport.
* **Alternância rápida de tela inteira (clique duplo)**: Clique duas vezes em qualquer bloco da câmera para maximizá-la para tela inteira; clique duas vezes novamente para restaurar a grade.
* **Ocultar automaticamente a barra superior**: fixe ou oculte automaticamente a barra superior (altura do gatilho configurável em px, ocultação do atraso em ms e transparência do plano de fundo em *Configurações → Interface do usuário*).
* **Multi-Monitor e Janelas Auxiliares**: Abra janelas auxiliares independentes via `Ctrl+N` ou **Nova Janela** (limite `0–3`). O KVision lembra o monitor alvo de cada janela (correspondente ao número de série, nome de saída, modelo ou índice — incluindo Linux Wayland / KDE KWin / GNOME), dimensões normais, posição, estado (`windowed`/`maximized`/`fullscreen`), lista de janelas auxiliares abertas e o último layout carregado de cada janela auxiliar após as reinicializações. Clicar em **Redefinir as posições da janela para o padrão** move a janela principal e todas as janelas auxiliares abertas de volta para o monitor principal simultaneamente, sem interromper as transmissões ao vivo.

### Sobreposições de controle de viewport
No canto inferior direito de cada bloco de câmera (sempre visível ou ao passar o mouse, dependendo das configurações da interface do usuário) há uma **barra de ação segmentada e unificada** (com transparência de fundo ajustável) contendo até seis controles. O canto superior esquerdo também pode exibir o status da conexão e um **crachá de decodificação de GPU/CPU** (com driver opcional e detalhes estimados de VRAM).

1. **Ícone da câmera (instantâneo)**: captura um quadro JPEG de resolução nativa (qualidade 98) diretamente do decodificador e pisca em laranja (`#ff7a00`) por 1 segundo.
2. **Ícone de reprodução (Arquivo)**: Abre `PlaybackWindow` para aquela câmera começando no deslocamento de retrocesso configurado (*Configurações → Reprodução*).
3. **Ícone de seta curva (reprodução rápida/miniplayer)**: reproduz os últimos 30 minutos diretamente dentro do bloco da câmera sem sair do Live View.
   * **Controles**: Reproduzir/Pausar, registro de data e hora e deslocamento relativo (por exemplo, `-12:34`), controle deslizante de linha de tempo interativo com segmentos de gravação azul-petróleo, alternância de velocidade (`1x`, `2x`, `4x`) e botão Fechar (`✕`).
   * **Zoom e Pan**: Zoom de letreiro totalmente interativo e pan com clique do meio funcionam dentro do miniplayer.
4. **Ícone 1:1 (escala nativa)**: exibe o vídeo pixel por pixel em sua resolução nativa sem esticar (destacado em azul-petróleo brilhante quando ativo).
5. **Ícone de lupa (zoom interativo)**: arraste um retângulo para ampliar digitalmente uma região:
   * **Zoom proporcional**: segure **Shift** enquanto arrasta para bloquear uma proporção de 16:9.
   * **Pan Zoom**: Segure o **botão do meio do mouse** e arraste para percorrer a imagem ampliada (ao vivo, arquivo e miniplayer).
   * **Redefinir**: Clique na lupa de menos com borda vermelha para retornar ao quadro completo.
6. **Ícone de quatro setas (controle PTZ)**: mostrado apenas em canais compatíveis com PTZ (sondado automaticamente via ISAPI `PTZCtrlProxy` / `PTZCtrl`; permanece visível se os recursos não puderem ser determinados). Pode ser desativado por gravador ou por câmera. Clique para alternar o painel PTZ na tela:
   * **D-pad de 8 direções**: Pressione e segure para panoramizar/inclinar/mover diagonalmente; solte para parar.
   * **Seletor de velocidade (centro)**: `1–7` (padrão `4`). Clique com o botão esquerdo mais rápido, clique com o botão direito mais devagar.
   * **+ / −**: Aumentar/diminuir o zoom óptico enquanto segurado.
   * **Arrastar alça e botão Fechar**: Arraste a alça do canto para reposicionar o pad (clique duas vezes para redefinir). Clique no botão circular fechar (`×`) no canto superior direito para interromper o movimento, ocultar o pad e retornar o foco do teclado para a janela de visualização.
   * **Teclado**: As teclas de seta movimentam/inclinam enquanto são mantidas em tela cheia, layout 1x1 ou quando o painel PTZ está aberto (`Esc` fecha o painel na visualização de grade). O movimento para automaticamente na perda de foco, troca de fonte ou saída da tela inteira.

---

## 5. Layouts de tela, predefinições e barra de ferramentas

Gerencie layouts salvos na guia **Predefinições** (ícone de estrela):
* **Crie novas predefinições**: adicione layouts personalizados com qualquer contagem de colunas/linhas (por exemplo, 2x2, 3x3, 4x4).
* **Cor do emblema personalizado e modo de decodificação**: atribua uma cor de emblema personalizada e substitua **Decodificação de vídeo (`Default` / `GPU` / `CPU`)** por layout.
* **Atribuir e trocar câmeras**: arraste câmeras de *Recorder Cameras* ou *Camera Search* para qualquer viewport (ou selecione um bloco e clique em **+**). Arraste uma viewport para outra para trocá-las ou clique com o botão direito em **Trocar viewports**.

### Controles superiores da barra de ferramentas
1. **Fechar janela (vermelho ✕)**: Solicita confirmação de saída.
2. **Pin Bar**: bloqueia a barra superior visível ou permite ocultar automaticamente.
3. **Tela inteira**: alterna o modo de tela inteira.
4. **Minimizar**: Minimiza a janela e restaura seu estado anterior.
5. **OPÇÕES**: Abre o painel lateral esquerdo (gravadores, layouts, grupos, configurações, importação/exportação, changelog, sobre).
6. **NOVA JANELA**: Abre uma janela auxiliar de vários monitores.
7. **PESQUISA**: Abre a Pesquisa de Câmera (`Ctrl+F` / `Ctrl+S`).
8. **STATUS do NVR**: Abertura do indicador de integridade verde ou vermelho pulsante `NvrStatusDialog`.
9. **ARQUIVO**: Abre a janela Arquivo de Reprodução.
10. **MANUAL**: Abre esta janela de documentação.
11. **STATS**: Alterna o painel esquerdo de Estatísticas do Sistema.
12. **Bloquear Grade (Cadeado)**: Bloqueia as dimensões da grade contra alterações acidentais.
13. **Botões de tamanho de grade (1x1 a 9x9)**: Alterna entre 1 e 81 blocos simultâneos.
14. **Mais opções (menu hambúrguer)**: Abre `Layout & Grid Tools`.
15. **Botões predefinidos/visualizar e agrupar**: Layout renderizado dinamicamente e botões de grupo.

### Ferramentas de layout e grade (`ToolsWindow`)
O `ToolsWindow` atualizado mostra o cabeçalho da visualização ativa, suporta tela inteira para janelas auxiliares e fecha com `Esc`:
1. **Desbloquear painel de ferramentas**: alternância de segurança evitando edições acidentais.
2. **Divisão de grade personalizada (`F2` / Hold)**: pressione e segure um botão de tamanho de grade ou selecione-o e pressione **`F2`** para reprogramá-lo com uma divisão assimétrica personalizada (por exemplo, `2x3`, `1x4`).
3. **Proporção de geometria**: Força a geometria da grade **16:9** ou **4:3**.
4. **Ajuste e redefinição de viewports de vídeo**: seletor `Stretch` / `Fit` / `Fill` integrado e botão **Redefinir viewports**.
5. **Modo de decodificação por layout**: alterne o layout ativo entre *Padrão*, *GPU* e *CPU*.
6. **Operações de bloqueio de grade e células**: alternância de bloqueio de grade sincronizado, **Mesclar células destacadas** e **Dividir célula selecionada**.

### Grupos de layout, caixas de encaixe dobráveis e ordenação por arrastar e soltar
O editor redesenhado de **Grupos de layout** apresenta um layout de duas colunas com uma **visualização da barra superior ao vivo**, ordenação de arrastar e soltar, separadores e alternâncias claras **Oculto/Somente grupo/Na barra**.

#### Criando, renomeando e excluindo grupos
1. Abra Opções (**{ICON:options}**) e selecione **Grupos de layout** (abaixo de **Predefinições**).
2. Digite um nome em **Novo nome do grupo...** e clique em **Criar grupo** (ou pressione **Enter**).
3. Clique no campo do nome do grupo para renomeá-lo e confirme com **Enter**.
4. O ícone da lixeira exclui apenas o grupo (os layouts permanecem intactos). **Dissolver grupo** remove todos os grupos de uma vez.

#### Atribuindo Layouts e "Mostrar também como desagrupado"
* Qualquer layout (**Personalizado**, **Visualização NVR** ou **Grade NVR**) pode pertencer a um ou mais grupos.
* Ativar **Mostrar também como desagrupado** mantém um botão independente para esse layout na barra superior, além de sua associação ao grupo.

#### Botão recolhido vs. caixa expandida
* **Recolhido**: Corresponde à altura de um botão de visualização padrão, exibindo o nome do grupo em letras maiúsculas (mais o nome da visualização ativa abaixo quando uma visualização de membro está ativa).
* **Expandido**: anima suavemente em um contêiner com borda com um ícone de alfinete, seta de recolhimento (`▾`) e botões para todas as visualizações atribuídas.

#### Fixação e "Recolhido por padrão" ({ICON:pin})
* **Fixado verticalmente (desativado)**: permanece expandido até ser recolhido manualmente.
* **Recolhido por padrão (ativado)**: Retrai automaticamente ao clicar fora, sair da barra superior, ocultar a barra superior ou expandir outro grupo de recolhimento automático.

#### Ordenação de arrastar e soltar e separadores de quebra de linha (`↵`)
* Arraste os blocos horizontalmente na **ordem da barra superior** para organizar visualizações, grupos e separadores desagrupados.
* Clique em **Adicionar separador** para inserir um marcador `↵ New line` (divide linhas quando grupos adjacentes são expandidos).
* Todas as alterações são sincronizadas ao vivo entre as janelas principal e auxiliar sem interromper os fluxos de vídeo.

---

## 6. Painel de estatísticas do sistema (estatísticas do sistema)

Desliza para fora da borda esquerda do Live View para monitorar a integridade do computador e a carga do aplicativo:
* **Gráficos de linha dupla (sistema total vs. KVision)**:
  * **CPU**: Uso geral da CPU do sistema juntamente com o uso da CPU do próprio processo do KVision.
  * **GPU/VRAM**: Carga do núcleo da placa gráfica e uso de VRAM (sistema total vs. KVision), além de slots de GPU ativos. Suporta GPUs dedicadas (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) e **GPUs integradas** (Intel `i915`/`xe`, AMD APU, memória de GPU compartilhada do Windows).
  * **RAM**: uso de memória de `kvision` e processos filhos.
  * **Rede**: taxa de bits de entrada real em todas as sessões ativas ao vivo, de arquivamento e de download.
* **Multithreaded (`StatsWorker`)**: a coleta de dados é executada em um thread dedicado para evitar quedas de quadros de vídeo.
* **Alternar fixação**: Clique em **Manter aberto** (ícone de alfinete) para bloquear o painel expandido.

---

## 7. Reprodutor de arquivo de reprodução

Abra através do ícone reproduzir/arquivar em qualquer câmera ou gravador para revisar gravações Hikvision sincronizadas em vários canais.

### Linha do tempo e controles:
* **Deslocamento de retrocesso configurável**: Abrir a reprodução do arquivo no Live View retrocede pelo deslocamento configurado em *Configurações → Reprodução* (`playbackOffsetSeconds`).
* **Espanço da linha do tempo padrão configurável**: Defina a duração padrão da linha do tempo visível (`playbackTimelineHours`) em *Configurações → Reprodução*.
* **Pausar grades grandes no arquivo**: habilite `pauseLargeGridsOnArchive` (com um limite de câmera) para pausar grades ao vivo pesadas enquanto analisa imagens de arquivo.
* **Navegação e Zoom**: Arraste a linha do tempo para a esquerda/direita com o mouse e aplique zoom suavemente com a roda de rolagem.
* **Atalhos de zoom rápido**: botões redondos **1h**, **8h** e **24h** mais o ícone **Centro (mira)**.
* **Navegação por data**: **<** (previous day), **>** (dia seguinte), **Calendário**, **Atualizar** (limpa cache e consulta novamente) e **Hoje**.
* **Saltos de velocidade e videocassete**: **1x**, **2x**, **4x** velocidades de reprodução e botões de salto de **15**, **45**, **60** segundos.
* **Barras de disponibilidade e acompanhamento automático**: barras coloridas mostram segmentos gravados no disco. O indicador de reprodução vermelho é rastreado continuamente e centralizado automaticamente ao sair da visualização (pausado ao arrastar manualmente).

### Barra lateral da câmera de arquivo
Lista todos os canais ativos (não desativados) nos gravadores configurados:
* **Adicionar e trocar (arrastar e soltar ou clicar)**: Clique em um canal (ou em seu botão **+**) ou arraste-o para qualquer slot de jogador sem interromper os jogadores em execução. Arraste os jogadores entre os slots para trocá-los.
* **Menu de contexto**: clique com o botão direito em um slot para alternar fluxo principal/secundário ou fechar o player.

---

## 8. Baixando Gravações (Downloader)

Exporte faixas de gravação selecionadas diretamente para MP4 na janela Arquivo de Reprodução:
1. Clique no ícone de download (seta para baixo) da câmera.
2. Selecione o intervalo de tempo de início e término.
3. Escolha o caminho de destino.
4. Clique em **Baixar**.

### Recursos avançados de download:
* **Download de segmento sequencial (partes de 1 GB)**: divide automaticamente intervalos longos em segmentos de aproximadamente 1 GB e faz download/remuxa-os sequencialmente por meio de arquivos `.pspart` temporários em `.mp4`.
* **Descriptografia instantânea (criptografia de stream BETA)**: Gravadores com um `streamKey` configurado automaticamente descriptografam e geram arquivos `.mp4` reproduzíveis.
* **Pasta de download temporário personalizada (`Default` / `Custom`)**: Escolha um diretório dedicado para arquivos `.pspart` temporários em *Configurações → Salvamento* — ideal para unidades USB, compartilhamentos NAS ou pastas sincronizadas na nuvem.
* **Visualização do progresso geral**: exibe o progresso atual da peça e a porcentagem geral em todos os segmentos.
* **Limpeza de IP de nome de arquivo**: Remove automaticamente os endereços IP do gravador dos nomes de arquivos de vídeo e instantâneos (por exemplo, `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Configurações avançadas e personalização na janela de opções

A barra lateral Opções é organizada em guias principais e subguias claras (*Viewport Details* e *Layout & Grid Tools* abrem contextualmente clicando com o botão direito ou no menu hambúrguer):

### 1. Gravadores (ícone do servidor)
Gerenciador de conexão Hikvision NVR/DVR completo, incluindo portas SDK/HTTP/RTSP, Stream Key, alternância de PTZ, restauração de layout e gerenciamento de câmera com alternância de canais inativos (consulte a Seção 3).

### 2. Predefinições/Visualizações (ícone de estrela)
Crie layouts de grade salvos, reordene **arrastar e soltar**, alterne a visibilidade da barra superior, escolha uma **cor do emblema** e substitua **Decodificação de vídeo (`Default` / `GPU` / `CPU`)** por layout.

#### 2a. Grupos de layout (em predefinições)
Editor de duas colunas com visualização da barra superior ao vivo: grupos emoldurados recolhíveis, **Recolhido por padrão** / padrões de pinos, **Quebra de linha** (`↵`) separadores, *Oculto / Apenas grupo / Na barra* alterna e ordenação de arrastar e soltar (consulte a Seção 5).

### 3. Configurações (ícone de engrenagem)
* **Geral**:
  * **Permitir a execução de múltiplas instâncias de aplicativo** (modo de instância única por padrão).
  * **Limite de janela auxiliar** (`0–3`).
  * **Lembre-se das posições das janelas, dos monitores e das janelas abertas após reiniciar** (`rememberWindowPlacement`).
  * **Lembre-se da visualização carregada nas janelas auxiliares após reiniciar** (`rememberAuxiliaryLayouts`).
  * **Redefinir as posições das janelas para o padrão** — move a janela principal e todas as janelas auxiliares abertas de volta para o monitor principal sem interromper as transmissões ao vivo.
  * **Gere logs de diagnóstico completos** (`kvision_diagnostic.log`) — também alternável ao vivo sem reiniciar a partir da WebUI.
  * **Verificar atualizações automaticamente** (a cada 12 horas), **Silenciar brilho de atualização pulsante** e **Canal de atualização personalizado** (`updateChannel`).
* **Estação de câmera**:
  * **Evitar a suspensão do computador enquanto o KVision estiver aberto** (ativado por padrão).
  * **Evita o apagamento de tela e o protetor de tela enquanto o KVision estiver aberto** (ativado por padrão; no Linux, readquire automaticamente os inibidores de D-Bus se os serviços de desktop iniciarem tarde ou reiniciarem).
  * **Iniciar o KVision em tela cheia quando eu efetuar login** (inicialização automática do Linux XDG fora do Flatpak; chave de registro do Windows `HKCU\...\Run`; desabilitada por padrão).
* **Áudio**:
  * **Desative totalmente o áudio**.
  * **Maximizar a câmera para tela inteira não ativa o som**.
* **Monitoramento de status do NVR (`NvrMonitoring`)**:
  * Alternâncias individuais para erros offline/de login, sobrecarga de CPU (>85%), falhas de hardware do gravador, erros de HDD, unidades não formatadas e unidades completas sem substituição de loop.
* **Reprodução**:
  * Deslocamento de retrocesso padrão (`playbackOffsetSeconds`), intervalo de linha de tempo padrão (`playbackTimelineHours`) e **Pausar visualização ao vivo em grades grandes quando o arquivo estiver aberto** (`pauseLargeGridsOnArchive` + limite).
* **Economizando**:
  * Caminho padrão dos instantâneos, caminho padrão das gravações e **Pasta de download temporário (`Default` / `Custom`)** para arquivos `.pspart`.
* **Configuração de mídia do sistema (FFmpeg)**:
  * Opções FFmpeg padrão globais para novas câmeras (recomendado: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) e o botão **Atualizar todas as câmeras**.
  * > [!TIP]
  * > Em configurações mais antigas, altere `-analyzeduration 0` para `-analyzeduration 100000` (0,1s) para que câmeras sem trilhas de áudio não parem durante o tempo limite de 5 segundos do FFmpeg.
  * `-fflags nobuffer` reduz a latência, mas pode falhar em links instáveis; `-flags low_delay` acelera a renderização, mas pode manchar os fluxos de quadros B em movimento rápido.
  * Marque **"Ignorar configurações globais do FFmpeg"** em uma caixa de diálogo individual de configurações da viewport para excluir esse bloco das atualizações em massa.
* **Idioma**: padrão do sistema mais **22 idiomas adicionais** (23 localidades no total).

#### 3a. Interface do usuário (em Configurações)
* **Configurações do menu de contexto (9 alternâncias)**: Ativar menu de clique com o botão direito, Permitir troca de viewports, Ativar *Remover câmera*, Ativar *Renomear*, Permitir alteração das configurações da viewport, Ativar *Seleção de fluxo*, Permitir alteração da proporção da janela de visualização (*Ajuste de vídeo*), Ativar mesclagem e divisão de viewports e Ativar *Adicionar câmera*.
* **Ajuste de vídeo**: modo global `Stretch` / `Fit` / `Fill` e botão **Redefinir janelas de visualização**.
* **Sobreposições da janela de visualização**: status do canal (canto superior esquerdo), informações da câmera (canto inferior esquerdo), **detalhes de decodificação no emblema**, ícones de controle somente ao passar o mouse, campos de informações somente ao passar o mouse, **tamanho da fonte do emblema da janela de visualização (`viewportBadgeFontSize`)** e **transparência de fundo da barra de ação e volume (`0%–100%`)**.
* **Comportamento da barra superior e da janela**: mostrar a barra superior por padrão, **altura do gatilho de foco (px)**, **ocultar atraso (ms)**, **transparência de fundo da barra superior (`0%–100%`)**, ocultar o cursor do mouse em tela inteira e **desativar a animação de zoom da janela de visualização**.

#### 3b. Decodificação e qualidade (em Configurações)
A aceleração de hardware é **estritamente opcional** — o KVision usa como padrão a decodificação da CPU:
* **Decodificação de vídeo (GPU/CPU)**:
  * Modo global: `CPU` (padrão) ou `Auto (GPU)`.
  * Limite de câmera de layout automático (`maxGpuStreams`) e **limite de slot de GPU simultâneo compartilhado (`1–64`, `maxGpuSlots`)** em todas as janelas (as alterações ao vivo são reequilibradas suavemente após 300 ms).
  * **Prioridade de tela cheia** e **proteção de segurança VRAM/RAM** automática (NVML, Linux DRM sysfs, Windows DXGI) com um disjuntor de driver de 30 segundos e indicador de status `VRAM limit`.
  * **Permitir decodificação de GPU em janelas auxiliares** e **Mostrar detalhes de decodificação no emblema da janela de visualização**.
  * Substituições por layout (*Padrão / GPU / CPU*).
* **Perfil de desempenho (hardware fraco)** (independente da decodificação CPU/GPU):
  * **Normal (completo)**: resolução nativa, escalonamento suave, FPS ilimitado (padrão).
  * **Eco (Suave)**: Limite de FPS de grade configurável (`5 / 8 / 10 / 12 / 15`), salto de quadro B, redução inteligente de fluxos mais amplos que `960 px` a `640 px` (deixando subfluxos regulares intactos) e suavização de grade desabilitada.
  * **Ultra-Eco (Keyframes)**: Keyframes apenas em grades com mais de 4 câmeras.
  * A qualidade nativa total e o FPS são restaurados automaticamente em tela cheia, modo 1:1 e reprodução rápida.
* **Pause a decodificação e renderização de vídeo quando a janela for minimizada**: pausa por janela no Windows, X11 e Wayland/KWin enquanto mantém as conexões RTSP ativas.
* **Fluxo global de câmeras**: alterne todas as câmeras *Auto* globalmente entre `Auto`, `Main stream` e `Sub-stream` (as câmeras fixadas manualmente mantêm sua escolha).

#### 3c. Controle remoto - LAN WebUI (em Configurações)
Painel de controle web de rede local integrado (**desativado por padrão**):
* **Protocolo e segurança**: o padrão é **HTTPS (TLS 1.2+)** com um certificado autoassinado gerado automaticamente (ou `.crt`/`.key` personalizado), autenticação HTTP Digest, nome da estação de trabalho configurável e porta (padrão `8787`).
* **Recursos de WebUI**:
  * Controles por janela para a janela principal e cada janela auxiliar (interruptor de layout, tela cheia, abrir/fechar janelas auxiliares, sobreposição de **Identificar monitores** de 3 segundos, alternar persistência de posicionamento/visualização, redefinir posições de janela).
  * **Visualização da grade ao vivo**: suporta até `9×9` (81 câmeras), instantâneos sob demanda preservando a proporção e `Video fit` e um botão de alternância **Ocultar emblemas**.
  * GPU/CPU remota, limites de slot, perfil de desempenho, tamanho da fonte do emblema, sobreposição e controles de menu de contexto.
  * Gráficos estatísticos de linha dupla em tempo real (CPU/GPU/VRAM/RAM/rede).
  * **NVR Status modal** (detalhes do erro, mudo por gravador, *Verifique agora*).
  * **Gerenciador de backup (`ConfigBackup`) e exportação/importação**: descobre `backups/` e `KVision.conf.bak`, cria novos backups (`0600`), suporta restauração e importação local no host com um **backup de segurança obrigatório** e **confirmação dupla**. Os downloads exigem **HTTPS** e **não oferecem senhas** (edição de senhas/hashes de WebUI, senhas NVR, `streamKey` e credenciais de URL RTSP) ou **completas** (após um aviso de segurança).
  * **Alternância de registro de diagnóstico** e download de log ao vivo, **visualizador de log de auditoria** somente leitura, verificação de atualização e reinicialização remota.
* **Controle de acesso IP (somente desktop/CLI, negação padrão)**: permite redes LAN privadas (RFC 1918) e host local por padrão. Suporta IPs individuais, sub-redes CIDR e intervalos IPv4 (a lista de bloqueio sempre substitui a lista de permissões), um testador de IP ativo, avisos públicos/curinga e IPs bloqueados recentemente com um clique *+ Permitir*.
* **Registro de auditoria de 30 dias (`remote_audit.jsonl`)**: registro persistente somente do proprietário de logins, bloqueios, IPs bloqueados, eventos de servidor e ações de WebUI com filtragem de categoria (*Todos / Logins / Ações / Bloqueados*) e pesquisa. A retenção (padrão `30` dias, intervalo `1–3650`) é intencionalmente editável apenas via `KVision.conf` ou CLI.

### 4. Importar/Exportar (ícone de backup)
Transfira configurações completas (`KVision.conf` / `KVision.ini`) entre Linux e Windows com limpeza automática de caminho, limpeza de pasta incompatível/caminho de certificado TLS, um backup de segurança antes da importação e informações de caminho de arquivo de configuração ativo.

### 5. Changelog (ícone de documento/relógio)
Histórico interativo de versões do KVision, novos recursos e correções de bugs.

### 6. Sobre (ícone de informações)
Informações da versão, créditos do autor, crédito original `cctv-viewer`, links GitHub/suporte e links para scripts de repositório úteis em `tools/`.

---

## 10. Atalhos de teclado e controles de mouse

### Atalhos de teclado:
| Tecla/Atalho | Ação |
|---|---|
| **F** / **F11** | Alternar modo de tela cheia. |
| **M** | Ativar/desativar áudio (câmera ativa com áudio). |
| **Espaço** | Reproduzir/Pausar na janela Arquivo de Reprodução. |
| **Alt + 1** a **Alt + 9** | Mude para o índice de predefinição/layout de 1 a 9. |
| **Alt + Seta para a Esquerda** | Mude para a predefinição/layout anterior. |
| **Alt + Seta para a direita** | Mude para a próxima predefinição/layout. |
| **Teclas de seta (para cima/para baixo/esquerda/direita)** | Navegue pela seleção ativa entre viewports de câmera. |
| **Shift + teclas de seta** | Selecione várias viewports adjacentes (por exemplo, para mesclagem de células). |
| **Ctrl + F** / **Ctrl + S** | Abra / alterne a pesquisa de câmera. |
| **Ctrl+N** | Abra uma nova janela auxiliar. |
| **Ctrl+Q** | Saia do KVision (com aviso de confirmação). |
| **F2** | Edite a divisão de grade personalizada em *Layout & Grid Tools*. |
| **+** / **-** | Aumentar/diminuir zoom óptico (câmeras Hikvision compatíveis com PTZ). |
| **Teclas de seta** (tela inteira / 1x1 / painel PTZ aberto) | Câmeras Hikvision com capacidade de panorâmica/inclinação PTZ enquanto seguradas; solte para parar. |
| **Shift** (arrastar letreiro) | Bloqueie a proporção de aspecto 16:9 durante o zoom interativo. |
| **Esc** | Sair da tela inteira/ignorar caixas de diálogo ativas, fechar o painel PTZ, *Opções/Configurações*, *Câmeras gravadoras* ou *Ferramentas de layout e grade*. |

### Interação do mouse:
* **Botão esquerdo do mouse**:
  * **Clique duas vezes** em um bloco de câmera para maximizá-lo em tela inteira; clique duas vezes novamente para restaurar a grade.
  * Arraste a linha do tempo no Playback Archive para uma navegação tranquila.
* **Botão do meio do mouse (clicar e arrastar a roda)**:
  * Panorâmica de vídeo com zoom digital (ao vivo, arquivo e miniplayer).
* **Botão direito do mouse (Menu de Contexto)**:
  * Abre ações rápidas para o bloco clicado (remover, renomear, adicionar câmera, seleção de fluxo principal/sub, proporção, mesclar/dividir, configurações da janela de visualização).
* **Roda de rolagem do mouse**:
  * Amplie a linha do tempo no Playback Archive.

---

## 11. Tirando instantâneos e configuração de caminho

Capture instantâneos de alta qualidade de qualquer janela de visualização no Live View ou no Playback Archive.

### Tirando fotos:
1. Clique na sobreposição do ícone da câmera no canto inferior direito de qualquer janela de visualização.
2. O quadro é salvo como JPEG (qualidade 98 – praticamente sem perdas).
3. O ícone da câmera pisca em laranja (`#ff7a00`) por 1 segundo para confirmar.
4. **Resolução total**: os instantâneos de arquivo são capturados na resolução nativa completa do decodificador do stream, independentemente do tamanho do bloco ou da escala de exibição.

### Salvando configurações de caminho:
1. Vá para **Configurações** (ícone de engrenagem).
2. Em **Salvando**, configure:
   * **Caminho de instantâneos padrão**: Pasta para instantâneos (o padrão é a pasta OS Pictures, por exemplo, `Pictures/CCTV`).
   * **Caminho de gravação padrão**: Pasta para clipes MP4 baixados (o padrão é a pasta OS Videos, por exemplo, `Videos/CCTV`).
   * **Pasta de download temporário (`Default` / `Custom`)**: Pasta para arquivos temporários `.pspart` criados durante exportações MP4.
3. Clicar em `...` abre o seletor de pastas do sistema operacional nativo.
4. **Comportamento do botão do navegador**: Abre no caminho configurado se existir; caso contrário, retornará ao seu diretório inicial.

### Configurações da interface do usuário (IU):
1. Vá para **Configurações → Interface do usuário**.
2. Personalize sobreposições e legibilidade de blocos:
   * **Mostrar o status do canal no canto superior esquerdo** (ativado por padrão).
   * **Mostrar informações da câmera no canto inferior esquerdo** (habilitado por padrão).
   * **Mostrar detalhes de decodificação no emblema da janela de visualização** (desativado por padrão) — mostra o driver GPU/CPU e VRAM estimado.
   * **Mostrar ícones de controle somente ao passar o mouse** (habilitado por padrão).
   * **Mostrar campos de informações somente ao passar o mouse** (desativado por padrão).
   * **Tamanho da fonte do emblema da janela de visualização** e **Transparência de fundo da barra de ação e volume** (`0%–100%`).

---

## 12. Controle remoto CLI headless e inspeção de versão (SSH / Console)

O KVision inclui um modo de console headless que funciona **sem um servidor de exibição de desktop (`DISPLAY` / Wayland)**, tornando-o ideal para gerenciar uma estação de trabalho de câmera via SSH. Ele se comunica com a instância de desktop em execução por meio de um soquete IPC local com escopo de usuário (`kvision-ctl-<hash>`) — no Linux, `libPlayCtrl.so` é carregado lentamente, então a saída stdout e `--json` não contém nenhum ruído `XOpenDisplay`.

### Comandos Básicos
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

### Opções comuns

* `-c, --config <path>` — direciona um arquivo `KVision.conf` / `KVision.ini` personalizado.
* `--demo` — direciona uma instância isolada do modo `--demo`.
* `--json` — gera JSON legível por máquina (funciona de forma limpa com `jq`).
* `--require-running` — sai com um erro se nenhuma instância correspondente do KVision estiver em execução.
* `-u, --user <name>` — nome de usuário do HTTP Digest.
* `--password-prompt` / `--password-stdin` — insira a senha com segurança sem deixá-la no histórico do shell ou `ps` (mín. 8 caracteres).
* `-p, --port <1024-65535>` — Porta de escuta WebUI (padrão `8787`).
* `--https` / `--http` — veicula em TLS 1.2+ (padrão) ou HTTP simples.
* `--cert <path>` / `--key <path>` / `--regen-cert` — use arquivos de chave/certificado PEM personalizados ou gere novamente o certificado autoassinado automaticamente.
* `--station-name <name>` — nome da estação de trabalho personalizada mostrado no cabeçalho WebUI.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — alterna o acesso RFC 1918 LAN e localhost.
* `--allow-ip <rules>` / `--block-ip <rules>` — lista de permissões e lista de bloqueios de intervalo IP/CIDR/IPv4 (a lista de bloqueios sempre substitui a lista de permissões).
* `--audit-retention <days>` — período de retenção do log de auditoria (`1–3650` dias).

### Notas de segurança e substituto off-line

* **Quando o KVision não está em execução**, o `kvision remote enable|config|disable` valida todas as entradas e as salva off-line no `KVision.conf` (incluindo o Digest `passwordHash`) para que sejam aplicadas automaticamente na próxima inicialização. Passe `--require-running` em scripts de automação para exigir uma instância ativa.
* **Quando o KVision está em execução**, as atualizações são aplicadas imediatamente e sincronizadas ao vivo em *Configurações → Controle Remoto* se a janela Configurações estiver aberta.
* **Propriedade do usuário**: O soquete IPC local é restrito ao mesmo usuário do sistema operacional que executa o KVision na área de trabalho. Se você se conectar via SSH como `root`, execute `sudo -u <desktop-user> kvision remote ...`.
* Funciona de forma idêntica com binários empacotados e arquivos `.AppImage` (use o caminho completo para `.AppImage` se não estiver em `$PATH`).
