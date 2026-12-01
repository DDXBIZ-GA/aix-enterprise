#!/bin/sh
# Generate secrets. On multi-machine deploys, reuse the same files on each host.
# Existing files are left unchanged.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

mkdir -p secrets

generate_key() {
	# No trailing newline: services put this value in HTTP Authorization
	# headers, which reject CR/LF.
	LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32
}

if [ ! -f secrets/platform_key ]; then
	generate_key > secrets/platform_key
	echo "created secrets/platform_key"
else
	echo "secrets/platform_key already exists - left unchanged"
fi

if [ ! -f secrets/encryption_key ]; then
	generate_key > secrets/encryption_key
	echo "created secrets/encryption_key"
else
	echo "secrets/encryption_key already exists - left unchanged"
fi

if [ ! -f secrets/postgres_password ]; then
	generate_key > secrets/postgres_password
	echo "created secrets/postgres_password"
else
	echo "secrets/postgres_password already exists - left unchanged"
fi

# console-server (and most AiX services) run as uid 10001 in containers.
# When this script is run as root on Linux, align ownership so mounts are writable.
if [ "$(id -u)" -eq 0 ] && [ "$(uname -s)" = "Linux" ]; then
	chown -R 10001:10001 secrets 2>/dev/null || true
	if [ -d config ]; then
		chown -R 10001:10001 config 2>/dev/null || true
	fi
	if [ -d console_server ]; then
		chown -R 10001:10001 console_server 2>/dev/null || true
	fi
	if [ -d deploy ]; then
		chown -R 10001:10001 deploy 2>/dev/null || true
	fi
fi
