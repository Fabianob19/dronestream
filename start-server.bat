@echo off
title DroneStream Server
color 0A

echo.
echo  ╔══════════════════════════════════════════════════╗
echo  ║         DRONESTREAM SERVER - MediaMTX             ║
echo  ║   Ultra-Baixa Latencia para Streaming de Drones   ║
echo  ╚══════════════════════════════════════════════════╝
echo.

:: Detectar IP local
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
    for /f "tokens=1" %%b in ("%%a") do set LOCAL_IP=%%b
)

echo  [INFO] IP do servidor: %LOCAL_IP%
echo  [INFO] Porta RTMP: 1935 (entrada do drone)
echo  [INFO] Porta RTSP: 8554 (saida para viewer)
echo  [INFO] API: http://%LOCAL_IP%:9997
echo.
echo  ══════════════════════════════════════════════════
echo   DRONE deve apontar para:
echo   rtmp://%LOCAL_IP%:1935/drone
echo.
echo   VIEWER deve conectar em:
echo   rtsp://%LOCAL_IP%:8554/drone
echo  ══════════════════════════════════════════════════
echo.
echo  Pressione Ctrl+C para parar o servidor
echo  ──────────────────────────────────────────────────
echo.

:: Iniciar MediaMTX
cd /d "%~dp0mediamtx"
if exist mediamtx.exe (
    mediamtx.exe
) else (
    echo  [ERRO] mediamtx.exe nao encontrado!
    echo  [ERRO] Execute setup.ps1 primeiro:
    echo         powershell -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
    pause
)
