# Install-Soularr.ps1
# Clones Soularr and installs Python dependencies.
# Run as Administrator.

#Requires -RunAsAdministrator

param(
    [string]$InstallDir = "C:\Scripts\Soularr"
)

$ErrorActionPreference = "Stop"

Write-Host "=== Soularr Installer ===" -ForegroundColor Cyan

Write-Host "Checking Python installation..." -ForegroundColor Yellow
try {
    $pythonPath = python -c "import sys; print(sys.executable)" 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Python command failed" }
    Write-Host "Python found at: $pythonPath" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Python not found or not working." -ForegroundColor Red
    Write-Host "Install Python from https://python.org/downloads/" -ForegroundColor Red
    Write-Host "Do NOT use the Windows Store version - use the full installer." -ForegroundColor Red
    exit 1
}

if ($pythonPath -like "*WindowsApps*") {
    Write-Host "WARNING: You appear to be using the Windows Store Python stub." -ForegroundColor Red
    Write-Host "This will NOT work for Windows services. Install from python.org instead." -ForegroundColor Red
    $continue = Read-Host "Continue anyway? (y/N)"
    if ($continue -ne "y") { exit 1 }
}

Write-Host "Checking git..." -ForegroundColor Yellow
try {
    git --version | Out-Null
    Write-Host "Git found." -ForegroundColor Green
} catch {
    Write-Host "ERROR: git not found. Install from https://git-scm.com/" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir | Out-Null
}

$soularrDir = Join-Path $InstallDir "soularr"
if (Test-Path $soularrDir) {
    Write-Host "Soularr directory exists, pulling latest..." -ForegroundColor Yellow
    Push-Location $soularrDir
    git pull
    Pop-Location
} else {
    Write-Host "Cloning Soularr..." -ForegroundColor Yellow
    Push-Location $InstallDir
    git clone https://github.com/mrusse/soularr.git
    Pop-Location
}

Write-Host "Installing Python dependencies..." -ForegroundColor Yellow
Push-Location $soularrDir
pip install -r requirements.txt
Pop-Location

$logsDir = Join-Path $soularrDir "logs"
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir | Out-Null
}

$configPath = Join-Path $soularrDir "config.ini"
if (-not (Test-Path $configPath)) {
    Write-Host ""
    Write-Host "No config.ini found." -ForegroundColor Yellow
    Write-Host "Copy config\soularr.example.ini from this repo to:" -ForegroundColor Yellow
    Write-Host "  $configPath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Soularr installed to: $soularrDir" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Configure $configPath"
Write-Host "  2. Test: cd $soularrDir; python soularr.py 2>&1"
Write-Host "  3. Install as a service: .\scripts\Install-SoularrService.ps1"
