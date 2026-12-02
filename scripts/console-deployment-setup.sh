#!/bin/sh
# Thin wrapper — prefer build/console-bootstrap.sh (requires --tag).
#
#   ./scripts/console-deployment-setup.sh --tag v2027.1.0.0
#   ./build/console-bootstrap.sh --tag v2027.1.0.0
#
# Extra flags (login / update / fix-perms) still live in older docs; for initial
# console deploy use console-bootstrap only.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
BOOTSTRAP="$SCRIPT_DIR/../build/console-bootstrap.sh"

[ -f "$BOOTSTRAP" ] || {
	echo "ERROR: missing $BOOTSTRAP" >&2
	exit 1
}
chmod +x "$BOOTSTRAP"
exec "$BOOTSTRAP" "$@"
