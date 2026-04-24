@echo off
title DroneStream - Teste de Stream
color 0E

echo.
echo  ========================================================
echo       DRONESTREAM - TESTE (Simula Drone)
echo       Gera um stream de teste com relogio
echo  ========================================================
echo.

:: Verificar FFmpeg
where ffmpeg >nul 2>&1
if %errorlevel% neq 0 (
    echo  [ERRO] FFmpeg nao encontrado!
    echo  [INFO] Instale com: winget install Gyan.FFmpeg
    echo  [INFO] Depois rode este script novamente.
    pause
    exit /b 1
)

set SERVER_IP=localhost
if not "%~1"=="" set SERVER_IP=%~1

set RTMP_URL=rtmp://%SERVER_IP%:1935/drone

echo  [INFO] Enviando stream de teste para:
echo         %RTMP_URL%
echo.
echo  [INFO] Abra start-viewer.bat em outra janela
echo  [INFO] e compare o relogio do video com o do PC.
echo.
echo  Pressione Q para parar
echo  --------------------------------------------------------
echo.

:: Stream de teste com relogio
:: -re simula tempo real (como um drone faria)
:: bufsize pequeno = menos acumulo = menos latencia
ffmpeg -re ^
    -f lavfi -i "testsrc2=size=1280x720:rate=30,drawtext=text='DRONESTREAM %%{localtime\:%%H\\\:%%M\\\:%%S}':fontsize=72:fontcolor=white:x=(w-tw)/2:y=(h-th)/2:box=1:boxcolor=black@0.8:boxborderw=15" ^
    -c:v libx264 ^
    -preset ultrafast ^
    -tune zerolatency ^
    -g 15 ^
    -bf 0 ^
    -b:v 2500k ^
    -maxrate 2500k ^
    -bufsize 500k ^
    -pix_fmt yuv420p ^
    -flush_packets 1 ^
    -f flv ^
    "%RTMP_URL%"

:: Fallback sem relogio
if %errorlevel% neq 0 (
    echo.
    echo  [WARN] Filtro de relogio falhou, usando teste simples...
    echo.
    ffmpeg -re ^
        -f lavfi -i "testsrc2=size=1280x720:rate=30" ^
        -c:v libx264 ^
        -preset ultrafast ^
        -tune zerolatency ^
        -g 15 ^
        -bf 0 ^
        -b:v 2500k ^
        -maxrate 2500k ^
        -bufsize 500k ^
        -pix_fmt yuv420p ^
        -flush_packets 1 ^
        -f flv ^
        "%RTMP_URL%"
)

pause
