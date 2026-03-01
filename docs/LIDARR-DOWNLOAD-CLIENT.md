# Adding slskd as a Lidarr Download Client

Lidarr supports slskd natively as a download client. This allows Lidarr to directly
trigger downloads and monitor their status.

> **Note on Soularr vs. native download client:**
> - **Native Lidarr download client:** Lidarr manages search and download queuing directly
> - **Soularr:** Runs independently, polls Lidarr's wanted list, does its own search/queue logic
>
> Using both simultaneously can cause duplicate downloads. Pick one approach, or configure carefully.

---

## Prerequisites

- slskd running and API accessible
- slskd API key configured with `readwrite` role
- Lidarr running

---

## Setup Steps

1. In Lidarr, go to **Settings > Download Clients**
2. Click **+** to add a new client
3. Select **Soulseek** (or **slskd** depending on Lidarr version)
4. Fill in the connection details:

| Field | Value |
|-------|-------|
| Name | slskd |
| Host | `localhost` (or slskd host IP if on different machine) |
| Port | `5030` |
| URL Base | `/` |
| API Key | Your slskd API key |
| Download Directory | Path to slskd's download directory |

5. Click **Test** - green checkmark = success
6. Click **Save**

---

## Common Error: 401 Unauthorized on Test

1. Verify your API key is correct
2. Verify the API key is under `web.authentication.api_keys` in slskd's yml (not top-level)
   See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for the nested-authentication gotcha
3. Restart slskd, wait 10 seconds, test again
4. Confirm the API works independently:
```powershell
Invoke-RestMethod -Uri "http://localhost:5030/api/v0/application" `
  -Headers @{"X-API-Key"="YOUR_KEY"}
```

---

## URL Base

If running slskd behind a reverse proxy with a non-root path (e.g., `/slskd`),
set the URL Base field in Lidarr to match. For direct access (default), leave as `/`.
