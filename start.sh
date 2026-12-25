#!/usr/bin/env bash
# bash start.sh | bash start.sh stop | bash start.sh logs
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker install ho raha hai..."
  curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
  sudo sh /tmp/get-docker.sh
  sudo usermod -aG docker "$(id -un)"
fi

# use sudo until the docker group applies (after next login)
DOCKER="docker"
docker info >/dev/null 2>&1 || DOCKER="sudo docker"

make_env() {
  touch .env
  chmod 600 .env
  [ -z "$(tail -c1 .env)" ] || echo >> .env
  if ! grep -q '^BUILDER_SHARED_SECRET=.' .env; then
    sed -i '/^BUILDER_SHARED_SECRET=/d' .env
    echo "BUILDER_SHARED_SECRET=$(openssl rand -hex 32)" >> .env
    echo "Secret .env mein ban gaya."
  fi
  if ! grep -q '^MONGODB_URL=.' .env; then
    read -rp "MongoDB URL paste karo: " url
    [ -n "$url" ] || { echo "MongoDB URL zaroori hai."; exit 1; }
    sed -i '/^MONGODB_URL=/d' .env
    printf "MONGODB_URL='%s'\n" "$url" >> .env
  fi
}

case "${1:-start}" in
  start) make_env; $DOCKER compose up -d --build --remove-orphans ;;
  stop)  $DOCKER compose down; exit 0 ;;
  logs)  $DOCKER compose logs -f --tail=100; exit 0 ;;
  *)     echo "Use: bash start.sh [start|stop|logs]"; exit 1 ;;
esac

$DOCKER compose ps
echo "Web portal: port 8090"
