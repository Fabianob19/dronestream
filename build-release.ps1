$ErrorActionPreference = "Stop"
$releaseDir = "f:\servidor\DroneStream-Release"
$zipPath = "f:\servidor\DroneStream-Release.zip"

Write-Host "Preparando arquivos para Release..."
if (Test-Path $releaseDir) { Remove-Item $releaseDir -Recurse -Force }
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

New-Item -ItemType Directory -Path $releaseDir | Out-Null

$items = @(
    "mediamtx.yml",
    "setup.ps1",
    "show-network.ps1",
    "install-mpv.ps1",
    "start-server.bat",
    "start-viewer.bat",
    "test-stream.bat",
    "monitor.ps1",
    "README.md",
    "GUIA-COMPLETO.md",
    "mediamtx",
    "mpv"
)

foreach ($item in $items) {
    $src = "f:\servidor\$item"
    $dst = "$releaseDir\$item"
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination $dst -Recurse -Force
        Write-Host "Copiado: $item"
    } else {
        Write-Host "Aviso: $item nao encontrado." -ForegroundColor Yellow
    }
}

Write-Host "Compactando arquivos (isso pode levar alguns segundos)..."
Compress-Archive -Path "$releaseDir\*" -DestinationPath $zipPath

Write-Host "Limpando pasta temporaria..."
Remove-Item $releaseDir -Recurse -Force

Write-Host "=============================================" -ForegroundColor Green
Write-Host "Release gerado com sucesso!" -ForegroundColor Green
Write-Host "Caminho: $zipPath" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green
