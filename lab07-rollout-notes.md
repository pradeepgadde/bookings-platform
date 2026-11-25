# Lab 07 — Rollout notes (bookings-platform)

Student name:

## Section 1 — Stack, network and publishing
- docker stack services bookings (after labelling):
- bookings_api error while the label was missing:
- bookings_app-net scope / driver / subnet:
- nslookup api (VIP):
- nslookup tasks.api (task IPs):
- Ingress mode: port opened on ______; docker ps Ports column for web tasks:
- Host mode: second hostmode task state and reason:

## Section 2 — Rolling update to bookings-api:v2
| Run | Update order | Loop duration | ok | failed |
|---|---|---|---|---|
| 1 | stop-first | 90 s | | |
| 2 | start-first (--force) | 90 s | | |

- Why the two runs differ:

## Section 3 — Failed update and rollback
- Error printed by docker service update --image bookings-api:v99:
- Task state and ERROR column of the v99 task:
- UpdateStatus after the failure:
- Loop result during the failed rollout (ok / failed):
- UpdateStatus and image after --rollback:
- What changed in swarm-stack.yml afterwards, and why:
