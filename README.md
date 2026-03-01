# soulseek-lidarr-setup

Automated music acquisition pipeline on Windows using **slskd** (Soulseek daemon),
**Soularr** (Python bridge), and **Lidarr** (music collection manager).

---

## What This Does

```
Lidarr (wanted albums list)
        |
        v
Soularr (Python script - bridges Lidarr and slskd)
        |
        v
slskd API --> Soulseek P2P Network
        |
        v
Downloads to configured download directory
        |
        v
Lidarr imports to music library
```

Soularr reads Lidarr's wanted albums list, searches Soulseek for each one via slskd's API,
and queues matching downloads. Lidarr then picks up completed downloads and imports them.

---

## Prerequisites

- Windows 10/11
- [Lidarr](https://lidarr.audio/) installed and running
- [Python 3.x](https://www.python.org/downloads/) installed (real installer, NOT the Windows Store version)
- [nssm](https://nssm.cc/) for running Soularr as a Windows service (optional)
- A [Soulseek](https://www.slsknet.org/) account
- Git (for cloning Soularr)

> **Important:** The Windows Store Python stub (`C:\Users\<you>\AppData\Local\Microsoft\WindowsApps\python.exe`)
> does **not** work for Windows services. You need a real Python installation. Check your actual path with:
> ```powershell
> python -c "import sys; print(sys.executable)"
> ```

---

## Installation

### Step 1 - Install slskd

Download the latest Windows release from the [slskd releases page](https://github.com/slskd/slskd/releases).

Extract to `C:\Program Files\slskd\` or run:

```powershell
.\scripts\Install-slskd.ps1
```


> **Critical:** slskd on Windows loads its config from **`%LOCALAPPDATA%\slskd\slskd.yml`** by default
> when run without a working directory set. BUT if you start it via a batch file that sets the working
> directory to `C:\Program Files\slskd`, it loads from **`C:\Program Files\slskd\slskd.yml`** instead.
> Know which one you're editing. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for details.

### Step 2 - Configure slskd

Copy the example config and fill in your values:

```powershell
Copy-Item "config\slskd.example.yml" "C:\Program Files\slskd\slskd.yml"
notepad "C:\Program Files\slskd\slskd.yml"
```

Critical fields:
- `soulseek.username` / `soulseek.password` - your Soulseek credentials
- `web.authentication.api_keys.<name>.key` - generate a random 64+ character string

> **Tip:** If you use SoulseekQt or another client on the same account, create a
> **separate dedicated Soulseek account** for slskd. Two simultaneous logins will conflict.

### Step 3 - Create slskd start script

Create a batch file (see `scripts\restart-slskd.bat`) to start slskd from the correct working directory:

```bat
@echo off
taskkill /F /IM slskd.exe >nul 2>&1
timeout /t 3 /nobreak >nul
start "" /D "C:\Program Files\slskd" "C:\Program Files\slskd\slskd.exe"
```

Run as Administrator. Wait ~10 seconds after starting before running Soularr.

### Step 4 - Test the slskd API

```powershell
Invoke-RestMethod `
  -Uri "http://localhost:5030/api/v0/application" `
  -Headers @{"X-API-Key"="YOUR_API_KEY_HERE"}
```

200 OK with JSON = working. 401 = see [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

### Step 5 - Install Soularr

```powershell
.\scripts\Install-Soularr.ps1
```

Or manually:

```powershell
git clone https://github.com/mrusse/soularr.git
cd soularr
pip install -r requirements.txt
```

### Step 6 - Configure Soularr

```powershell
Copy-Item "config\soularr.example.ini" "C:\path\to\soularr\config.ini"
notepad "C:\path\to\soularr\config.ini"
```

### Step 7 - Test Soularr manually

```powershell
cd C:\path\to\soularr
python soularr.py 2>&1
```

You should see `[INFO] Searching for album:` lines.

### Step 8 - Install Soularr as a Windows service (optional)

```powershell
.\scripts\Install-SoularrService.ps1
```

Requires [nssm](https://nssm.cc/download).

---

## Verify Everything Works

```powershell
.\scripts\Verify-Setup.ps1 -SlskdApiKey "YOUR_KEY" -LidarrApiKey "YOUR_KEY"
```

---

## Documentation

- [Architecture & How It Works](docs/ARCHITECTURE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Adding slskd as a Lidarr Download Client](docs/LIDARR-DOWNLOAD-CLIENT.md)

---

## License

MIT
