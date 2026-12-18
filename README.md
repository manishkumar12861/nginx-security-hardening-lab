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

## Findings in the Provided Nginx Configuration

| Original problem | Risk | Remediation and rationale |
|---|---|---|
| No hidden-file restriction | Secrets and Git metadata could be downloaded | Reject dot-prefixed URI segments with HTTP 404 |
| No backup extension filtering | Database dumps and backup files could be exposed | Apply case-insensitive extension restrictions |
| Unrestricted SPA fallback | Sensitive nonexistent paths could return a misleading 200 | Evaluate security restrictions before serving the frontend fallback |
| Unrestricted proxy paths | Sensitive backend files could be accessed through service routes | Apply common security regex rules to frontend and proxy paths |
| Nginx version disclosure | Reveals software version information | Disable server tokens in the HTTP context |
| Direct backend connectivity | Allows clients to bypass the reverse proxy | Remove host port mappings and isolate backend containers |
| Untrusted forwarded headers | Client-supplied forwarding information may be retained | Replace X-Forwarded-For at the public gateway |

The original configuration also required adaptation for Docker: loopback addresses were replaced with Docker service names because each container has its own network namespace.

The well-known exception is deliberately restricted to ordinary files. Nested hidden files and missing challenge files return 404 instead of the SPA page.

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

## Network Isolation and UFW Bypass

I chose an internal Docker network instead of relying solely on UFW. Docker-published ports can bypass ordinary UFW rules because Docker redirects traffic through NAT before normal host firewall filtering.

Only Nginx publishes a host port. Services A, B and C have no host port mappings and are attached exclusively to an internal backend network. Nginx connects to both frontend and backend networks, making it the authorized application entry point.

This removes unnecessary public exposure rather than depending on a firewall to block already published ports. Docker administrators and authorized backend-network peers remain trusted.

Reference: https://docs.docker.com/engine/network/packet-filtering-firewalls/#docker-and-ufw

## Security Testing

Run the normal hardened deployment tests:

```bash
bash scripts/check.sh http://127.0.0.1:18080
bash scripts/check-runtime.sh http://127.0.0.1:18080
```

To prove Nginx itself blocks sensitive upstream files, enable the local-only gateway test override:

```bash
docker compose -f compose.yaml -f compose.gateway-test.yaml up -d --wait --force-recreate service-a nginx
bash scripts/check.sh http://127.0.0.1:18080
```

The override enables dummy file serving in Service A without publishing its backend port. See the gateway proof evidence for the internal HTTP 200 and gateway HTTP 404 comparison.

Restore the normal secure deployment after testing:

```bash
docker compose up -d --wait --force-recreate service-a nginx
```

## Validation Results

| Security check | Observed baseline | Hardened local result |
|---|---|---|
| Hidden files | Accessible | 404 |
| Backup files | Accessible | 404 |
| Backend file routes | Accessible | 404 |
| Encoded URI requests | Accessible | 404 |
| Direct backend ports | Locally accessible | Connection failed |
| Nginx version | Visible | Hidden |
| Application health | 200 | 200 |
| ACME challenge | 200 | 200 |

The local HTTP regression test passed all 24 checks.

Evidence:

- [Baseline assessment](evidence/before.txt)
- [Hardened assessment](evidence/after.txt)
- [Raw HTTP responses and connectivity evidence](evidence/after-raw.txt)
- [Independent Nginx upstream blocking proof](evidence/gateway-proof.txt)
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
