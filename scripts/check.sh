#!/usr/bin/env bash
BASE="${1:-http://127.0.0.1:18080}"
FAILED=0
check() { CODE=$(curl --path-as-is -s --max-time 10 -o /dev/null -w "%{http_code}" "$BASE$2"); if [ "$CODE" = "$1" ]; then echo "PASS: $2 ($CODE)"; else echo "FAIL: $2 ($CODE)"; FAILED=$((FAILED+1)); fi; }
check 200 /
for s in service-a service-b service-c; do check 200 "/$s/health"; done
for p in /.env /.git/config /db.sql /config.bak /backup.zip /settings.old /.config.swp /index.html~ /DB.SQL /%2eenv /x/../.env /service-a/.env /service-a/.git/config /service-a/db.sql /service-a/config.bak /backup.tar.gz /app.log /config.php.orig; do check 404 "$p"; done
check 200 /.well-known/acme-challenge/demo-token
check 404 /.well-known/.env
echo "Failed checks: $FAILED"
exit "$FAILED"
