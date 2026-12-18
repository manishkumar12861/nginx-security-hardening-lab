# Nginx Security Hardening Lab

A reproducible Docker-based environment demonstrating Nginx reverse proxy hardening, sensitive file protection and backend network isolation.

## Architecture

```mermaid
graph TD
    Client --> Nginx
    Nginx --> Frontend
    Nginx --> A[Service A - 8002]
    Nginx --> B[Service B - 8003]
    Nginx --> C[Service C - 8004]
```

Only Nginx publishes HTTP ports. All backend services use an internal Docker network.

## Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose with gateway priority support
- Bash, curl and OpenSSL

## Quick Start

```bash
bash scripts/create-fixtures.sh
docker build -t nginx-lab-api:local ./services
docker build -t nginx-lab-gateway:local ./nginx
docker compose up -d --wait
```

The default application endpoint is http://localhost.

For local development where port 80 is unavailable:

```bash
export NGINX_BIND_IP=127.0.0.1
export NGINX_HTTP_PORT=18080
docker compose up -d
```

## Security Controls

- Hidden file and directory restrictions
- Backup and database dump file filtering
- URI normalization and SPA fallback protection
- Restricted ACME challenge exception
- Nginx version suppression
- Internal Docker network with unpublished backend ports
- Non-root backend execution and read-only filesystems
- Restricted Linux capabilities
- API rate limiting and HTTP security headers
- Structured access logs and log rotation
- Container resource limits and health checks
- Digest-pinned base images

## Security Testing

```bash
bash scripts/check.sh http://127.0.0.1:18080
bash scripts/check-runtime.sh http://127.0.0.1:18080
```

Adjust the URL according to the configured HTTP port.

## Validation Results

| Security check | Baseline expectation | Hardened local result |
|---|---|---|
| Hidden files | Accessible | 404 |
| Backup files | Accessible | 404 |
| Backend file routes | Accessible | 404 |
| Encoded URI requests | Accessible | 404 |
| Direct backend ports | Locally accessible | Connection failed |
| Nginx version | Visible | Hidden |
| Application health | 200 | 200 |
| ACME challenge | 200 | 200 |

The local HTTP regression test passed all 18 checks.

Evidence:

- [Baseline assessment](evidence/before.txt)
- [Hardened assessment](evidence/after.txt)
- [HTTPS verification](evidence/tls.txt)
- [Runtime security verification](evidence/runtime.txt)

## Vulnerable Baseline

Use the baseline only for local security testing.

```bash
docker compose down
docker compose -f compose.baseline.yaml up -d --wait
curl -i http://localhost/.env
curl -i http://localhost/service-a/.env
curl -I http://localhost/
curl http://localhost:8002/health
docker compose -f compose.baseline.yaml down
```

Use the configured HTTP port if it differs from port 80.

## Optional HTTPS

```bash
bash scripts/create-certs.sh
export NGINX_BIND_IP=127.0.0.1
docker compose -f compose.yaml -f compose.tls.yaml up -d
curl --cacert certs/localhost.crt https://localhost/service-a/health
```

## CI and Vulnerability Scanning

GitHub Actions builds the backend image, validates Nginx, runs security regression tests and scans images using Trivy.

The workflow fails on fixable High and Critical vulnerabilities.

## Rollback

Review the failed change and revert the relevant Git commit. Rebuild the application image, validate Docker Compose and Nginx configuration, redeploy and rerun the security tests. Never roll back production to the intentionally vulnerable baseline.

## Limitations

- Python built-in HTTP server is used for demonstration only.
- HTTPS uses a locally generated self-signed certificate.
- Standard Nginx still identifies itself in the Server header.
- Resource limits require workload-specific tuning.
- Production deployments require trusted certificates, monitoring and regular image updates.
- Windows Docker Desktop wildcard port forwarding experienced timeouts. Local validation succeeded using loopback port 18080.
- Independent external-machine connectivity validation and GitHub CI execution remain to be confirmed.

## Cleanup

```bash
docker compose down
```
