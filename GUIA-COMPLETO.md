# 🚁 DroneStream — Guia Completo e Práticas de Broadcast

> Servidor de streaming local de ultra-baixa latência para drones.
> Desenhado para integrações profissionais (vMix/OBS) e monitoramento instantâneo.
> **Pacote 100% Offline e Portátil:** Funciona direto do Pen Drive, sem instalações.

---

## 📋 Índice

1. [O Motor Principal (Servidor)](#1-o-motor-principal-servidor)
2. [Configurando o Drone](#2-configurando-o-drone)
3. [Uso Profissional: Transmitindo no vMix / OBS](#3-uso-profissional-transmitindo-no-vmix--obs)
4. [Uso Opcional: O Viewer do Piloto (MPV)](#4-uso-opcional-o-viewer-do-piloto-mpv)
5. [Diferença Crítica: TCP vs UDP](#5-diferença-crítica-tcp-vs-udp)
6. [Simulação de Teste de Bancada](#6-simulação-de-teste-de-bancada)
7. [Solução de Problemas](#7-solução-de-problemas)
8. [Ferramenta de Restauração](#8-ferramenta-de-restauração)

---

## 1. O Motor Principal (Servidor)

O coração de todo o sistema é o arquivo **`start-server.bat`**. 
A função dele é receber o vídeo bruto do drone e servir para qualquer software que quiser pegar.

### Como ligar:
1. Extraia o arquivo `.zip` (DroneStream-Release) para uma pasta no PC.
2. Dê **dois cliques** em `start-server.bat`.
3. Uma tela preta vai abrir mostrando o IP do seu computador (Ex: `192.168.1.100`).

> ⚠️ **NÃO FECHE ESSA JANELA.** Ela é a ponte entre o drone e o seu estúdio.

---

## 2. Configurando o Drone

No aplicativo ou controle do seu drone, acesse as configurações de **Live Streaming (Transmissão ao Vivo)** via **RTMP**.

Você deverá inserir a URL do servidor apontando para o IP que apareceu no passo anterior:
```
rtmp://<IP_DO_SEU_PC>:1935/drone
```

- Exemplo prático: `rtmp://192.168.1.100:1935/drone`

Inicie a transmissão no controle do drone. Se o servidor estiver rodando, a tela preta registrará: *"stream is available and online"*.

---

## 3. Uso Profissional: Transmitindo no vMix / OBS

Se o seu objetivo é colocar o drone na sua Live ou Telão, você **não precisa** usar nenhum outro arquivo da pasta.

1. Abra o seu **vMix** (ou OBS Studio / Wirecast).
2. Adicione uma nova entrada do tipo **Stream / Network**.
3. Insira o link RTSP de saída do servidor:
   ```
   rtsp://<IP_DO_SEU_PC>:8554/drone
   ```
   *(Se o vMix e o servidor estiverem no mesmo computador, você pode usar `rtsp://localhost:8554/drone`)*

> 🥇 **A REGRA DE OURO DO BROADCAST:** 
> Nas opções avançadas da entrada no vMix, certifique-se de forçar a conexão de transporte para **TCP**. O protocolo TCP garante que não haverá perda de pacotes ou engasgos na imagem oficial que vai para o público, entregando a estabilidade máxima de uma transmissão de TV.

---

## 4. Uso Opcional: O Viewer do Piloto (MPV)

Na pasta do projeto, você notará que existe um arquivo chamado **`start-viewer.bat`**. 

**Ele é 100% opcional.** O servidor funciona perfeitamente sem ele.

**Para que ele serve então?**
Ele foi criado para o **Piloto do Drone** ou para o Diretor. Se o piloto quiser olhar para uma tela de notebook e ver exatamente onde o drone está, milissegundo por milissegundo, ele dá dois cliques no `start-viewer.bat`.
Esse arquivo abre um player otimizado (MPV) que corta todos os "buffers" e foca em latência absoluta (< 200ms).

Para fechar esse player opcional, basta apertar a tecla **Q**.

---

## 5. Diferença Crítica: TCP vs UDP

Ao operar com o **vMix (TCP)** e o **Viewer do Piloto (UDP)** ao mesmo tempo, você tem o melhor dos dois mundos:

* **O fluxo do vMix (TCP):** É seguro. Se a rede oscilar, o TCP recupera o quadro. Ele foca na integridade do vídeo para o público.
* **O fluxo do Viewer (UDP):** É imediato. Ele cospe o quadro na tela assim que chega. Se a rede oscilar, ele perde o quadro (e pode até travar), mas nunca atrasa a imagem para o piloto.

Isso explica por que o vMix nunca trava, mas o Viewer pode ser sensível a pequenos cortes.

---

## 6. Simulação de Teste de Bancada

Se você estiver configurando o vMix antes do drone chegar, você pode simular a câmera:
1. Abra o `start-server.bat`.
2. Abra o `test-stream.bat`. (Ele começa a enviar um sinal de TV com um relógio para o servidor).
3. Puxe o link RTSP no vMix e veja a imagem chegando na mesa de corte!

---

## 7. Solução de Problemas

### O vídeo está travando no vMix
Isso significa perda de dados físicos pelo ar (entre o drone e o computador).
1. Reduza o Bitrate de vídeo no drone para 2 Mbps.
2. Mude a resolução do drone de 1080p para 720p.
3. Se o drone estiver enviando via Wi-Fi do computador, prefira a rede de 5GHz e fique perto da antena.

### O Viewer Opcional (MPV) congelou quando eu abri o vMix
**Isso é completamente normal.** 
Como o MPV roda em modo UDP sem nenhum buffer, quando o vMix "pede" a imagem para o servidor, o servidor usa um micro-segundo para enviar a chave de vídeo pro vMix. Esse micro-corte quebra a sincronia frágil do MPV e congela a imagem dele.
* **Como resolver:** Abra o vMix **primeiro**. Deixe ele puxando a imagem. Só depois dê duplo clique no `start-viewer.bat`. Se o MPV travar, apenas feche e abra de novo. O vMix não será afetado.

### O Servidor fecha imediatamente ao clicar
Verifique se você não tem outro programa na máquina usando as portas `1935` ou `8554`. 

---

## 8. Ferramenta de Restauração

O pacote é portátil pois as pastas `/mediamtx` (servidor) e `/mpv` (player do piloto) já vêm dentro dele.
Se você ou o antivírus deletarem essas pastas acidentalmente:

1. Certifique-se de estar conectado à Internet.
2. Clique com o botão direito no arquivo `setup.ps1` e clique em **"Executar com o PowerShell"**.
3. O sistema baixará todas as pastas oficiais novamente e consertará o seu projeto.
