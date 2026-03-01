# Troubleshooting

## slskd Returns 401 Unauthorized

**Symptom:** Soularr logs show `401 Unauthorized`, or API calls return 401.

**Cause 1: Wrong config file being edited.**
slskd may be loading config from a different location than you think.
See [ARCHITECTURE.md](ARCHITECTURE.md) for details on the two-file problem.

**Cause 2: `authentication:` is not nested under `web:` in the yml.**

Must be:
```yaml
web:
  authentication:
    api_keys:
      my_key:
        key: your-key-here
        role: readwrite
        cidr: 0.0.0.0/0,::/0
```
If `authentication:` is a top-level key, slskd ignores it entirely.

**Fix:**
1. Identify which yml is active (see ARCHITECTURE.md)
2. Ensure `authentication:` is nested under `web:`
3. Restart slskd
4. Wait 10 seconds
5. Test:
```powershell
Invoke-RestMethod -Uri "http://localhost:5030/api/v0/application" `
  -Headers @{"X-API-Key"="your-key"}
```

---

## Soulseek Login Fails ("username/password invalid")

**Cause:** Another Soulseek client (e.g., SoulseekQt) is logged in with the same account.
The Soulseek network only allows one connection per account simultaneously.

**Fix:** Either close your other Soulseek client before starting slskd, or create a
dedicated separate Soulseek account for slskd automation (recommended).

---

## Soularr Service Won't Start (nssm)

**Symptom:** Service starts then immediately stops. `sc query Soularr` shows `STOPPED`.

**Cause 1: Wrong Python path.**
The Windows Store Python stub does not work as a service. Find the real executable:
```powershell
python -c "import sys; print(sys.executable)"
```
Then update nssm:
```powershell
nssm set Soularr Application "C:\path\to\real\python.exe"
```

**Cause 2: Missing AppDirectory.**
```powershell
nssm set Soularr AppDirectory "C:\path\to\soularr\"
```

**Cause 3: config.ini not found.**
Soularr looks for `config.ini` relative to AppDirectory. Verify it exists there.

**Check nssm service config:**
```powershell
nssm get Soularr Application
nssm get Soularr AppParameters
nssm get Soularr AppDirectory
nssm get Soularr AppStdout
nssm get Soularr AppStderr
```

---

## Soularr Runs But Downloads Nothing

**Cause 1: Lidarr has no wanted albums.**
Check `http://your-lidarr:8686/wanted/missing` - are albums listed?

**Cause 2: Search filters too strict.**
Check `config.ini` - `accepted_formats`, `accepted_countries`. Try loosening temporarily.

**Cause 3: slskd not connected to Soulseek.**
Check slskd web UI at `http://localhost:5030` - server status should show Connected.

---

## Lidarr Not Importing Downloads

**Cause 1: Download directory path mismatch.**
Lidarr's import path must exactly match slskd's download directory. Check both configs.

**Cause 2: File permissions.**
Lidarr needs read/write access to the download directory.

**Cause 3: Quality profile mismatch.**
Check Lidarr's quality settings for the artist/album.

---

## Full Health Check

```powershell
# 1. Is slskd running?
Get-Process slskd -ErrorAction SilentlyContinue

# 2. Is the API responding?
Invoke-RestMethod -Uri "http://localhost:5030/api/v0/application" `
  -Headers @{"X-API-Key"="YOUR_SLSKD_KEY"}

# 3. Is Lidarr API responding?
Invoke-RestMethod -Uri "http://YOUR_LIDARR_HOST:8686/api/v1/wanted/missing?pageSize=5" `
  -Headers @{"X-Api-Key"="YOUR_LIDARR_KEY"}

# 4. Run Soularr manually and watch output
cd C:\path\to\soularr
python soularr.py 2>&1

# 5. Is Soularr service running?
sc query Soularr
```

Or use the included verification script:
```powershell
.\scripts\Verify-Setup.ps1 -SlskdApiKey "YOUR_KEY" -LidarrApiKey "YOUR_KEY"
```
