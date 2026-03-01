# Install-SoularrService.ps1
# Installs Soularr as a Windows service using nssm.
# Run as Administrator.
# Download nssm from https://nssm.cc/download

#Requires -RunAsAdministrator

param(
    [string]$SoularrDir = "C:\Scripts\Soularr\soularr",
    [string]$ServiceName = "Soularr"
)

$ErrorActionPreference = "Stop"

Write-Host "=== Soularr Service Installer ===" -ForegroundColor Cyan

try {
    nssm version | Out-Null
    Write-Host "nssm found." -ForegroundColor Green
} catch {
    Write-Host "ERROR: nssm not found in PATH." -ForegroundColor Red
    Write-Host "Download from https://nssm.cc/download and add to PATH." -ForegroundColor Red
    exit 1
}

Write-Host "Finding Python executable..." -ForegroundColor Yellow
$pythonPath = python -c "import sys; print(sys.executable)" 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Cannot find Python." -ForegroundColor Red
    exit 1
}
Write-Host "Python: $pythonPath" -ForegroundColor Green

if ($pythonPath -like "*WindowsApps*") {
    Write-Host ""
    Write-Host "CRITICAL: Python is the Windows Store stub." -ForegroundColor Red
    Write-Host "This WILL NOT work as a service." -ForegroundColor Red
    Write-Host "Install the full Python from https://python.org/downloads/ first." -ForegroundColor Red
    $continue = Read-Host "Force continue anyway? (y/N)"
    if ($continue -ne "y") { exit 1 }
}

$soularrScript = Join-Path $SoularrDir "soularr.py"
if (-not (Test-Path $soularrScript)) {
    Write-Host "ERROR: soularr.py not found at $soularrScript" -ForegroundColor Red
    Write-Host "Run Install-Soularr.ps1 first, or check the SoularrDir parameter." -ForegroundColor Red
    exit 1
}

$logsDir = Join-Path $SoularrDir "logs"
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir | Out-Null
}

$stdoutLog = Join-Path $logsDir "soularr-output.log"
$stderrLog  = Join-Path $logsDir "soularr-error.log"

$existing = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "Removing existing $ServiceName service..." -ForegroundColor Yellow
    if ($existing.Status -eq "Running") {
        nssm stop $ServiceName
        Start-Sleep -Seconds 3
    }
    nssm remove $ServiceName confirm
    Start-Sleep -Seconds 2
}

Write-Host "Installing $ServiceName service..." -ForegroundColor Yellow

nssm install $ServiceName $pythonPath $soularrScript
nssm set $ServiceName AppDirectory $SoularrDir
nssm set $ServiceName DisplayName "Soularr - Soulseek bridge for Lidarr"
nssm set $ServiceName Description "Polls Lidarr for wanted albums and queues downloads via slskd/Soulseek"
nssm set $ServiceName Start SERVICE_AUTO_START
nssm set $ServiceName AppStdout $stdoutLog
nssm set $ServiceName AppStderr $stderrLog
nssm set $ServiceName AppRotateFiles 1
nssm set $ServiceName AppRotateOnline 1
nssm set $ServiceName AppRotateBytes 10485760

Write-Host ""
Write-Host "Service configuration:" -ForegroundColor Cyan
Write-Host "  Application : $(nssm get $ServiceName Application)"
Write-Host "  Parameters  : $(nssm get $ServiceName AppParameters)"
Write-Host "  Directory   : $(nssm get $ServiceName AppDirectory)"
Write-Host "  Stdout log  : $stdoutLog"
Write-Host "  Stderr log  : $stderrLog"
Write-Host ""
Write-Host "To start the service:" -ForegroundColor Green
Write-Host "  Start-Service $ServiceName"
Write-Host ""
Write-Host "To check status:"
Write-Host "  Get-Service $ServiceName"
