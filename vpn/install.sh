#!/bin/bash
# Telegyou VPN: установка своего сервера на VPS (Ubuntu или Debian).
# Ставит MTProto-прокси mtg (github.com/9seconds/mtg) в Docker. Трафик маскируется
# под обычное HTTPS-подключение к сайту, который указан в первом параметре.
#
# Запуск на сервере от root:
#   bash install.sh                      # маскировка под www.google.com, порт 443
#   bash install.sh www.cloudflare.com 8443
#
# В конце скрипт печатает ссылку. Её нужно добавить строкой в vpn/servers.txt.
set -euo pipefail

DOMAIN="${1:-www.google.com}"
PORT="${2:-443}"
IMAGE="nineseconds/mtg:2"
DIR="/etc/telegyou-vpn"
NAME="telegyou-vpn"

if [ "$(id -u)" != "0" ]; then
  echo "Запусти от root: sudo bash install.sh"
  exit 1
fi
case "$PORT" in ''|*[!0-9]*) echo "Порт должен быть числом"; exit 1;; esac

if ! command -v docker >/dev/null 2>&1; then
  echo ">>> Ставлю Docker"
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker >/dev/null 2>&1 || true

mkdir -p "$DIR"
if [ ! -s "$DIR/config.toml" ]; then
  echo ">>> Создаю секрет (маскировка под $DOMAIN)"
  SECRET=$(docker run --rm "$IMAGE" generate-secret --hex "$DOMAIN" | tr -d '[:space:]')
  case "$SECRET" in ee*) ;; *) echo "Не получилось создать секрет: $SECRET"; exit 1;; esac
  printf 'secret = "%s"\nbind-to = "0.0.0.0:3128"\n' "$SECRET" > "$DIR/config.toml"
  chmod 600 "$DIR/config.toml"
else
  echo ">>> Беру уже созданный секрет из $DIR/config.toml"
fi

echo ">>> Запускаю $NAME на порту $PORT"
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker pull "$IMAGE" >/dev/null
docker run -d --name "$NAME" --restart unless-stopped \
  -v "$DIR/config.toml:/config.toml:ro" \
  -p "$PORT:3128" \
  "$IMAGE" run /config.toml >/dev/null

if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
  ufw allow "$PORT/tcp" >/dev/null || true
fi

sleep 2
if ! docker ps --format '{{.Names}}' | grep -qx "$NAME"; then
  echo "Сервер не запустился. Журнал:"
  docker logs "$NAME" 2>&1 | tail -20
  exit 1
fi

IP=$(curl -fsS4 --max-time 10 https://api.ipify.org 2>/dev/null || hostname -I | awk '{print $1}')
SECRET=$(sed -n 's/^secret = "\(.*\)"$/\1/p' "$DIR/config.toml")
echo
echo "Готово. Ссылка сервера (добавь её строкой в vpn/servers.txt):"
echo "https://t.me/proxy?server=$IP&port=$PORT&secret=$SECRET"
