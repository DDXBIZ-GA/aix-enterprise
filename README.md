# AiX console — first install

Install **console-web** and **console-server** only. Same steps on **Windows** and **Linux (AMD64 or ARM64)**.

You need:

- Docker Engine + Compose v2
- Network access to GitHub (download package) and GHCR (pull images)
- No GitHub account required for a public release

---

## 1. Get the package

**Recommended — download the release `.tgz`**

1. Open https://github.com/DDXBIZ-GA/aix-enterprise/releases  
2. Open the release that matches your version (e.g. **v2027.1.0.0**)  
3. Download **`ddxaix-console-<tag>.tgz`** (example: `ddxaix-console-v2027.1.0.0.tgz`)

Optional: clone instead of the `.tgz`:

```bash
git clone https://github.com/DDXBIZ-GA/aix-enterprise.git /opt/ddxaix
```

---

## 2. Unpack (if you downloaded the `.tgz`)

**Linux**

```bash
sudo mkdir -p /opt/ddxaix
sudo tar xzf ddxaix-console-v2027.1.0.0.tgz -C /opt/ddxaix
cd /opt/ddxaix
```

**Windows**

Extract the `.tgz` to a folder (e.g. `C:\ddxaix`), then open PowerShell in that folder.

---

## 3. Start the console

Use the **same tag** as the release (example: `v2027.1.0.0`).

**Linux (AMD64 or ARM64)**

```bash
cd /opt/ddxaix
chmod +x build/console-bootstrap.sh
./build/console-bootstrap.sh --tag v2027.1.0.0
```

**Windows**

```powershell
cd build
.\console-bootstrap.ps1 -Tag v2027.1.0.0
```

This pulls:

- `…/ddx-aix-console-web:<tag>`
- `…/ddx-aix-console-server:<tag>`

and starts Docker Compose project **`ddx-aix-console`** (shared network `ddx-aix-net`).

---

## 4. Open the UI

- Local: http://127.0.0.1:7080  
- Remote server: `http://<server-ip>:7080`  

Then:

1. Complete the Setup wizard  
2. Set **Packages** to the **same tag**  
3. **Generate / Execute** to bring up the rest of the platform  

API check: http://127.0.0.1:5088/healthz  

---

## Notes

- Console only at this step — database and full stack come later via the wizard.  
- Public images pull from **`ghcr.io/ddxbiz-ga`** (no GitHub login required when packages are public).  
- Internal/private testing: `docker login ghcr.io`, then  
  `./build/console-bootstrap.sh --tag v2027.1.0.0 --registry ghcr.io/ddxbizso`
