# Architecture & How It Works

## Component Overview

| Component | Role | Type |
|-----------|------|------|
| **Lidarr** | Music collection manager, maintains wanted albums list | .NET web app |
| **Soularr** | Bridge script - queries Lidarr, searches Soulseek via slskd API | Python |
| **slskd** | Soulseek daemon with REST API | .NET binary |
| **nssm** | Runs Soularr as a Windows service | Windows service wrapper |

---

## Data Flow

1. **Lidarr** maintains a list of missing/wanted albums in its database.
2. **Soularr** polls Lidarr's API for wanted albums (`/api/v1/wanted/missing`).
3. For each wanted album, Soularr sends a search request to **slskd's API**.
4. **slskd** executes the search on the Soulseek P2P network and returns results.
5. Soularr evaluates results against configured filters (format, country, track count)
   and queues the best match for download via slskd.
6. **slskd** downloads the files to the configured download directory.
7. **Lidarr** monitors the download directory, picks up completed downloads,
   and imports them to the music library.

---

## The Critical Config File Problem

slskd determines which config file to load based on its **working directory** when launched.

- **Default behavior (no working directory set):**
  Loads from `%LOCALAPPDATA%\slskd\slskd.yml`
  On Windows: `C:\Users\<username>\AppData\Local\slskd\slskd.yml`

- **When launched from its install directory:**
  Loads from `<install_dir>\slskd.yml`
  Example: `C:\Program Files\slskd\slskd.yml`

**Both files can exist simultaneously.** Editing the wrong one changes nothing.

### How to know which file is active

If you start slskd via a batch file like this:
```bat
start "" /D "C:\Program Files\slskd" "C:\Program Files\slskd\slskd.exe"
```
...then the **Program Files yml** is active.

If slskd starts any other way (double-click, service without working directory set),
the **AppData yml** is likely active.

**When in doubt: edit both files to be identical.**

---

## Authentication Architecture

slskd uses two independent authentication systems:

1. **Web UI login** - username/password, used for browser access and JWT generation.
2. **API keys** - static keys in yml under `web.authentication.api_keys`.
   Used by Soularr and other integrations.

The API key config **MUST be nested under `web:`** in the yml:

```yaml
# CORRECT
web:
  authentication:
    api_keys:
      my_key:
        key: your-key-here
        role: readwrite
        cidr: 0.0.0.0/0,::/0

# WRONG - authentication at top level, slskd ignores it
authentication:
  api_keys:
    my_key:
      key: your-key-here
```

This is a common misconfiguration that causes 401 errors on every API call.

---

## Windows Service Setup (nssm)

nssm wraps Soularr's Python script as a Windows service. Key points:

- **Use the real Python executable**, not the Windows Store stub.
  Find yours with: `python -c "import sys; print(sys.executable)"`
- The Windows Store stub at
  `C:\Users\<you>\AppData\Local\Microsoft\WindowsApps\python.exe`
  requires an interactive desktop session and **will not work as a service**.
- Set `AppDirectory` to your Soularr folder so relative paths resolve correctly.

---

## Port Reference

| Service | Default Port | Purpose |
|---------|-------------|---------|
| slskd Web UI | 5030 | Browser access + API |
| slskd HTTPS | 5031 | Optional HTTPS |
| slskd P2P | 50300 | Soulseek network connections |
| Lidarr | 8686 | Lidarr web UI + API |
