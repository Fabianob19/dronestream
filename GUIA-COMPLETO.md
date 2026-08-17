# 🚁 DroneStream v1.1.0 — Guia Completo e Práticas de Broadcast

> Servidor de streaming local de ultra-baixa latência para drones.
> Desenhado para integrações profissionais (vMix/OBS) e monitoramento instantâneo para pilotos.
> **Pacote 100% Offline e Portátil:** Funciona direto do Pen Drive ou pasta local, sem instalações.

---

## 📋 Índice

1. [O Motor Principal (Servidor)](#1-o-motor-principal-servidor)
2. [Detector Inteligente de Redes (Multi-IPs e VPNs)](#2-detector-inteligente-de-redes)
3. [Configurando o Drone (RTMP)](#3-configurando-o-drone-rtmp)
4. [Uso Profissional: Transmitindo no vMix / OBS](#4-uso-profissional-transmitindo-no-vmix--obs)
5. [Uso Opcional: O Viewer do Piloto (MPV)](#5-uso-opcional-o-viewer-do-piloto-mpv)
6. [Diferença Crítica: TCP vs UDP (Evitando Flicadas)](#6-diferença-crítica-tcp-vs-udp-evitando-flicadas)
7. [Simulação de Teste de Bancada](#7-simulação-de-teste-de-bancada)
8. [Solução de Problemas Detalhada](#8-solução-de-problemas-detalhada)
9. [Ferramenta de Restauração e Builds](#9-ferramenta-de-restauração-e-builds)

---

## 1. O Motor Principal (Servidor)

O coração de todo o sistema é o arquivo **`start-server.bat`**. 
A função dele é receber o vídeo bruto do drone via RTMP (porta 1935) e servi-lo em RTSP (porta 8554) para qualquer software que solicitar.

### Como ligar:
1. Extraia o arquivo `.zip` (`DroneStream-Release.zip`) para qualquer pasta no PC.
2. Dê **dois cliques** em `start-server.bat`.
3. O servidor detectará todas as placas de rede ativas e exibirá os links prontos.

> ⚠️ **NÃO FECHE ESSA JANELA.** Ela é a ponte entre o drone e o seu estúdio.

---

## 2. Detector Inteligente de Redes

O DroneStream conta com o módulo `show-network.ps1`, que identifica e categoriza automaticamente:
* 📡 **Rede Local (Wi-Fi / Cabo):** O IP principal para conectar drones e computadores no mesmo roteador.
* 🌐 **VPNs e Redes Virtuais:** Endereços do **ZeroTier**, **Tailscale**, **Hamachi** ou **Radmin** para operações com drones remotos via internet.
* 💻 **Conexão Local (Loopback):** `127.0.0.1` para softwares que rodam no mesmo PC que o servidor.

O MediaMTX escuta em **todas as redes simultaneamente**, permitindo que múltiplos clientes acessem o stream por diferentes rotas.

---

## 3. Configurando o Drone (RTMP)

No aplicativo ou controle do seu drone (DJI Fly, DJI Pilot, Autel Explorer, etc.), acesse as configurações de **Live Streaming (Transmissão ao Vivo)** via **RTMP**.

Insira a URL apontando para o IP do seu computador na rede local:
```text
rtmp://<IP_DO_SEU_PC>:1935/drone
```
*Exemplo prático: `rtmp://192.168.3.87:1935/drone`*

### ⚙️ Configurações Recomendadas no Drone:
* **Resolução:** 720p ou 1080p (a 30 fps).
* **Taxa de Bits (Bitrate):** 3.0 Mbps a 4.0 Mbps.
* **Wi-Fi:** Conecte o controle/celular preferencialmente na rede Wi-Fi **5 GHz** para evitar interferências.

---

## 4. Uso Profissional: Transmitindo no vMix / OBS

1. Abra o seu **vMix** (ou OBS Studio / Wirecast).
2. Vá em **Add Input** ➔ **Stream / SRT**.
3. Configure os campos:
   * **Stream Type:** `RTSP over TCP` *(Essencial para estabilidade)*
   * **URL:** `rtsp://<IP_DO_SEU_PC>:8554/drone` *(ou `rtsp://127.0.0.1:8554/drone` no mesmo PC)*
   * **Buffer:** `150` ms *(Absorve micro-oscilações do Wi-Fi)*
   * **Low Latency Mode:** Desmarcado para estabilidade broadcast (ou Marcado com buffer 50ms se desejar retorno extremo).
4. Clique em **OK**.

---

## 5. Uso Opcional: O Viewer do Piloto (MPV)

O arquivo **`start-viewer.bat`** é **100% opcional**. O servidor funciona perfeitamente sem ele.

**Para que ele serve?**
Ele foi criado para o **Piloto do Drone** ou para o Diretor. Ao dar dois cliques no `start-viewer.bat`, abre-se um player MPV ultra-otimizado em UDP com buffer zero, exibindo o vídeo com latência instantânea (< 200ms).

Para fechar o viewer, basta pressionar a tecla **Q** no teclado.

---

## 6. Diferença Crítica: TCP vs UDP (Evitando Flicadas)

* **Fluxo vMix (RTSP over TCP):** O protocolo TCP garante a integridade absoluta dos pacotes. Se houver micro-quedas no sinal Wi-Fi, o TCP reenvia os dados sem desmanchar a imagem nem causar "flicadas" (piscadas).
* **Fluxo Viewer Piloto (RTSP over UDP):** O UDP descarta pacotes perdidos para nunca acumular atraso. É ideal para pilotagem, mas pode apresentar pequenas falhas em redes instáveis.

---

## 7. Simulação de Teste de Bancada

Para validar toda a cadeia de áudio e vídeo antes de ligar o drone:
1. Abra o `start-server.bat`.
2. Abra o `test-stream.bat` (Gera uma imagem de barras coloridas com relógio em tempo real).
3. Abra a entrada no vMix e veja o sinal entrando ao vivo.

---

## 8. Solução de Problemas Detalhada

### Erro `404 Not Found` no vMix
* **Causa:** O drone ou o `test-stream.bat` ainda não iniciou a transmissão. O endereço RTSP só existe enquanto houver vídeo ativo.
* **Solução:** Inicie a live no drone primeiro; em seguida, adicione ou ative a entrada no vMix.

### A imagem está flicando / piscando no vMix
* **Causa:** Entrada configurada como `RTSP over UDP` ou buffer em `0ms`.
* **Solução:** Clique no botão **"Change"** na entrada do vMix e altere para **`RTSP over TCP`** com **Buffer em 150ms**.

### O Viewer (MPV) congelou ao abrir o vMix
* **Causa:** A conexão simultânea momentânea do vMix pode quebrar a sincronia sensível do UDP do MPV.
* **Solução:** Abra o vMix primeiro. Se o MPV travar, feche e abra o `start-viewer.bat` novamente.

### Bloqueio do Firewall do Windows
Execute no PowerShell como Administrador:
```powershell
New-NetFirewallRule -DisplayName "DroneStream RTMP" -Direction Inbound -LocalPort 1935 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "DroneStream RTSP TCP" -Direction Inbound -LocalPort 8554 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "DroneStream RTSP UDP" -Direction Inbound -LocalPort 8554 -Protocol UDP -Action Allow
```

---

## 9. Ferramenta de Restauração e Builds

* **Restaurar Dependências:** Execute `setup.ps1` caso algum executável seja excluído por engano.
* **Gerar Pacote de Entrega:** Execute `build-release.ps1` no PowerShell para gerar o arquivo portátil `DroneStream-Release.zip`.
