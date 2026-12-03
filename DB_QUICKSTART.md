# Database-only compose (Contabo / phased install)

Use when Postgres should start before the full platform (or to apply SQL updates).

Install root: **`/opt/ddxaix`**. Project name: **`ddx-aix-db`** (network `ddx-aix-net`).

Same release tag as console/images — see `database/RELEASE` and [`../database/README.md`](../database/README.md).

```bash
# From release asset (example):
# sudo tar xzf ddxaix-database-v2027.1.0.0.tgz -C /opt/ddxaix

cd /opt/ddxaix
sudo ./scripts/db-compose-setup.sh
# Apply top-level updates only (previous release → this tag):
sudo ./scripts/db-compose-setup.sh --updates-only
# Destructive reset (wipes DB volume — confirm first):
# sudo ./scripts/db-compose-setup.sh --reset
```

Compose: [`../deploy/docker-compose.db.yml`](../deploy/docker-compose.db.yml)  
Env example: [`../deploy/.env.db.example`](../deploy/.env.db.example)

Console UI (Database page) documents these same commands; schema apply remains shell-side.
