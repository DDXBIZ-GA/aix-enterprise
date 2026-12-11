set -eu
sleep 5
cd /work
docker compose -f docker-compose.console.yml -f docker-compose.console-behind-web.yml --env-file .env.console up -d
docker compose -f docker-compose.yml -f nginx/ssl-manual.yml --env-file .env up -d
docker compose -f docker-compose.node.yml --env-file .env up -d
echo execute_finish_ok
