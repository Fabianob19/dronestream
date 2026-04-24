#################################################################
# DroneStream - Monitor de Status
# Verifica se o servidor está rodando e mostra streams ativos
#################################################################

$ErrorActionPreference = "SilentlyContinue"

function Write-Color($text, $color) { Write-Host $text -ForegroundColor $color }

# Configuração
$apiUrl = "http://localhost:9997"

Clear-Host
Write-Color "╔══════════════════════════════════════════════════╗" Cyan
Write-Color "║         DRONESTREAM - MONITOR                    ║" Cyan
Write-Color "╚══════════════════════════════════════════════════╝" Cyan
Write-Host ""

# Loop de monitoramento
$refreshInterval = 3

while ($true) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    
    # Verificar se o servidor está rodando
    $serverRunning = $false
    try {
        $response = Invoke-RestMethod -Uri "$apiUrl/v3/paths/list" -TimeoutSec 2
        $serverRunning = $true
    } catch {}

    # Limpar e redesenhar
    $cursorTop = [Console]::CursorTop
    if ($cursorTop -gt 5) {
        [Console]::SetCursorPosition(0, 5)
    }

    Write-Host "  [$timestamp] " -NoNewline
    
    if ($serverRunning) {
        Write-Color "● SERVIDOR ONLINE" Green
        Write-Host ""
        
        # Listar streams ativos
        $paths = $response.items
        
        if ($paths -and $paths.Count -gt 0) {
            $activeStreams = $paths | Where-Object { $_.source -and $_.source.type }
            
            if ($activeStreams -and $activeStreams.Count -gt 0) {
                Write-Color "  📡 Streams ativos:" Yellow
                foreach ($path in $activeStreams) {
                    $name = $path.name
                    $sourceType = $path.source.type
                    $readers = if ($path.readers) { $path.readers.Count } else { 0 }
                    
                    Write-Host "    ├─ " -NoNewline
                    Write-Color "/$name" White -NoNewline
                    Write-Host " | Fonte: $sourceType | Viewers: $readers"
                    
                    # Info de tracks se disponível
                    if ($path.tracks) {
                        foreach ($track in $path.tracks) {
                            $codec = $track.codec
                            Write-Host "    │  └─ Track: $codec"
                        }
                    }
                }
            } else {
                Write-Color "  ⏳ Nenhum stream ativo (aguardando drone...)" Gray
                Write-Host "     Drone deve enviar para: rtmp://localhost:1935/drone"
            }
        } else {
            Write-Color "  ⏳ Nenhum stream ativo (aguardando drone...)" Gray
            Write-Host "     Drone deve enviar para: rtmp://localhost:1935/drone"
        }
        
        # Buscar métricas adicionais
        try {
            $configResp = Invoke-RestMethod -Uri "$apiUrl/v3/config/global/get" -TimeoutSec 2
            Write-Host ""
            Write-Color "  ⚙️  Config:" Gray
            Write-Host "    RTMP: :1935 | RTSP: :8554 | API: :9997"
        } catch {}
        
    } else {
        Write-Color "● SERVIDOR OFFLINE" Red
        Write-Host ""
        Write-Color "  [ERRO] MediaMTX não está rodando!" Red
        Write-Color "  [INFO] Execute: start-server.bat" Yellow
    }
    
    # Uso de recursos
    Write-Host ""
    $process = Get-Process -Name "mediamtx" -ErrorAction SilentlyContinue
    if ($process) {
        $cpuPercent = [math]::Round($process.CPU, 1)
        $memMB = [math]::Round($process.WorkingSet64 / 1MB, 1)
        Write-Color "  💻 Recursos:" Gray
        Write-Host "    CPU: ${cpuPercent}s | RAM: ${memMB}MB | PID: $($process.Id)"
    }
    
    Write-Host ""
    Write-Color "  [Atualiza a cada ${refreshInterval}s | Ctrl+C para sair]" DarkGray
    Write-Host ""
    
    Start-Sleep -Seconds $refreshInterval
    
    # Voltar ao topo para redesenhar
    [Console]::SetCursorPosition(0, 4)
}
