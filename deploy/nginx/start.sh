#!/bin/sh
set -eu

SNIPPETS="${NGINX_SNIPPETS_DIR:-/etc/nginx/profile-snippets}"
OUT="${NGINX_CONF_OUT:-/etc/nginx/conf.d/default.conf}"
SERVER_NAME="${NGINX_SERVER_NAME:-localhost}"
# Always accept loopback Host headers in addition to configured name(s) / IPs.
case " ${SERVER_NAME} " in
    *" localhost "*) ;;
    *) SERVER_NAME="${SERVER_NAME} localhost" ;;
esac
case " ${SERVER_NAME} " in
    *" 127.0.0.1 "*) ;;
    *) SERVER_NAME="${SERVER_NAME} 127.0.0.1" ;;
esac
PROFILES="${COMPOSE_PROFILES:-}"

mkdir -p "$(dirname "$OUT")"
tmp="$(mktemp)"

# Docker embedded DNS — once per generated conf (variable proxy_pass in snippets).
printf '%s\n\n' 'resolver 127.0.0.11 valid=10s ipv6=off;' > "$tmp"

append_snippet() {
    name="$1"
    file="$SNIPPETS/${name}.conf"
    if [ -f "$file" ]; then
        sed "s|__NGINX_SERVER_NAME__|${SERVER_NAME}|g" "$file" >> "$tmp"
        printf '\n' >> "$tmp"
    fi
}

profiles_normalized=$(printf '%s' "$PROFILES" | tr ',;' '  ')
for profile in $profiles_normalized; do
    [ -z "$profile" ] && continue
    append_snippet "$profile"
done

mv "$tmp" "$OUT"

# --- web UI config ---
# Parses URLs like https://host:443/ai into scheme/host/port/path_prefix for Flutter.
write_server_json() {
    url="$1"
    dest="$2"

    scheme="${url%%://*}"
    rest="${url#*://}"
    hostport="${rest%%/*}"
    path_part=""
    case "$rest" in
        */*) path_part="${rest#*/}" ;;
    esac
    # trim trailing slash from path
    path_prefix="${path_part%/}"

    host="${hostport%%:*}"
    port="${hostport#*:}"
    if [ "$port" = "$hostport" ]; then
        if [ "$scheme" = "https" ]; then
            port=443
        else
            port=80
        fi
    fi

    cat > "$dest" <<EOF
{
  "scheme": "${scheme}",
  "host": "${host}",
  "port": ${port},
  "pathPrefix": "${path_prefix}",
  "public_url": "${url}"
}
EOF
}

CONFIG_DIR=/usr/share/nginx/html/config
mkdir -p "$CONFIG_DIR"

write_server_json "${APP_SERVER_URL}" "$CONFIG_DIR/app_server_config.json"
write_server_json "${AI_SERVER_URL}" "$CONFIG_DIR/ai_server_config.json"

exec /docker-entrypoint.sh nginx -g 'daemon off;'
