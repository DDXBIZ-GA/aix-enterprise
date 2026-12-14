# AiX console — first install

Install **console-setup** and **console-server** only. Same steps on **Windows** and **Linux (AMD64 or ARM64)**.

You need:

- Docker Engine + Compose v2
- Network access to GitHub (download package) and GHCR (pull images)
- No GitHub account required for a public release

Set the tag once, to the release you are installing. The download, the archive name, and bootstrap all use that value. Example below is `v2026.4.0.0.rc2`.

---

## Linux

Run this as the account that will use the console (for example `ddxadmin`). `$HOME` is where the archive is saved. `$USER` becomes the owner of `/opt/ddxaix`.

```bash
TAG=v2026.4.0.0.rc2
cd ~
curl -fL -o "ddxaix-console-${TAG}.tgz" \
  "https://github.com/DDXBIZ-GA/aix-enterprise/releases/download/${TAG}/ddxaix-console-${TAG}.tgz"
sudo mkdir -p /opt/ddxaix
sudo tar xzf "$HOME/ddxaix-console-${TAG}.tgz" -C /opt/ddxaix
sudo chown -R "$USER:$USER" /opt/ddxaix
cd /opt/ddxaix
chmod +x build/console-bootstrap.sh
./build/console-bootstrap.sh --tag "$TAG"
```

`tar` reads `"$HOME/ddxaix-console-${TAG}.tgz"`. With the example tag that path is `/home/<you>/ddxaix-console-v2026.4.0.0.rc2.tgz`.

This pulls `ddx-aix-console-setup` and `ddx-aix-console-server` for that tag and starts Compose project **`ddx-aix-console`** (network `ddx-aix-net`).

---

## Windows

```powershell
$Tag = "v2026.4.0.0.rc2"
$Dest = "C:\ddxaix"
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Invoke-WebRequest -Uri "https://github.com/DDXBIZ-GA/aix-enterprise/releases/download/$Tag/ddxaix-console-$Tag.tgz" `
  -OutFile "$env:USERPROFILE\ddxaix-console-$Tag.tgz"
tar -xzf "$env:USERPROFILE\ddxaix-console-$Tag.tgz" -C $Dest
Set-Location $Dest
.\build\console-bootstrap.ps1 -Tag $Tag
```

---

## Open the UI

- On the machine itself: http://127.0.0.1:7080
- From another computer: `http://<server-ip>:7080`

Then:

1. Complete the Setup wizard
2. Set **Packages** to the same tag
3. **Generate / Execute** to bring up the rest of the platform

API check: http://127.0.0.1:7080/console-server/healthz

---

## Notes

- This step starts the console only. The database and the rest of the platform come from the wizard.
- Public images pull from **`ghcr.io/ddxbiz-ga`**. No GitHub login when the packages are public.
- Private registry: `docker login ghcr.io`, then add `--registry ghcr.io/ddxbizso` to the same bootstrap command. Do not set `TAG` again.
- Release page: https://github.com/DDXBIZ-GA/aix-enterprise/releases
