# Lab 19 — Git-driven delivery notes (bookings-platform)

Student name:
Repository URL (from lab18-ci-notes.md):

## 1. Install
- argocd pods Running (count):
- CRDs found (kubectl get crd | grep argoproj):
- Interface reached at: https://localhost:8081 (logged in as admin: yes/no) — NEVER record the password
- Did the install need --server-side --force-conflicts? (yes/no)

## 2. Handover and registration
- helm list after uninstall:
- imageRegistry committed in chart/values.yaml:
- Application fields: repoURL / targetRevision / path / destination server / destination namespace:
- Status right after apply (sync / health):

## 3. First sync — every managed resource
| Kind | Name | Sync | Health |
|---|---|---|---|
| | | | |

## 4. Git drives the cluster
- Commit that changed replicas (SHA) and time until 4/4:
- .status.sync.revision matched git rev-parse HEAD (yes/no):
- Self-heal: what happened after kubectl scale --replicas=1:
- CI image tag delivered through Git, and /api/version output:

## 5. Deliberate failure
- Change committed:
- Status shown (sync / health):
- Condition or operation message (first line):
- Was the running Deployment affected? Why?
- Repair commit (SHA) and final status:
- Would the Lab 18 pipeline have caught this change? Why or why not?
