# Lab 12 — Workload decisions

Student:

For each workload answer the three questions (Yes/No + one reason), then name the controller.

| Workload | Identity (addressed by a stable name?) | Ordering (start/stop sequence matters?) | Storage (own disk that follows the replica?) | Controller |
|---|---|---|---|---|
| bookings-api | | | | |
| bookings-web | | | | |
| bookings-db | | | | |
| bookings-cache (Redis, Lab 17) | | | | |
| db-init | | | | |
| status-report | | | | |
| node-agent | | | | |

## Observed in Part 3
- Before delete: bookings-db-0 UID ______ IP ______ row count ______
- After delete:  bookings-db-0 UID ______ IP ______ row count / error ______
- Conclusion (identity vs durability):

## Ordered rollout (Part 1)
- Scale 1 -> 3 order observed:
- Scale 3 -> 1 order observed:
