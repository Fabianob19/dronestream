@echo off
title DroneStream Server
chcp 65001 >nul

:: Habilitar suporte nativo a cores ANSI no Windows (elimina as interrogacoes/quadrados de cores)
reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1

:: Executar detector inteligente de redes (Wi-Fi, Ethernet, ZeroTier, etc.)
if exist "%~dp0show-network.ps1" (
    powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0show-network.ps1"
) else (
    echo.
    echo  ==================================================
    echo   DRONESTREAM SERVER - MediaMTX
    echo   Ultra-Baixa Latencia para Streaming de Drones
    echo  ==================================================
    echo.
)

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
