# Lab 06 — Swarm notes (bookings-platform)

Student name:

## Section 1 — The node
- Node ID:
- Hostname:
- Role (manager/worker) and MANAGER STATUS:
- Availability:
- Manager address (host:port):
- docker info Swarm lines (Swarm / Is Manager / Managers / Nodes):

## Section 2 — Join tokens and quorum
- What the worker token admits:
- What the manager token admits, and why it is more sensitive:
- Fields shared by both tokens (output of cut -d- -f1-3):
- Did rotating the worker token change the manager token? (yes/no):

| Managers | Majority (quorum) | Failures tolerated |
|---|---|---|
| 3 | | |
| 4 | | |
| 5 | | |

- Why four managers are no better than three:

## Section 3 — Service and scaling
- Standalone container after docker rm -f (replaced? yes/no):
- docker service ls line for bookings-web:
- Task names at 2 replicas:
- REPLICAS after scaling up:
- REPLICAS after scaling back:
- Result of GET / and GET /api/version through port 8080, and why:
- Which tasks served the six requests (from docker service logs):

## Section 4 — Reconciliation
- Container ID removed with docker rm -f:
- Old task ID for slot 1:
- New task ID for slot 1:
- DESIRED STATE / CURRENT STATE / ERROR of the old task:
- Declared replicas after the failure (docker service inspect):
- In my own words, what reconciliation did:

## Baseline for Lab 7
- web: image bookings-web:v1, replicas __, published port ____ -> 80
