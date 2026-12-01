# Console-only bootstrap (AMD64 / ARM64)

Same flow everywhere: **pass a release tag → pull two images → start project `ddx-aix`**.

Install tree = public bootstrap package (git clone or `.tgz`), or full `aix-deploy` under `/opt/ddxaix`.

The package includes both `build/console-bootstrap.sh` and `build/console-bootstrap.ps1`.

## Windows

```powershell
cd build
.\console-bootstrap.ps1 -Tag v2027.1.0.0
```

## Linux (AMD64 or ARM64)

```bash
cd /opt/ddxaix   # or your extracted package / clone
chmod +x build/console-bootstrap.sh
./build/console-bootstrap.sh --tag v2027.1.0.0
```

Private GHCR (optional):

```bash
echo "$GHCR_PAT" | docker login ghcr.io -u "$GHCR_USER" --password-stdin
./build/console-bootstrap.sh --tag v2027.1.0.0
```

Public registry override: `--registry ghcr.io/ddxbiz` / `-Registry ghcr.io/ddxbiz`.

## What it does

1. Requires `--tag` / `-Tag` (e.g. `v2027.1.0.0`)
2. Pulls `…/ddx-aix-console-web:<tag>` and `…/ddx-aix-console-server:<tag>`
3. Writes `deploy/.env.console` and starts compose project **`ddx-aix`**
4. Ensures `secrets/platform_key` + `encryption_key` exist

Containers: `ddx-aix-console-web` (`:7080`), `ddx-aix-console-server` (`:5088`).

## After it is up

1. Open `http://127.0.0.1:7080` (or `http://<host-ip>:7080`)
2. Setup wizard → Packages (same tag) → Generate / Execute for the rest of the platform

DB / full stack is **not** started by this script — console first, then wizard.

From a release tarball:

```bash
sudo mkdir -p /opt/ddxaix
sudo tar xzf ddxaix-console-v2027.1.0.0.tgz -C /opt/ddxaix
cd /opt/ddxaix && ./build/console-bootstrap.sh --tag v2027.1.0.0
```
