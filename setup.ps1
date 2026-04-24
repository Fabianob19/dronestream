#################################################################
# DroneStream - Script de Instalacao Automatica
# Baixa e configura MediaMTX + MPV para Windows
#################################################################

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Cores
function Write-Color($text, $color) { Write-Host $text -ForegroundColor $color }

Write-Host ""
Write-Color "========================================================" Cyan
Write-Color "       DRONESTREAM - SETUP AUTOMATICO                   " Cyan
Write-Color "   Servidor Ultra-Baixa Latencia para Drones            " Cyan
Write-Color "========================================================" Cyan
Write-Host ""

$baseDir = $PSScriptRoot
if (-not $baseDir) { $baseDir = (Get-Location).Path }

# ============================================================
# 1. BAIXAR MEDIAMTX
# ============================================================
Write-Color "[1/4] Baixando MediaMTX..." Yellow

$mediamtxDir = Join-Path $baseDir "mediamtx"
if (-not (Test-Path $mediamtxDir)) {
    New-Item -ItemType Directory -Path $mediamtxDir -Force | Out-Null
}

$mediamtxExe = Join-Path $mediamtxDir "mediamtx.exe"

if (Test-Path $mediamtxExe) {
    Write-Color "  [OK] MediaMTX ja instalado!" Green
} else {
    Write-Color "  [>>] Buscando ultima versao do GitHub..." Gray

    # Buscar ultima release
    $headers = @{ "User-Agent" = "DroneStream-Setup" }
    try {
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/bluenviron/mediamtx/releases/latest" -Headers $headers
        $version = $release.tag_name
        Write-Color "  [>>] Versao encontrada: $version" Gray

        # Encontrar asset Windows AMD64
        $asset = $release.assets | Where-Object { $_.name -like "*windows_amd64*" } | Select-Object -First 1

        if (-not $asset) {
            Write-Color "  [ERRO] Nao foi possivel encontrar o binario para Windows 64-bit!" Red
            exit 1
        }

        $zipPath = Join-Path $mediamtxDir "mediamtx.zip"
        $assetName = $asset.name
        Write-Color "  [>>] Baixando $assetName..." Gray

        # Download
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath -Headers $headers

        # Extrair
        Write-Color "  [>>] Extraindo..." Gray
        Expand-Archive -Path $zipPath -DestinationPath $mediamtxDir -Force
        Remove-Item $zipPath -Force

        if (Test-Path $mediamtxExe) {
            Write-Color "  [OK] MediaMTX $version instalado com sucesso!" Green
        } else {
            Write-Color "  [ERRO] mediamtx.exe nao encontrado apos extracao!" Red
            exit 1
        }
    }
    catch {
        $errMsg = $_.Exception.Message
        Write-Color "  [ERRO] Erro ao baixar MediaMTX: $errMsg" Red
        Write-Color "  [TIP] Baixe manualmente de: https://github.com/bluenviron/mediamtx/releases" Yellow
        exit 1
    }
}

# ============================================================
# 2. COPIAR CONFIGURACAO
# ============================================================
Write-Color "[2/4] Configurando MediaMTX..." Yellow

$configSrc = Join-Path $baseDir "mediamtx.yml"
$configDst = Join-Path $mediamtxDir "mediamtx.yml"

if (Test-Path $configSrc) {
    Copy-Item -Path $configSrc -Destination $configDst -Force
    Write-Color "  [OK] Configuracao copiada!" Green
} else {
    Write-Color "  [WARN] mediamtx.yml nao encontrado na raiz. Usando config padrao." Yellow
}

# ============================================================
# 3. INSTALAR MPV (Viewer)
# ============================================================
Write-Color "[3/4] Verificando MPV Player..." Yellow

$mpvInstalled = $false

# Verificar se MPV ja esta no PATH
try {
    $mpvCheck = Get-Command mpv -ErrorAction SilentlyContinue
    if ($mpvCheck) {
        $mpvInstalled = $true
        $mpvPath = $mpvCheck.Source
        Write-Color "  [OK] MPV ja instalado: $mpvPath" Green
    }
} catch {}

if (-not $mpvInstalled) {
    Write-Color "  [>>] MPV nao encontrado. Baixando versao portable local..." Gray
    $installMpvScript = Join-Path $baseDir "install-mpv.ps1"
    if (Test-Path $installMpvScript) {
        try {
            & powershell -ExecutionPolicy Bypass -File $installMpvScript
            if (Test-Path (Join-Path $baseDir "mpv\mpv.exe")) {
                Write-Color "  [OK] MPV Portable instalado com sucesso na pasta mpv!" Green
                $mpvInstalled = $true
            } else {
                Write-Color "  [WARN] Falha ao extrair o MPV Portable." Yellow
            }
        } catch {
            Write-Color "  [WARN] Nao foi possivel rodar o script de instalacao do MPV." Yellow
        }
    } else {
        Write-Color "  [WARN] Script install-mpv.ps1 nao encontrado." Yellow
    }
}

# ============================================================
# 4. VERIFICAR FFMPEG (para testes)
# ============================================================
Write-Color "[4/4] Verificando FFmpeg..." Yellow

$ffmpegInstalled = $false
try {
    $ffmpegCheck = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpegCheck) {
        $ffmpegInstalled = $true
        $ffmpegPath = $ffmpegCheck.Source
        Write-Color "  [OK] FFmpeg encontrado: $ffmpegPath" Green
    }
} catch {}

if (-not $ffmpegInstalled) {
    Write-Color "  [WARN] FFmpeg nao encontrado (opcional, so para testes)." Yellow
    Write-Color "  [TIP] Instale: winget install Gyan.FFmpeg" Yellow
}

# ============================================================
# RESUMO
# ============================================================
Write-Host ""
Write-Color "========================================================" Green
Write-Color "           INSTALACAO COMPLETA!                         " Green
Write-Color "========================================================" Green
Write-Host ""

# Detectar IP local
$localIP = "localhost"
try {
    $ipObj = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch "Loopback" -and $_.PrefixOrigin -ne "WellKnown" } | Select-Object -First 1
    if ($ipObj) { $localIP = $ipObj.IPAddress }
} catch {}

Write-Color "COMO USAR:" White
Write-Host ""
Write-Color "  1. Iniciar o servidor:" Cyan
Write-Color "     .\start-server.bat" White
Write-Host ""
Write-Color "  2. Configurar o drone (RTMP URL):" Cyan
Write-Color "     rtmp://$($localIP):1935/drone" Yellow
Write-Host ""
Write-Color "  3. Abrir o viewer:" Cyan
Write-Color "     .\start-viewer.bat" White
Write-Host ""
Write-Color "  4. Testar sem drone (stream simulado):" Cyan
Write-Color "     .\test-stream.bat" White
Write-Host ""
Write-Color "Monitoramento:" Cyan
Write-Color "     .\monitor.ps1" White
Write-Host ""
Write-Color "IP do servidor: $localIP" Yellow
Write-Color "RTMP (drone):   rtmp://$($localIP):1935/drone" Yellow
Write-Color "RTSP (viewer):  rtsp://$($localIP):8554/drone" Yellow
Write-Color "API:            http://$($localIP):9997/v3/paths/list" Yellow
Write-Host ""
