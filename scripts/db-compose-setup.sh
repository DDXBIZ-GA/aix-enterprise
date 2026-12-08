#!/bin/sh
# DB-only: ensure postgres_password, pull Postgres, up ddx-aix-db, wait ready.
# First empty volume runs database/init/*.sql via docker-entrypoint-initdb.d.
#
# Usage (from aix-deploy root or /opt/ddxaix):
#   sudo ./scripts/db-compose-setup.sh
#   sudo ./scripts/db-compose-setup.sh --reset          # wipe configured volume + fresh init
#   sudo ./scripts/db-compose-setup.sh --recreate       # recreate container, keep volume
#   sudo ./scripts/db-compose-setup.sh --updates-only   # apply database/updates/*.sql
#   sudo ./scripts/db-compose-setup.sh --down
#   sudo INSTALL_ROOT=/opt/ddxaix ./scripts/db-compose-setup.sh
#
# See host_contabo/DB_QUICKSTART.md
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
INSTALL_ROOT="${INSTALL_ROOT:-$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)}"

DEPLOY_DIR="$INSTALL_ROOT/deploy"
COMPOSE_FILE="$DEPLOY_DIR/docker-compose.db.yml"
ENV_FILE="$DEPLOY_DIR/.env.db"
ENV_EXAMPLE="$DEPLOY_DIR/.env.db.example"
SECRETS_SCRIPT="$INSTALL_ROOT/scripts/generate-secrets.sh"
UPDATES_SCRIPT="$INSTALL_ROOT/scripts/apply-db-updates.sh"
INIT_DIR="$INSTALL_ROOT/database/init"
DEFAULT_DB_DATA_VOLUME="ddx-aix_aix-db-data"

MODE="up" # up | reset | recreate | updates-only | down | status
SKIP_PULL="${SKIP_PULL:-0}"

usage() {
	sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
	exit "${1:-0}"
}

while [ $# -gt 0 ]; do
	case "$1" in
		-h|--help) usage 0 ;;
		--reset) MODE="reset" ;;
		--recreate) MODE="recreate" ;;
		--updates-only) MODE="updates-only" ;;
		--down) MODE="down" ;;
		--status) MODE="status" ;;
		--skip-pull) SKIP_PULL=1 ;;
		*)
			echo "Unknown option: $1" >&2
			usage 1
			;;
	esac
	shift
done

die() {
	echo "ERROR: $*" >&2
	exit 1
}

info() {
	echo "==> $*"
}

NETWORK_NAME="${NETWORK_NAME:-ddx-aix-net}"

require_docker() {
	command -v docker >/dev/null 2>&1 || die "docker not found"
	docker compose version >/dev/null 2>&1 || die "docker compose plugin not found"
}

ensure_network() {
	# Prefer network ls over inspect so a missing network never surfaces as a
	# hard failure (matches console-bootstrap scripts).
	if docker network ls --format '{{.Name}}' | grep -qx "$NETWORK_NAME"; then
		return 0
	fi
	info "Creating docker network $NETWORK_NAME"
	docker network create "$NETWORK_NAME" >/dev/null
}

compose() {
	if [ -f "$ENV_FILE" ]; then
		docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" "$@"
	else
		docker compose -f "$COMPOSE_FILE" "$@"
	fi
}

ensure_env() {
	[ -f "$COMPOSE_FILE" ] || die "missing $COMPOSE_FILE"
	if [ ! -f "$ENV_FILE" ]; then
		if [ -f "$ENV_EXAMPLE" ]; then
			cp "$ENV_EXAMPLE" "$ENV_FILE"
			info "Created $ENV_FILE from example"
		else
			printf 'DB_IMAGE=postgres:17\nPOSTGRES_USER=ddxeda\nPOSTGRES_DB=ddxedb\nDB_HOST_PORT=5433\nDB_DATA_VOLUME=%s\n' \
				"$DEFAULT_DB_DATA_VOLUME" > "$ENV_FILE"
			info "Created minimal $ENV_FILE"
		fi
	fi
}

resolve_data_volume() {
	vol="$DEFAULT_DB_DATA_VOLUME"
	if [ -f "$ENV_FILE" ]; then
		line=$(grep -E '^[[:space:]]*DB_DATA_VOLUME=' "$ENV_FILE" | tail -n 1 || true)
		if [ -n "$line" ]; then
			val=${line#*=}
			val=$(printf '%s' "$val" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//;s/^"//;s/"$//')
			[ -n "$val" ] && vol="$val"
		fi
	fi
	printf '%s' "$vol"
}

ensure_secrets() {
	pk="$INSTALL_ROOT/secrets/postgres_password"
	if [ -f "$pk" ]; then
		info "postgres_password present"
		return 0
	fi
	[ -f "$SECRETS_SCRIPT" ] || die "missing $pk and $SECRETS_SCRIPT"
	info "Generating secrets (creates postgres_password if missing)"
	chmod +x "$SECRETS_SCRIPT"
	( cd "$INSTALL_ROOT" && ./scripts/generate-secrets.sh )
	[ -f "$pk" ] || die "postgres_password still missing after generate-secrets"
}

ensure_init() {
	[ -d "$INIT_DIR" ] || die "missing $INIT_DIR — copy aix-deploy/database/init to the host"
	count=$(find "$INIT_DIR" -maxdepth 1 -type f -name '*.sql' | wc -l | tr -d ' ')
	[ "$count" -gt 0 ] || die "no *.sql files in $INIT_DIR"
	info "Init SQL files: $count under database/init"
}

wait_ready() {
	info "Waiting for ddx-aix-db (pg_isready)"
	i=0
	while [ "$i" -lt 60 ]; do
		if docker exec ddx-aix-db pg_isready -U ddxeda -d ddxedb >/dev/null 2>&1; then
			info "Database ready"
			return 0
		fi
		i=$((i + 1))
		sleep 2
	done
	die "ddx-aix-db not ready after wait"
}

show_status() {
	cd "$DEPLOY_DIR"
	compose ps || true
	docker exec ddx-aix-db pg_isready -U ddxeda -d ddxedb 2>/dev/null || true
	echo "Host port: see DB_HOST_PORT in $ENV_FILE (default 5433)"
	echo "Init (empty volume only): $INIT_DIR → /docker-entrypoint-initdb.d"
	echo "Updates: $UPDATES_SCRIPT"
}

require_docker
ensure_env

case "$MODE" in
	status)
		show_status
		;;
	down)
		cd "$DEPLOY_DIR"
		info "Stopping db-only compose (project ddx-aix-db)"
		compose down
		;;
	updates-only)
		[ -f "$UPDATES_SCRIPT" ] || die "missing $UPDATES_SCRIPT"
		chmod +x "$UPDATES_SCRIPT"
		wait_ready
		info "Applying database/updates/*.sql"
		( cd "$INSTALL_ROOT" && ./scripts/apply-db-updates.sh )
		;;
	reset)
		ensure_secrets
		ensure_init
		ensure_network
		cd "$DEPLOY_DIR"
		DB_VOL=$(resolve_data_volume)
		info "RESET: removing aix-db container and configured volume $DB_VOL"
		compose stop aix-db 2>/dev/null || true
		compose rm -f aix-db 2>/dev/null || true
		docker volume rm "$DB_VOL" 2>/dev/null || true
		if [ "$SKIP_PULL" != "1" ]; then
			info "Pulling DB image"
			compose pull aix-db
		fi
		info "Starting fresh aix-db (entrypoint will run database/init)"
		compose up -d aix-db
		wait_ready
		info "Optional: apply top-level updates after init"
		if [ -f "$UPDATES_SCRIPT" ]; then
			chmod +x "$UPDATES_SCRIPT"
			( cd "$INSTALL_ROOT" && ./scripts/apply-db-updates.sh ) || true
		fi
		show_status
		info "Fresh database ready (service aix-db / container ddx-aix-db)."
		;;
	recreate)
		ensure_secrets
		ensure_init
		ensure_network
		cd "$DEPLOY_DIR"
		DB_VOL=$(resolve_data_volume)
		info "RECREATE: force-recreate aix-db keeping volume $DB_VOL"
		if [ "$SKIP_PULL" != "1" ]; then
			info "Pulling DB image"
			compose pull aix-db
		fi
		compose up -d --force-recreate --no-deps aix-db
		wait_ready
		show_status
		info "Container recreated; data volume left intact."
		;;
	up)
		ensure_secrets
		ensure_init
		ensure_network
		cd "$DEPLOY_DIR"
		if [ "$SKIP_PULL" != "1" ]; then
			info "Pulling DB image"
			compose pull aix-db
		fi
		info "Starting aix-db (project ddx-aix-db; init runs only if volume empty)"
		compose up -d aix-db
		wait_ready
		show_status
		info "Done. Existing aix-db-data left intact (use --reset for fresh init)."
		;;
	*)
		die "unknown mode: $MODE"
		;;
esac
