#!/bin/sh
# Apply database/updates/*.sql to the running db container, in sorted order.
# Top-level only (database/updates/archive/ is skipped).
# Scripts are expected to be safe to re-run.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

CONTAINER="${DB_CONTAINER:-ddx-aix-db}"
DB_USER="${POSTGRES_USER:-ddxeda}"
DB_NAME="${POSTGRES_DB:-ddxedb}"
UPDATES_DIR="$ROOT/database/updates"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
	echo "error: container $CONTAINER is not running" >&2
	exit 1
fi

applied_count=0
found=0

# Sorted so date-prefixed names (e.g. 202611_02_foo.sql) run in order.
# Use docker cp + psql -f (same as build/apply-db-updates.ps1) for reliable UTF-8.
for file in $(find "$UPDATES_DIR" -maxdepth 1 -type f -name '*.sql' | sort); do
	found=1
	name=$(basename "$file")
	remote="/tmp/aix_apply_update.sql"
	echo "apply $name"
	docker cp "$file" "$CONTAINER:$remote"
	if ! docker exec "$CONTAINER" psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -f "$remote"; then
		docker exec "$CONTAINER" rm -f "$remote" >/dev/null 2>&1 || true
		echo "error: failed applying $name" >&2
		exit 1
	fi
	docker exec "$CONTAINER" rm -f "$remote" >/dev/null 2>&1 || true
	applied_count=$((applied_count + 1))
done

if [ "$found" -eq 0 ]; then
	echo "no sql files in database/updates/"
	exit 0
fi

echo "done: applied $applied_count"
