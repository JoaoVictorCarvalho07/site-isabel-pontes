#!/usr/bin/env bash
set -euo pipefail

RAIZ="${RAIZ:-$HOME/apps/site-next}"
mkdir -p "$RAIZ/versoes" "$RAIZ/data/uploads"

NOVA=0
if [ $# -ge 1 ]; then
  DESTINO="$RAIZ/versoes/$(date -u +%Y%m%d-%H%M%S)"
  mkdir -p "$DESTINO"
  tar -xzf "$1" -C "$DESTINO" --strip-components=1
  NOVA=1
else
  DESTINO="$(ls -1dt "$RAIZ"/versoes/* | head -n 1)"
fi

test -f "$DESTINO/server.js"
test -f "$RAIZ/.env"
test -f "$RAIZ/data/site.db"

ANTERIOR="$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/app"}}{{.Source}}{{end}}{{end}}' site-next 2>/dev/null || true)"

subir() {
  docker rm -f site-next >/dev/null 2>&1 || true
  docker run -d --name site-next --restart unless-stopped --memory 1g \
    --user "$(id -u):$(id -g)" \
    -p 127.0.0.1:8082:3000 \
    --env-file "$RAIZ/.env" \
    -v "$1:/app" -v "$RAIZ/data:/dados" -w /app \
    node:22-slim node server.js >/dev/null
}

responde() {
  for tentativa in $(seq 1 30); do
    if curl -fsS -o /dev/null http://127.0.0.1:8082/sobre; then
      return 0
    fi
    sleep 1
  done
  return 1
}

subir "$DESTINO"
if responde; then
  ls -1dt "$RAIZ"/versoes/* | tail -n +4 | xargs -r rm -rf
  echo "no ar: $(basename "$DESTINO")"
  exit 0
fi

docker logs --tail 40 site-next

if [ -n "$ANTERIOR" ] && [ "$ANTERIOR" != "$DESTINO" ] && [ -f "$ANTERIOR/server.js" ]; then
  echo "falhou: voltando para $(basename "$ANTERIOR")"
  subir "$ANTERIOR"
  if responde; then
    [ "$NOVA" -eq 1 ] && rm -rf "$DESTINO"
    echo "de volta ao ar: $(basename "$ANTERIOR")"
  else
    echo "a versão anterior também não respondeu"
  fi
fi
exit 1
