@echo off
REM restart-slskd.bat
REM Kills any running slskd instance and restarts it.
REM Run as Administrator.
REM
REM IMPORTANT: The /D parameter sets the working directory, which determines
REM which slskd.yml config file is loaded. Do not change this without reading
REM docs/ARCHITECTURE.md first.

echo Stopping existing slskd instance...
taskkill /F /IM slskd.exe >nul 2>&1

echo Waiting 3 seconds...
timeout /t 3 /nobreak >nul

echo Starting slskd...
start "" /D "C:\Program Files\slskd" "C:\Program Files\slskd\slskd.exe"

echo slskd started. Wait approximately 10 seconds before running Soularr.
