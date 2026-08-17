# 🚁 DroneStream v1.1.0 — Servidor Ultra-Baixa Latência

Servidor de streaming otimizado para recepção de vídeo de drones. Substitui o legado MonaServer e entrega o fluxo de vídeo para softwares de broadcast (vMix/OBS) e visualizadores locais com **latência visualmente zero (< 200ms)**.

Este pacote é **100% Offline e Portátil (Plug-and-Play)**. Não requer instalação de Node.js, Python ou dependências externas.

---

## 🏗️ Arquitetura e Fluxos de Trabalho

O sistema foi desenhado para suportar dois fluxos de trabalho simultâneos e independentes a partir do mesmo servidor:

```
                  ┌──→ Fluxo A: vMix / OBS (Protocolo RTSP over TCP)
                  │    Foco: Estabilidade Absoluta e Integridade para Broadcast.
 Drone (RTMP) ────┤
 (Wi-Fi/4G/5G)    │
                  └──→ Fluxo B: MPV Viewer Local (Protocolo UDP)
                       Foco: Latência Zero para Monitoramento do Piloto.
```

---

## 🚀 Uso Imediato (Quick Start)

Extraia este arquivo `.zip` em qualquer lugar do seu computador e siga os passos:

### 1. Ligar o Motor (Servidor)
Dê dois cliques no arquivo:
```cmd
start-server.bat
```
*(O servidor detecta automaticamente todas as suas placas de rede — Wi-Fi, Cabo, ZeroTier, Tailscale — e exibe as URLs prontas na tela. Ele DEVE ficar aberto o tempo todo).*

### 2. Configurar o Drone
No aplicativo do seu drone (DJI Fly, Autel Explorer, etc.), configure a URL de transmissão (Live Streaming RTMP) usando o IP da sua rede:
```text
rtmp://<IP_DO_SEU_PC>:1935/drone
```
*Exemplo: `rtmp://192.168.3.87:1935/drone`*

### 3. Receber a Imagem

Você tem duas opções (pode usar ambas ao mesmo tempo):

**Opção A: Transmissão Profissional (vMix / OBS)**
1. No vMix, vá em **Add Input** ➔ **Stream / SRT**.
2. Configure:
   * **Stream Type:** `RTSP over TCP` *(Obrigatório para evitar flicadas)*
   * **URL:** `rtsp://<IP_DO_SEU_PC>:8554/drone` *(ou `rtsp://127.0.0.1:8554/drone` no mesmo PC)*
   * **Buffer:** `150` ms
3. Clique em **OK**.

**Opção B: Monitoramento do Piloto (Opcional - Player Instantâneo)**
Se o piloto do drone ou o diretor quiserem ver o vídeo no computador com zero atraso:
```cmd
start-viewer.bat
```
*(Abre um player MPV otimizado em UDP que não possui buffer, mostrando a imagem no milissegundo exato que ela chega).*

---

## 🛠️ Testar sem o Drone (Simulação)

Para verificar o ambiente no estúdio antes de ir a campo:
1. Inicie: `start-server.bat`
2. Inicie a simulação: `test-stream.bat` (Gera uma imagem de teste de barras com relógio em tempo real).
3. Abra no vMix ou use o `start-viewer.bat` para validar a recepção e a latência.

---

## 📁 Estrutura do Pacote

```
DroneStream-Release/
├── start-server.bat    # 🟢 [MOTOR] Inicia a recepção de vídeo e lista os IPs.
├── start-viewer.bat    # 🟡 [OPCIONAL] Tela de monitoramento para o piloto.
├── test-stream.bat     # Simula um drone enviando vídeo (Requer FFmpeg).
├── show-network.ps1    # Detector inteligente de redes (Wi-Fi, Cabo, VPNs).
├── monitor.ps1         # Monitor de recursos e streams ativos em tempo real.
├── README.md           # Resumo rápido (Este documento).
├── GUIA-COMPLETO.md    # Manual detalhado com resolução de problemas.
├── mediamtx/           # (Sistema) Binário do Servidor MediaMTX.
├── mpv/                # (Sistema) Binário do Player de Monitoramento MPV.
├── setup.ps1           # (Sistema) Ferramenta de Restauração Automática.
└── install-mpv.ps1     # (Sistema) Instalador do MPV Portable.
```

---

## 📊 Portas Utilizadas e Firewall

| Porta | Protocolo | Direção | Uso |
|:---:|:---:|:---:|:---|
| **1935** | RTMP (TCP) | Entrada | Drone envia o vídeo |
| **8554** | RTSP (TCP/UDP) | Saída | vMix / OBS / Viewers buscam o vídeo |
| **9997** | HTTP (TCP) | Local | API de monitoramento (`localhost:9997/v3/paths/list`) |

### Liberar Firewall do Windows rapidamente (PowerShell como Admin):
```powershell
New-NetFirewallRule -DisplayName "DroneStream RTMP" -Direction Inbound -LocalPort 1935 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "DroneStream RTSP TCP" -Direction Inbound -LocalPort 8554 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "DroneStream RTSP UDP" -Direction Inbound -LocalPort 8554 -Protocol UDP -Action Allow
```

---

## 💡 Solução de Problemas Rápidas

- **Erro `404 Not Found` no vMix:** O drone ou o `test-stream.bat` ainda não iniciou a transmissão. O link RTSP só existe enquanto houver vídeo sendo enviado.
- **O vídeo pisca ou flica no vMix:** Verifique se a entrada está configurada como **RTSP over TCP** (e NÃO UDP) e coloque o **Buffer em 150ms**.
- **O MPV (`start-viewer.bat`) congelou ao abrir o vMix:** Abra o vMix primeiro, pois a conexão inicial pode derrubar o stream UDP do MPV sem buffer. Depois basta reabrir o `start-viewer.bat`.
- **Múltiplos IPs / VPNs:** O `start-server.bat` exibe todas as placas ativas (Wi-Fi, Ethernet, ZeroTier, Tailscale) para você escolher o IP correto para o seu cenário.

---

## 👨‍💻 Para Desenvolvedores (GitHub)

Se você clonou este repositório via Git:
1. Abra o PowerShell como Administrador na pasta do projeto.
2. Execute o setup para baixar os binários:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   ```
3. Para gerar um novo pacote `.zip` portátil de entrega:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\build-release.ps1
   ```
