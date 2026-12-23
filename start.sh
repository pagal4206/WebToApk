#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

make_env() {
  touch .env
  if ! grep -q '^BUILDER_SHARED_SECRET=.' .env; then
    sed -i '/^BUILDER_SHARED_SECRET=/d' .env
    [ -z "$(tail -c1 .env)" ] || echo >> .env
    echo "BUILDER_SHARED_SECRET=$(openssl rand -hex 32)" >> .env
    echo "Secret .env mein ban gaya."
  fi
}

case "${1:-start}" in
  start) make_env; docker compose up -d --build --remove-orphans ;;
  stop)  docker compose down; exit 0 ;;
  logs)  docker compose logs -f --tail=100; exit 0 ;;
  *)     echo "Use: bash start.sh [start|stop|logs]"; exit 1 ;;
esac

docker compose ps
echo "Web portal: port 8090"
