@echo off
title DroneStream - Teste de Stream
chcp 65001 >nul
color 0E

echo.
echo  ========================================================
echo       DRONESTREAM - TESTE DE STREAM (Simula Drone)
echo       Gera um stream de video com relogio em tempo real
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

echo  [DESTINO] %RTMP_URL%
echo  [INFO]    Abra o vMix ou o start-viewer.bat para assistir.
echo.
echo  Pressione [Q] no teclado para encerrar a simulacao.
echo  --------------------------------------------------------
echo.

:: Stream de teste com relogio (limpo, sem banner poluido do ffmpeg)
ffmpeg -hide_banner -loglevel error -stats -re ^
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

:: Fallback caso drawtext falhe
if %errorlevel% neq 0 (
    echo.
    echo  [AVISO] Tentando modo de teste simples...
    echo.
    ffmpeg -hide_banner -loglevel error -stats -re ^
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

echo.
echo  Simulacao finalizada.
pause
