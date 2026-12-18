#!/usr/bin/env bash
set -u
BASE="${1:-http://127.0.0.1:18080}"
echo "HARDENED SECURITY ASSESSMENT"
date -Iseconds
docker compose ps
docker compose exec -T nginx nginx -t
for p in / /service-a/health /service-b/health /service-c/health /.env /.git/config /config.bak /db.sql /backup.zip /settings.old /.config.swp /index.html~ /DB.SQL /service-a/.env /service-a/.git/config /%2eenv /x/../.env /backup.tar.gz /app.log /config.php.orig /service-a/db.sql /service-a/%2eenv /.well-known/acme-challenge/demo-token /.well-known/.env; do
  echo
  echo "curl -i --path-as-is $BASE$p"
  curl --noproxy "*" --path-as-is -siS --max-time 10 "$BASE$p"
  echo
done
for p in /.env /service-a/.env; do
  echo "curl -I $BASE$p"
  curl --noproxy "*" -sSI --max-time 10 "$BASE$p"
done
for port in 8002 8003 8004; do
  echo "Testing direct backend port $port"
  curl --noproxy "*" -siS --connect-timeout 3 --max-time 5 "http://127.0.0.1:$port/health"
  echo "curl exit code: $?"
done
