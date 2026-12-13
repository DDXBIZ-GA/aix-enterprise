#!/usr/bin/env bash
# Initial console deploy (AMD64 / ARM64): require --tag, pull GHCR images, start project ddx-aix-console.
#
#   ./build/console-bootstrap.sh --tag v2027.1.0.0
#   ./build/console-bootstrap.sh --tag v2027.1.0.0 --registry ghcr.io/ddxbiz-ga
#   ./build/console-bootstrap.sh --tag v2027.1.0.0 --skip-prune
#   sudo ./build/console-bootstrap.sh --tag v2027.1.0.0   # Linux: chown via prepare-console-host
#
# Creates external network ddx-aix-net when missing.
# After up, prunes dangling (<none>) images unless --skip-prune.
# Multi-arch GHCR images - same command on Windows and Linux (AMD64 or ARM64).
set -euo pipefail

TAG=""
REGISTRY="ghcr.io/ddxbiz-ga"
SKIP_PULL=0
SKIP_PRUNE=0
NETWORK_NAME="ddx-aix-net"

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --tag)
      TAG="${2:-}"
      shift
      ;;
    --registry)
      REGISTRY="${2:-}"
      shift
      ;;
    --skip-pull) SKIP_PULL=1 ;;
    --skip-prune) SKIP_PRUNE=1 ;;
    *)
      echo "Unknown option: $1" >&2
      usage 1
      ;;
  esac
  shift
done

[ -n "$TAG" ] || { echo "ERROR: --tag is required (e.g. v2027.1.0.0)" >&2; usage 1; }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEPLOY="$ROOT/deploy"
COMPOSE="$DEPLOY/docker-compose.console.yml"
COMPOSE_BEHIND_WEB="$DEPLOY/docker-compose.console-behind-web.yml"
ENV_FILE="$DEPLOY/.env.console"
SECRETS="$ROOT/secrets"

console_behind_web() {
  # Edge web-app (or anything else) already owns host :5088.
  if docker ps --filter "name=ddx-aix-web-app" --filter "status=running" --format '{{.Names}}' \
    | grep -qx 'ddx-aix-web-app'; then
    return 0
  fi
  if docker ps --format '{{.Names}} {{.Ports}}' | grep -v 'ddx-aix-console-server' | grep -q ':5088->'; then
    return 0
  fi
  return 1
}

SERVER_IMAGE="$REGISTRY/ddx-aix-console-server:$TAG"
SETUP_IMAGE="$REGISTRY/ddx-aix-console-setup:$TAG"

[ -f "$COMPOSE" ] || { echo "ERROR: missing $COMPOSE" >&2; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "ERROR: docker not found" >&2; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "ERROR: docker compose plugin not found" >&2; exit 1; }

echo "Project:  ddx-aix-console"
echo "Tag:      $TAG"
echo "Server:   $SERVER_IMAGE"
echo "Setup:      $SETUP_IMAGE"
echo "Root:     $ROOT"
echo

mkdir -p "$ROOT/config/default" "$ROOT/console_server/ssl" "$SECRETS" "$DEPLOY"

make_secret() {
  f="$1"
  if [ -f "$f" ]; then
    return 0
  fi
  # head closes the pipe early; do not fail the script on that SIGPIPE.
  set +o pipefail
  LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 >"$f"
  set -o pipefail
  if [ "$(wc -c <"$f" | tr -d '[:space:]')" -ne 32 ]; then
    echo "ERROR: failed to generate $(basename "$f")" >&2
    exit 1
  fi
  echo "Created $(basename "$f")"
}

make_secret "$SECRETS/platform_key"
make_secret "$SECRETS/encryption_key"
make_secret "$SECRETS/postgres_password"

# Nginx inside console-setup reads this on /platform/ and sends the Bearer token.
# The browser never stores the key. Quoted value must not contain ", \, $, or #.
write_platform_auth() {
  local key auth
  key="$(tr -d '\r\n' < "$SECRETS/platform_key")"
  [ -n "$key" ] || { echo "ERROR: platform_key is empty" >&2; exit 1; }
  if printf '%s' "$key" | grep -q '["\\$#[:space:]]'; then
    echo "ERROR: platform_key contains characters that cannot be embedded in nginx config" >&2
    exit 1
  fi
  mkdir -p "$DEPLOY/nginx"
  auth="$DEPLOY/nginx/platform-auth.conf"
  printf 'proxy_set_header Authorization "Bearer %s";\n' "$key" >"$auth"
  chmod 644 "$auth" || true
  echo "Wrote deploy/nginx/platform-auth.conf"
}

write_platform_auth

DOCKER_GID=0
if [ -S /var/run/docker.sock ] && command -v stat >/dev/null 2>&1; then
  DOCKER_GID="$(stat -c '%g' /var/run/docker.sock 2>/dev/null || echo 0)"
fi

cat >"$ENV_FILE" <<EOF
DOCKER_GID=$DOCKER_GID
CONSOLE_SERVER_IMAGE=$SERVER_IMAGE
CONSOLE_SETUP_IMAGE=$SETUP_IMAGE
EOF

# Prefer network ls over inspect so a missing network never surfaces as a
# hard failure (matches console-bootstrap.ps1).
if ! docker network ls --format '{{.Name}}' | grep -qx "$NETWORK_NAME"; then
  echo "==> docker network create $NETWORK_NAME"
  docker network create "$NETWORK_NAME" >/dev/null
fi

if [ "$SKIP_PULL" != "1" ]; then
  echo "==> docker pull $SETUP_IMAGE"
  docker pull "$SETUP_IMAGE"
  echo "==> docker pull $SERVER_IMAGE"
  docker pull "$SERVER_IMAGE"
else
  echo "==> --skip-pull - using images already on this machine"
fi

PREPARE="$ROOT/scripts/prepare-console-host.sh"
if [ -f "$PREPARE" ]; then
  echo "==> prepare-console-host (uid 10001 mounts)"
  if [ "$(id -u)" = "0" ]; then
    INSTALL_ROOT="$ROOT" sh "$PREPARE"
  elif command -v sudo >/dev/null 2>&1; then
    sudo INSTALL_ROOT="$ROOT" sh "$PREPARE" || true
  else
    echo "WARN: run scripts/prepare-console-host.sh as root so uid 10001 can write mounts"
  fi
fi

cd "$DEPLOY"
COMPOSE_ARGS=(-f "$COMPOSE")
BEHIND_WEB=0
if console_behind_web; then
  [ -f "$COMPOSE_BEHIND_WEB" ] || {
    echo "ERROR: host :5088 is in use, but missing overlay: $COMPOSE_BEHIND_WEB" >&2
    exit 1
  }
  COMPOSE_ARGS+=(-f "$COMPOSE_BEHIND_WEB")
  BEHIND_WEB=1
  echo "==> docker compose up (console behind web-app; host :5088 stays on nginx)"
else
  echo "==> docker compose up (console only; host :7080 + :5088)"
fi
docker compose "${COMPOSE_ARGS[@]}" --env-file "$ENV_FILE" up -d --remove-orphans

if [ "$SKIP_PRUNE" != "1" ]; then
  # Retagged pulls leave <none>:<none> layers; prune dangling only (safe).
  echo "==> docker image prune (dangling)"
  docker image prune -f || echo "WARN: image prune failed; continuing"
else
  echo "==> --skip-prune - leaving dangling images on this machine"
fi

docker ps --filter "name=ddx-aix-console" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo
echo "Open http://127.0.0.1:7080  (setup wizard)"
if [ "$BEHIND_WEB" = "1" ]; then
  echo "API  https://127.0.0.1:5088/healthz  (via edge nginx; console-server has no host :5088)"
else
  echo "API  http://127.0.0.1:5088/healthz"
fi
HOST_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
if [ -n "${HOST_IP:-}" ]; then
  echo "LAN  http://${HOST_IP}:7080"
fi
