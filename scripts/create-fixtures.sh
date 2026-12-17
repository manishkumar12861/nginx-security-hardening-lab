#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

for dir in frontend/build services/service-a; do

    mkdir -p "$dir/.git"

    printf 'API_KEY=FAKE_TEST_KEY\n' > "$dir/.env"
    printf 'dummy git configuration\n' > "$dir/.git/config"
    printf 'demo backup\n' > "$dir/config.bak"
    printf "SELECT 'demo';\n" > "$dir/db.sql"
    printf 'demo archive\n' > "$dir/backup.zip"
    printf 'old index\n' > "$dir/index.html~"
    printf 'demo swap file\n' > "$dir/.config.swp"
    printf 'old settings\n' > "$dir/settings.old"

done

mkdir -p frontend/build/.well-known/acme-challenge

printf 'demo-acme-token\n' \
    > frontend/build/.well-known/acme-challenge/demo-token

printf 'FAKE_SECRET=blocked\n' \
    > frontend/build/.well-known/.env

echo "Security test fixtures created successfully."
