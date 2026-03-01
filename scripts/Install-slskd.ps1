# Install-slskd.ps1
# Downloads and installs (or updates) slskd on Windows.
# Run as Administrator.

#Requires -RunAsAdministrator

param(
    [string]$InstallDir = "C:\Program Files\slskd",
    [string]$Version = "latest"
)

$ErrorActionPreference = "Stop"

Write-Host "=== slskd Installer ===" -ForegroundColor Cyan

if ($Version -eq "latest") {
    Write-Host "Fetching latest slskd release version..." -ForegroundColor Yellow
    $releaseInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/slskd/slskd/releases/latest"
    $Version = $releaseInfo.tag_name
    Write-Host "Latest version: $Version" -ForegroundColor Green
}

$fileName = "slskd-$Version-win-x64.zip"
$downloadUrl = "https://github.com/slskd/slskd/releases/download/$Version/$fileName"
$tempZip = "$env:TEMP\slskd.zip"

Write-Host "Downloading $fileName..." -ForegroundColor Yellow
Invoke-WebRequest -Uri $downloadUrl -OutFile $tempZip -UseBasicParsing

$existing = Get-Process slskd -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "Stopping existing slskd process..." -ForegroundColor Yellow
    Stop-Process -Name slskd -Force
    Start-Sleep -Seconds 3
}

Write-Host "Extracting to $InstallDir..." -ForegroundColor Yellow
if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir | Out-Null
}

Expand-Archive -Path $tempZip -DestinationPath $InstallDir -Force
Remove-Item $tempZip

Write-Host "slskd $Version installed to $InstallDir" -ForegroundColor Green

$configPath = Join-Path $InstallDir "slskd.yml"
if (-not (Test-Path $configPath)) {
    Write-Host ""
    Write-Host "No config found at $configPath." -ForegroundColor Yellow
    Write-Host "Copy config\slskd.example.yml from this repo to $configPath" -ForegroundColor Yellow
    Write-Host "and fill in your Soulseek credentials and API key." -ForegroundColor Yellow
} else {
    Write-Host "Existing config found at $configPath - not overwriting." -ForegroundColor Green
}

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Configure $configPath"
Write-Host "  2. Run scripts\restart-slskd.bat as Administrator"
Write-Host "  3. Test: Invoke-RestMethod -Uri 'http://localhost:5030/api/v0/application' -Headers @{'X-API-Key'='YOUR_KEY'}"
