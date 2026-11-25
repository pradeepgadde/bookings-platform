# Lab 16 — Observability notes (bookings-platform)

Student name:

## Section 1 — Three signals
| Signal | Question it answers | Example from this platform |
|---|---|---|
| Metrics | | |
| Logs | | |
| Traces | | |

## Section 2 — Install
Output of `kubectl get pods -n monitoring`:

```
```

Prometheus log line proving it is ready:

## Section 3 — Discovery and scrape targets
| Pool (job) | Up / total | Example endpoint |
|---|---|---|
| prometheus | | |
| kubernetes-cadvisor | | |
| kubernetes-pods | | |

Scrape interval (Status > Configuration):
Why bookings-api is not a target yet:
Result of the query `up` (how many series, which value):

## Section 4 — Dashboard under load
| Panel | Baseline | During load |
|---|---|---|
| Cluster CPU (cores) | | |
| Pod CPU — one bookings-api pod | | |
| Pod network receive — bookings-db-0 | | |
| Pod memory — one bookings-api pod | | |
| API requests/s | | |

## Section 5 — Logs
Command that aggregated both tiers:
One GET /api/bookings line from the API:
Error lines found during the staged incident (paste two):
Command that isolated them:

## Section 6 — Traces
What a trace of one /api/bookings request would show that metrics and logs did not:
