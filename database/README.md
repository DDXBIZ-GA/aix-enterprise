# AiX database scripts

Versioned with the same release tag as platform images (see `RELEASE`).

## Layout

| Path | Purpose |
|------|---------|
| `init/` | **Greenfield** — full schema for a fresh empty volume at this release |
| `updates/*.sql` | **Upgrade** — top-level only; applied by `scripts/apply-db-updates.sh` |
| `updates/archive/` | History; **skipped** by apply scripts |
| `RELEASE` | Single line: tag this tree ships (e.g. `v2027.1.0.0`) |

## House style (each release cut)

1. **Fold** prior top-level `updates/` into `init/` so a new install needs **init only**.
2. **Move** spent update files into `updates/archive/`.
3. **Add one** bridge script for sites on the previous release:

   `updates/YYYYMMDD_<slug>_vTAG_upgrade.sql`  
   Example: `20270315_schema_v2027.2.0.0_upgrade.sql`

4. Set `RELEASE` to that tag.

Mid-release hotfixes may add extra top-level files; at the **next** cut, fold them into `init`, archive them, and ship a single new `…_vNEXT_upgrade.sql`.

## Operators

```bash
# Fresh / reset (runs init/ via docker entrypoint)
./scripts/db-compose-setup.sh
# or: ./scripts/db-compose-setup.sh --reset

# Existing volume → this release
./scripts/db-compose-setup.sh --updates-only
```

Packaged release asset: `ddxaix-database-<tag>.tgz` (omit archive). See `public_bootstrap/pack-database.ps1`.
