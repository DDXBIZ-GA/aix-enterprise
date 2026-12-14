# AiX console — first install

Install **console-setup** and **console-server** only on Linux (AMD64 or ARM64).

You need:

- Docker Engine + Compose v2
- Network access to GitHub (download package) and GHCR (pull images)
- No GitHub account required for a public release

Set the tag once, to the release you are installing. The download, the archive name, and bootstrap all use that value. Example below is `v2026.4.0.0.rc2`.

---

## Install

```bash
TAG=v2026.4.0.0.rc2
cd ~
curl -fL -o "ddxaix-console-${TAG}.tgz" \
  "https://github.com/DDXBIZ-GA/aix-enterprise/releases/download/${TAG}/ddxaix-console-${TAG}.tgz"
sudo mkdir -p /opt/ddxaix
sudo tar xzf "$HOME/ddxaix-console-${TAG}.tgz" -C /opt/ddxaix
cd /opt/ddxaix
sudo bash build/console-bootstrap.sh --tag "$TAG"
```

`tar` reads `"$HOME/ddxaix-console-${TAG}.tgz"`. With the example tag that path is `/home/<you>/ddxaix-console-v2026.4.0.0.rc2.tgz`.

This pulls `ddx-aix-console-setup` and `ddx-aix-console-server` for that tag and starts Compose project **`ddx-aix-console`** (network `ddx-aix-net`).

---

## Open the UI

- On the machine itself: http://127.0.0.1:7080
- From another computer: `http://<server-ip>:7080`

Then:

1. Complete the Setup wizard
2. Set **Packages** to the same tag
3. **Generate / Execute** to bring up the rest of the platform

API check: http://127.0.0.1:7080/console-server/health

---

## Notes

- This step starts the console only. The database and the rest of the platform come from the wizard.
- Public images pull from **`ghcr.io/ddxbiz-ga`**. No GitHub login when the packages are public.
- Private registry: `docker login ghcr.io`, then add `--registry ghcr.io/ddxbizso` to the same bootstrap command. Do not set `TAG` again.
- Release page: https://github.com/DDXBIZ-GA/aix-enterprise/releases
