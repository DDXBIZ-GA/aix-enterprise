#!/bin/sh
# Prepare /opt/ddxaix (or INSTALL_ROOT) for console-only compose.
# console-server runs as uid/gid 10001 — writable mounts must match.
#
#   sudo ./scripts/prepare-console-host.sh
#   sudo INSTALL_ROOT=/opt/ddxaix ./scripts/prepare-console-host.sh
set -eu

INSTALL_ROOT="${INSTALL_ROOT:-/opt/ddxaix}"
CONSOLE_UID="${CONSOLE_UID:-10001}"
CONSOLE_GID="${CONSOLE_GID:-10001}"

mkdir -p \
  "$INSTALL_ROOT/config" \
  "$INSTALL_ROOT/config/default" \
  "$INSTALL_ROOT/console_server" \
  "$INSTALL_ROOT/console_server/ssl" \
  "$INSTALL_ROOT/secrets" \
  "$INSTALL_ROOT/deploy/nginx" \
  "$INSTALL_ROOT/scripts"
# Do not invent config/platform.json — console-server loads config/default/platform.json
# until the first Generate/save writes the client override.

# deploy/ must be writable: Create & Execute writes deploy/.env as uid 10001.
chown -R "${CONSOLE_UID}:${CONSOLE_GID}" \
  "$INSTALL_ROOT/config" \
  "$INSTALL_ROOT/console_server" \
  "$INSTALL_ROOT/secrets" \
  "$INSTALL_ROOT/deploy"

chmod -R u+rwX \
  "$INSTALL_ROOT/config" \
  "$INSTALL_ROOT/console_server" \
  "$INSTALL_ROOT/secrets" \
  "$INSTALL_ROOT/deploy"

# Docker socket group for console-server group_add (Docker Readiness).
DEPLOY_DIR="$INSTALL_ROOT/deploy"
ENV_CONSOLE="$DEPLOY_DIR/.env.console"
ENV_EXAMPLE="$DEPLOY_DIR/.env.console.example"
if [ -S /var/run/docker.sock ]; then
	DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
	mkdir -p "$DEPLOY_DIR"
	if [ -f "$ENV_CONSOLE" ]; then
		if grep -q '^DOCKER_GID=' "$ENV_CONSOLE"; then
			sed -i "s/^DOCKER_GID=.*/DOCKER_GID=$DOCKER_GID/" "$ENV_CONSOLE"
		else
			printf '\nDOCKER_GID=%s\n' "$DOCKER_GID" >> "$ENV_CONSOLE"
		fi
	elif [ -f "$ENV_EXAMPLE" ]; then
		sed "s/^DOCKER_GID=.*/DOCKER_GID=$DOCKER_GID/" "$ENV_EXAMPLE" > "$ENV_CONSOLE"
	else
		printf 'DOCKER_GID=%s\n' "$DOCKER_GID" > "$ENV_CONSOLE"
	fi
	echo "OK: DOCKER_GID=$DOCKER_GID written to $ENV_CONSOLE"
else
	echo "WARN: /var/run/docker.sock missing — set DOCKER_GID manually in deploy/.env.console"
fi

echo "OK: $INSTALL_ROOT writable mounts owned by ${CONSOLE_UID}:${CONSOLE_GID}"
ls -la "$INSTALL_ROOT"
ls -la "$INSTALL_ROOT/config" "$INSTALL_ROOT/secrets" "$INSTALL_ROOT/deploy"
