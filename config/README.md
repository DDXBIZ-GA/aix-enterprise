# Platform config overlay

| Path | Role |
|------|------|
| `default/platform.json` | Published system defaults (shipped; never overwritten by Console saves) |
| `platform.json` | Client override (created on first Generate/save) |
| `platform.gb10.json` | ARM64 source template → copy into `default/platform.json` |

**Read (console-server):** use `platform.json` if present, else `default/platform.json`.  
**Write:** always `platform.json` only.

Fresh console bootstrap: ship `default/` only — do not invent an empty override.  
Full-stack services that do not yet fall back to `default/` need `platform.json` present (Generate, or `cp default/platform.json platform.json`).
