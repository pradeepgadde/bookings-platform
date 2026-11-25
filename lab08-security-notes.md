# Lab 08 security notes — bookings-platform

Student name:

## Section 1 — The problem (Lab 7 spec)
docker service inspect bookings_api ... Env (paste):

## Section 2 — Where an environment password leaks
docker inspect envdemo (Config.Env):
/proc/1/environ:
child shell:

## Section 3 — Audit of Dockerfile.bad
| Line | Instruction | Rule (P/C/M/U) | Correction |
|---|---|---|---|
|  |  |  |  |

## Section 4 — Secured stack evidence
Service Env after redeploy:
Service Secrets after redeploy:
curl /api/config dbPasswordSource:
curl /api/ready:
docker exec <task> id -u:
mount | grep secrets:
docker history --no-trunc bookings-api:v3 | grep -c b00kings:

## Section 5 — Runtime caps
docker stats capped (CPU %, MEM USAGE / LIMIT):
docker inspect Memory / NanoCpus:
OOM demo exit code:

## Section 6 — Content trust (record exactly what YOUR machine did)
docker pull alpine:3.20 with DOCKER_CONTENT_TRUST=1 (paste):
docker version --format '{{.Client.Version}}':
Outcome (A signed / B no trust data / C CLI 29+ ignores content trust):
docker trust inspect --pretty alpine:3.20:
docker run bookings-api:v3 with trust on:
Explanation in your own words:

## Section 7 — api/Dockerfile checklist
[ ] P pinned base tag   [ ] C no embedded credentials   [ ] M minimal packages   [ ] U explicit non-root USER
