#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p certs
umask 077
MSYS2_ARG_CONV_EXCL="*" openssl req -x509 -nodes -days 30 -newkey rsa:2048 -sha256 -keyout certs/localhost.key -out certs/localhost.crt -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
