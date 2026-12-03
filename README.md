# Cloud-Native Bookings Platform

A three-tier containerised web application built across the twenty labs of the
Docker & Kubernetes Bootcamp: a static web front end (nginx), a Node.js API, and a
PostgreSQL datastore fronted by a Redis cache. Delivered from this one repository by a
CI pipeline and a Git-driven delivery controller onto the Kubernetes cluster built into
Docker Desktop.

> SAMPLE README — `sample` stands for your own Docker Hub and GitHub account names.

## Architecture

```
browser ──► Ingress app-ingress (/ and /api) ──► web Service ──► bookings-web pods (nginx)
                                             └─► api Service ──► bookings-api pods (Node.js) ──► bookings-db-0 (PostgreSQL, PVC db-pvc)
                                                                                           └──► bookings-cache-redis-master (Redis, Helm release)
Git push ──► CI pipeline (lint · build · scan · chart validate · publish) ──► Docker Hub  sample/bookings-api:<short-sha>
Git repo ──► Argo CD Application bookings-platform (path chart/, branch main) ──► namespace default
Prometheus scrapes cAdvisor + annotated API pods ──► Grafana dashboard "Bookings Platform — Cluster & Pods"
```

| Namespace | What runs there |
|---|---|
| `default` | Deployments `bookings-api` (4 — `api.replicas` since Lab 19) and `bookings-web` (2), StatefulSet `bookings-db`, Services `api`, `web`, `bookings-db` (headless), Ingress `app-ingress`, ConfigMap `app-config`, Secret `app-secrets`, PVC `db-pvc`, Job `db-init`, CronJob `status-report`, Redis release `bookings-cache` |
| `argocd` | Argo CD and the Application `bookings-platform` |
| `monitoring` | Prometheus and Grafana (from `monitoring/monitoring-stack.yaml`) |
| `ingress-nginx` | The ingress controller that owns `http://localhost/` |

## Repository layout

| Path | Built in | Purpose |
|---|---|---|
| `api/` | Labs 2, 8 | API source and hardened non-root Dockerfile |
| `web/` | Lab 5 | Static front end and nginx proxy template |
| `db/seed.sql` | Lab 3 | Idempotent schema and starter rows |
| `docker-compose.yml`, `.env` | Lab 5 | Single-host stack |
| `swarm-stack.yml` | Labs 7, 8 | Swarm stack: limits, rolling updates, mounted secret |
| `k8s/` | Labs 11–15 | Raw Kubernetes manifests (reference; the cluster runs `chart/`) |
| `monitoring/` | Lab 16 | Prometheus + Grafana bundle and dashboard |
| `chart/` | Lab 17 | Helm chart of the application; `cache-values.yaml` for Redis |
| `.github/workflows/ci.yml` | Lab 18 | CI pipeline |
| `argocd/application.yaml` | Lab 19 | Git-driven delivery entry point |
| `scripts/` | Labs 7, 16, 20 | Traffic loop and capstone walkthrough (bash and PowerShell) |
| `CAPSTONE-VERIFICATION.md`, `evidence/` | Lab 20 | Evidence for every delivery stage |

## Prerequisites

| Tool | Version used |
|---|---|
| Docker Desktop, Kubernetes enabled (single node `docker-desktop`) | Engine 27.x |
| kubectl (bundled with Docker Desktop) | v1.31.x client |
| Helm | v3.16.x |
| Git | 2.4x |
| GitHub account (public repository, Actions secrets `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`) | — |
| Docker Hub account (public repositories `bookings-api`, `bookings-web`) | — |

Windows: run every command in the WSL 2 Ubuntu terminal with Docker Desktop's WSL integration on.

## Run it

### 1. Single host with Compose
```bash
docker volume create pg_data
docker network create app-net
docker compose up -d --build            # http://localhost:8080  (API on :3000)
docker compose down                     # stop before using the cluster
```

### 2. Swarm stack
```bash
docker swarm init
docker node update --label-add tier=app $(docker node ls -q)
echo "b00kings-db-pass" | docker secret create db_password -
docker stack deploy -c swarm-stack.yml bookings     # http://localhost:8080
docker stack rm bookings && docker swarm leave --force
```

### 3. Kubernetes, delivered from Git (how the capstone runs)
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.12.1/deploy/static/provider/cloud/deploy.yaml
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install bookings-cache bitnami/redis -f chart/cache-values.yaml
kubectl apply -f monitoring/monitoring-stack.yaml
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -n argocd -f argocd/application.yaml   # Argo CD installs chart/ into default
```
Open `http://localhost/`. Argo CD UI: `kubectl -n argocd port-forward svc/argocd-server 8081:443`
→ https://localhost:8081 (user `admin`, password from secret `argocd-initial-admin-secret`).
Grafana: `kubectl -n monitoring port-forward svc/grafana 3000:3000` → http://localhost:3000
(admin/admin), then import `monitoring/dashboard.json`.

Without Argo CD, `helm install bookings ./chart` installs the same objects — never run both,
because Helm and Argo CD would fight over ownership.

### Deploying a change
1. Push a commit to `main`; CI publishes `sample/bookings-api:<short-sha>`.
2. Set `api.tag: "<short-sha>"` (quoted) in `chart/values.yaml`, commit and push.
3. Argo CD syncs the new revision; `curl http://localhost/api/version` reports the SHA.

## Verify it

```bash
bash scripts/capstone-walkthrough.sh | tee evidence/walkthrough.log   # routing, config, secrets, persistence, recovery
bash scripts/curl-loop.sh http://localhost/api/version 120           # traffic for the dashboard
```
Evidence for each delivery stage is recorded in [CAPSTONE-VERIFICATION.md](CAPSTONE-VERIFICATION.md).

## API

| Route (also under `/api`) | Purpose |
|---|---|
| `GET /health` | Liveness — answers even with no database |
| `GET /ready` | Readiness — 503 until PostgreSQL answers |
| `GET /version` | Version, message, serving host, runtime uid |
| `GET /config` | Effective settings and where the DB password came from (never its value) |
| `GET /bookings` · `POST /bookings` | List (Redis-cached) and create bookings |
| `GET /metrics` | Prometheus text metrics |

## Known gaps and trade-offs

| Item | Kind | Reason | Next fix |
|---|---|---|---|
| Lab DB password committed in `chart/values.yaml` and `.env` | Gap | Keeps the labs self-contained | Inject from an external secret store at deploy time |
| Trivy scan uses `--exit-code 0` | Gap | Base-image findings would block every build | Fail on CRITICAL once the base image is patched |
| CI builds only `bookings-api` | Gap | The web image rarely changes | Add a second build-and-push job for `web/` |
| One node, one PostgreSQL replica, hostpath storage | Trade-off | Docker Desktop is a single-node cluster | Replicated database and backups on a multi-node cluster |
| Image tag bumped by a manual commit | Trade-off | Every deploy is a reviewable Git change | Automate the bump from CI as a pull request |
| `chart/` and `k8s/` both kept | Trade-off | `k8s/` documents Labs 11–15 | Generate `k8s/` from `helm template` or delete it |
| Grafana without a volume; no TLS on the Ingress; Redis without auth | Gap | Lab scope | Persistent Grafana storage, TLS certificates, Redis auth |

## Submission

Repository: https://github.com/sample/bookings-platform · tag `capstone-final`
