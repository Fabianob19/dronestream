$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host " Instalando MPV Player automaticamente..." -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

$mpvDir = Join-Path $PSScriptRoot "mpv"
if (Test-Path $mpvDir) {
    Remove-Item -Path $mpvDir -Recurse -Force
}
New-Item -ItemType Directory -Path $mpvDir | Out-Null

$tempDir = Join-Path $env:TEMP "dronestream_mpv_setup"
if (-not (Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir | Out-Null
}

$7zUrl = "https://www.7-zip.org/a/7zr.exe"
$7zPath = Join-Path $tempDir "7zr.exe"

Write-Host "[1/3] Baixando extrator (7-Zip)..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $7zUrl -OutFile $7zPath -UseBasicParsing

Write-Host "[2/3] Buscando MPV mais recente..." -ForegroundColor Yellow
$apiUrl = "https://api.github.com/repos/shinchiro/mpv-winbuild-cmake/releases/latest"
$release = Invoke-RestMethod -Uri $apiUrl -UseBasicParsing
$asset = $release.assets | Where-Object { $_.name -match "mpv-x86_64-v3-.*\.7z" } | Select-Object -First 1

if (-not $asset) {
    Write-Host "Erro: Nao foi possivel encontrar o arquivo do MPV." -ForegroundColor Red
    exit 1
}

$mpvUrl = $asset.browser_download_url
$mpvArchive = Join-Path $tempDir "mpv.7z"

Write-Host "      Baixando: $($asset.name)" -ForegroundColor Gray
Invoke-WebRequest -Uri $mpvUrl -OutFile $mpvArchive -UseBasicParsing

Write-Host "[3/3] Extraindo MPV..." -ForegroundColor Yellow
$extractCmd = "& '$7zPath' x '$mpvArchive' -o'$mpvDir' -y"
Invoke-Expression $extractCmd | Out-Null

Write-Host "Limpando arquivos temporarios..." -ForegroundColor Gray
Remove-Item -Path $tempDir -Recurse -Force

if (Test-Path (Join-Path $mpvDir "mpv.exe")) {
    Write-Host "=========================================" -ForegroundColor Green
    Write-Host " MPV instalado com sucesso na pasta mpv!" -ForegroundColor Green
    Write-Host "=========================================" -ForegroundColor Green
} else {
    Write-Host "Erro na extracao do MPV." -ForegroundColor Red
}
