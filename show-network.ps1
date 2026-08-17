# DroneStream - Detector e Exibidor de Redes
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Show-ColorLine {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

Write-Host ""
Show-ColorLine "  ================================================================" "Cyan"
Show-ColorLine "                   DRONESTREAM SERVER - MediaMTX                  " "Cyan"
Show-ColorLine "             Ultra-Baixa Latencia para Streaming de Drones        " "Cyan"
Show-ColorLine "  ================================================================" "Cyan"
Write-Host ""

$ipAddresses = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
    $_.IPAddress -ne "127.0.0.1" -and $_.IPAddress -notmatch "^169\.254\."
}

$adaptersFound = @()

foreach ($ip in $ipAddresses) {
    $adapter = Get-NetAdapter -InterfaceIndex $ip.InterfaceIndex -ErrorAction SilentlyContinue
    if ($adapter -and $adapter.Status -eq "Up") {
        $desc = $adapter.InterfaceDescription
        $name = $adapter.Name
        $isVirtual = ($desc -match "Virtual|VPN|ZeroTier|Hamachi|Radmin|TAP|Tailscale|Hyper-V|VMware|NDIS") -or ($name -match "ZeroTier|Hamachi|Radmin|vEthernet")
        
        $adaptersFound += [PSCustomObject]@{
            Name        = $name
            Description = $desc
            IP          = $ip.IPAddress
            IsVirtual   = $isVirtual
        }
    }
}

$physicalAdapters = @($adaptersFound | Where-Object { -not $_.IsVirtual })
$virtualAdapters  = @($adaptersFound | Where-Object { $_.IsVirtual })

if ($physicalAdapters.Count -gt 0) {
    Show-ColorLine "  >> [REDE LOCAL - WI-FI / CABO / ROTEADOR]" "Green"
    foreach ($ad in $physicalAdapters) {
        $ip = $ad.IP
        $n = $ad.Name
        $d = $ad.Description
        Show-ColorLine "  * Placa: $n ($d)" "White"
        Show-ColorLine "    - IP:          $ip" "Yellow"
        Show-ColorLine "    - Drone RTMP:  rtmp://$ip`:1935/drone" "Cyan"
        Show-ColorLine "    - vMix RTSP:   rtsp://$ip`:8554/drone" "Cyan"
        Write-Host ""
    }
}

if ($virtualAdapters.Count -gt 0) {
    Show-ColorLine "  >> [REDES VIRTUAIS / VPNS (ZeroTier, Hamachi, etc.)]" "Magenta"
    foreach ($ad in $virtualAdapters) {
        $ip = $ad.IP
        $n = $ad.Name
        $d = $ad.Description
        Show-ColorLine "  * Adaptador: $n ($d)" "White"
        Show-ColorLine "    - IP:          $ip" "Yellow"
        Show-ColorLine "    - Drone RTMP:  rtmp://$ip`:1935/drone" "Cyan"
        Show-ColorLine "    - vMix RTSP:   rtsp://$ip`:8554/drone" "Cyan"
        Write-Host ""
    }
}

if ($adaptersFound.Count -eq 0) {
    Show-ColorLine "  [AVISO] Nenhuma placa de rede ativa com IP valido detectada." "Yellow"
    Show-ColorLine "          Verifique se o Wi-Fi ou Cabo de rede esta conectado." "Yellow"
    Write-Host ""
}

Show-ColorLine "  >> [CONEXAO LOCAL - MESMO COMPUTADOR]" "DarkGray"
Show-ColorLine "     - vMix / OBS / Player Local: rtsp://127.0.0.1:8554/drone" "Gray"
Show-ColorLine "     - API de Status:            http://127.0.0.1:9997/v3/paths/list" "Gray"
Write-Host ""
Show-ColorLine "  ----------------------------------------------------------------" "DarkCyan"
Show-ColorLine "  [INFO] O MediaMTX escuta em TODAS as redes acima simultaneamente." "DarkGray"
Show-ColorLine "  [INFO] Pressione Ctrl+C para encerrar o servidor a qualquer momento." "DarkGray"
Show-ColorLine "  ----------------------------------------------------------------" "DarkCyan"
Write-Host ""
