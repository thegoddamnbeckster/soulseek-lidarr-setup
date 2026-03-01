# Verify-Setup.ps1
# Quick health check for your slskd/Soularr/Lidarr setup.
# Edit the parameters below before running.

param(
    [string]$SlskdUrl     = "http://localhost:5030",
    [string]$SlskdApiKey  = "YOUR_SLSKD_API_KEY",
    [string]$LidarrUrl    = "http://localhost:8686",
    [string]$LidarrApiKey = "YOUR_LIDARR_API_KEY",
    [string]$SoularrDir   = "C:\Scripts\Soularr\soularr",
    [string]$ServiceName  = "Soularr"
)

$pass = 0
$fail = 0

function Check($label, $test) {
    try {
        $result = & $test
        if ($result) {
            Write-Host "  [PASS] $label" -ForegroundColor Green
            $script:pass++
        } else {
            Write-Host "  [FAIL] $label" -ForegroundColor Red
            $script:fail++
        }
    } catch {
        Write-Host "  [FAIL] $label - $($_.Exception.Message)" -ForegroundColor Red
        $script:fail++
    }
}

Write-Host ""
Write-Host "=== slskd ===" -ForegroundColor Cyan

Check "slskd process running" {
    $null -ne (Get-Process slskd -ErrorAction SilentlyContinue)
}

Check "slskd API responding" {
    $r = Invoke-RestMethod -Uri "$SlskdUrl/api/v0/application" `
      -Headers @{"X-API-Key"=$SlskdApiKey} -ErrorAction Stop
    $r -ne $null
}

Check "slskd connected to Soulseek" {
    $r = Invoke-RestMethod -Uri "$SlskdUrl/api/v0/application" `
      -Headers @{"X-API-Key"=$SlskdApiKey} -ErrorAction Stop
    $r.server.isLoggedIn -eq $true
}

Write-Host ""
Write-Host "=== Lidarr ===" -ForegroundColor Cyan

Check "Lidarr API responding" {
    $r = Invoke-RestMethod -Uri "$LidarrUrl/api/v1/system/status" `
      -Headers @{"X-Api-Key"=$LidarrApiKey} -ErrorAction Stop
    $r -ne $null
}

Check "Lidarr has wanted albums" {
    $r = Invoke-RestMethod -Uri "$LidarrUrl/api/v1/wanted/missing?pageSize=1" `
      -Headers @{"X-Api-Key"=$LidarrApiKey} -ErrorAction Stop
    $r.totalRecords -gt 0
}

Write-Host ""
Write-Host "=== Soularr ===" -ForegroundColor Cyan

Check "Soularr script exists" {
    Test-Path (Join-Path $SoularrDir "soularr.py")
}

Check "Soularr config.ini exists" {
    Test-Path (Join-Path $SoularrDir "config.ini")
}

Check "Soularr service installed" {
    $null -ne (Get-Service -Name $ServiceName -ErrorAction SilentlyContinue)
}

Check "Soularr service running" {
    $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    $svc -ne $null -and $svc.Status -eq "Running"
}

Write-Host ""
Write-Host "=== Python ===" -ForegroundColor Cyan

Check "Python executable found" {
    python -c "import sys; print(sys.executable)" 2>&1 | Out-Null
    $LASTEXITCODE -eq 0
}

Check "Python is NOT the Windows Store stub" {
    $path = python -c "import sys; print(sys.executable)" 2>&1
    $path -notlike "*WindowsApps*"
}

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
$color = if ($fail -eq 0) { "Green" } else { "Yellow" }
Write-Host "Results: $pass passed, $fail failed" -ForegroundColor $color

if ($fail -gt 0) {
    Write-Host "See docs/TROUBLESHOOTING.md for help." -ForegroundColor Yellow
}
