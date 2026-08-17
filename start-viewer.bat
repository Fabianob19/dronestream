@echo off
title DroneStream Viewer
chcp 65001 >nul
color 0B

echo.
echo  ========================================================
echo         DRONESTREAM VIEWER - Ultra Low Latency
echo  ========================================================
echo.

:: Configuracao
set SERVER_IP=localhost
set STREAM_PATH=drone
set RTSP_URL=rtsp://%SERVER_IP%:8554/%STREAM_PATH%

:: Verificar se IP customizado foi passado como argumento
if not "%~1"=="" set SERVER_IP=%~1
if not "%~2"=="" set STREAM_PATH=%~2
set RTSP_URL=rtsp://%SERVER_IP%:8554/%STREAM_PATH%

echo  [INFO] Conectando a: %RTSP_URL%
echo  [INFO] Player: MPV (ultra-low-latency)
echo  [INFO] Transporte: UDP (menor latencia)
echo.
echo  Uso: start-viewer.bat [IP_SERVIDOR] [STREAM_NAME]
echo  Ex:  start-viewer.bat 192.168.1.100 drone
echo.

:: Tentar MPV portatil local primeiro (menor latencia)
if exist "%~dp0mpv\mpv.exe" (
    echo  [OK] Usando MPV Player (Local/Portable)
    echo  --------------------------------------------------------
    echo.
    "%~dp0mpv\mpv.exe" --profile=low-latency ^
        --untimed ^
        --no-cache ^
        --rtsp-transport=udp ^
        --hwdec=auto ^
        --vo=gpu ^
        --no-osc ^
        --force-window=immediate ^
        --keep-open=no ^
        --idle=no ^
        --title="DroneStream Live [%SERVER_IP%]" ^
        --osd-msg1="DroneStream | ${media-title}" ^
        "%RTSP_URL%"
    goto :end
)

:: Tentar MPV global
where mpv >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando MPV Player (Global)
    echo  --------------------------------------------------------
    echo.
    mpv --profile=low-latency ^
        --untimed ^
        --no-cache ^
        --rtsp-transport=udp ^
        --hwdec=auto ^
        --vo=gpu ^
        --no-osc ^
        --force-window=immediate ^
        --keep-open=no ^
        --idle=no ^
        --title="DroneStream Live [%SERVER_IP%]" ^
        --osd-msg1="DroneStream | ${media-title}" ^
        "%RTSP_URL%"
    goto :end
)

:: Tentar ffplay como fallback
where ffplay >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando ffplay (FFmpeg)
    echo  --------------------------------------------------------
    echo.
    ffplay -hide_banner ^
           -rtsp_transport udp ^
           -fflags nobuffer+fastseek+flush_packets ^
           -analyzeduration 100000 ^
           -probesize 4096 ^
           -flags low_delay ^
           -framedrop ^
           -sync video ^
           -an ^
           -loglevel error ^
           -window_title "DroneStream Live [%SERVER_IP%]" ^
           "%RTSP_URL%"
    goto :end
)

:: Fallback para VLC
where vlc >nul 2>&1
if %errorlevel%==0 (
    echo  [OK] Usando VLC (latencia maior que MPV)
    echo  --------------------------------------------------------
    echo.
    vlc --network-caching=0 ^
        --clock-jitter=0 ^
        --rtsp-caching=0 ^
        --sout-mux-caching=0 ^
        "%RTSP_URL%"
    goto :end
)

:: Nenhum player encontrado
echo  [ERRO] Nenhum player encontrado!
echo  [ERRO] Instale um dos seguintes:
echo.
echo    MPV (recomendado):
echo      winget install mpv-player.mpv
echo.
echo    FFmpeg (ffplay):
echo      winget install Gyan.FFmpeg
echo.
echo    VLC:
echo      winget install VideoLAN.VLC
echo.

:end
pause
