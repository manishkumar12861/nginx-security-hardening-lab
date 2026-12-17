#!/usr/bin/env bash
set -euo pipefail
BASE="${1:-http://127.0.0.1:18080}"
for s in service-a service-b service-c; do test -z "$(docker port "$(docker compose ps -q "$s")")"; echo "PASS: $s has no published ports"; done
for p in 8002 8003 8004; do if curl --noproxy "*" --connect-timeout 2 --max-time 4 -s "http://127.0.0.1:$p/health" >/dev/null 2>&1; then echo "FAIL: Port $p exposed"; exit 1; else echo "PASS: Port $p unreachable"; fi; done
test "$(docker network inspect nginx-security-hardening-lab_backend --format "{{.Internal}}")" = true
echo "PASS: Internal network enabled"
for p in / /.env; do RESPONSE=$(curl -si --max-time 10 "$BASE$p"); if grep -Eiq "nginx/[0-9]" <<< "$RESPONSE"; then exit 1; fi; done
echo "PASS: Nginx version hidden"
HEADERS=$(curl -sI --max-time 10 "$BASE/")
for h in X-Content-Type-Options X-Frame-Options Referrer-Policy Content-Security-Policy; do grep -iq "^$h:" <<< "$HEADERS"; echo "PASS: $h"; done
