# CAPSTONE-VERIFICATION — Cloud-Native Bookings Platform

Record the evidence for each stage of the end-to-end path. Paste the command you ran
and the key line of output (or a screenshot file name) in every row.

| # | Stage | Command / action | Evidence (key output) | Pass? |
|---|---|---|---|---|
| 1 | Commit pushed | `git push origin main` | commit SHA: | |
| 2 | Automated build passed | GitHub Actions run for that SHA | run URL + all steps green: | |
| 3 | Image published | Docker Hub tags page | tag `<short-sha>` present: | |
| 4 | Automated sync | Argo CD app `bookings-platform` | Synced + Healthy, revision = SHA: | |
| 5 | Ingress request | `curl http://localhost/api/version` | JSON with new version: | |
| 6 | Booking submitted | form at `http://localhost/` | booking id: | |
| 7 | Persistence across pod loss | `kubectl delete pod bookings-db-0`, then list bookings | row still present: | |
| 8 | Dashboard panel | Grafana "Bookings Platform" dashboard during curl loop | CPU / network spike observed: | |

## Walkthrough exercised
- Routing (`/` and `/api`) · Configuration (ConfigMap values in `/api/config`) ·
  Secrets (`dbPasswordSource`) · Persistence (step 7) · Recovery (self-heal after pod deletion)

## Acceptance criteria review
| Criterion | Met? | Notes / gaps / trade-offs |
|---|---|---|
| Hardened non-root image, scanned in CI | | |
| Compose, Swarm and Kubernetes definitions all present | | |
| Published semantic-version and commit-SHA tags | | |
| Chart installs cleanly; values drive every environment setting | | |
| Git is the only way changes reach the cluster | | |
| Data survives database pod deletion | | |
| Metrics visible on the dashboard | | |

Repository tag: `capstone-final`
