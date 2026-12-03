# CAPSTONE-VERIFICATION — Cloud-Native Bookings Platform

Record the evidence for each stage of the end-to-end path. Paste the command you ran
and the key line of output (or a screenshot file name) in every row.

- **Repository:** `git@github.com:pradeepgadde/bookings-platform.git` (GitHub `pradeepgadde`)
- **Registry namespace:** Docker Hub `gaddepradeep`
- **Cluster:** Docker Desktop, context `docker-desktop`, namespace `default`
- **Date:** 2026-12-03

| # | Stage | Command / action | Evidence (key output) | Pass? |
|---|---|---|---|---|
| 1 | Commit pushed | `git push origin main` | Build commit **`ae62caa`** ("Lab 20: assemble capstone repository", `742d980..ae62caa main -> main`). Deploy commit **`4ff16b7`** ("Deploy bookings-api ae62caa", `ae62caa..4ff16b7 main -> main`) | ✅ |
| 2 | Automated build passed | GitHub Actions run for `ae62caa` | Indirect: the image tag `ae62caa` exists on Docker Hub (stage 3), which only the CI publish job creates. **Run URL not captured yet** (`gh run list --workflow ci.yml --commit ae62caa`) | ⏳ Pending |
| 3 | Image published | `docker pull --platform linux/amd64 gaddepradeep/bookings-api:ae62caa` | `Status: Downloaded newer image for gaddepradeep/bookings-api:ae62caa` · digest `sha256:a2762c50e68d8c74e9a0aecdab41ac8278cde9008247b63536ca90b573b41c83` (amd64 only, see notes) | ✅ |
| 4 | Automated sync | `kubectl -n argocd get application bookings-platform -o jsonpath='{.status.sync.status} {.status.health.status} {.status.sync.revision}'` | `Synced Progressing 4ff16b7…` → `Synced Healthy 4ff16b72a29795a72bfee8778b179143f11a7185` (= deploy commit). `kubectl rollout status deployment/bookings-api` → `successfully rolled out`; Deployment image = `gaddepradeep/bookings-api:ae62caa` | ✅ |
| 5 | Ingress request | `curl -s http://localhost/api/version` | `{"service":"bookings-api","version":"ae62caa","message":"Bookings API v2 - rolled out by Swarm","host":"bookings-api-cf94b4c45-fn22d","uid":1000}` | ✅ |
| 6 | Booking submitted | form at `http://localhost/`, then `curl -s http://localhost/api/bookings` | booking id **4**: `{"id":4,"guest_name":"Capstone Reviewer","room":"501","nights":2}` | ✅ |
| 7 | Persistence across pod loss | `kubectl delete pod bookings-db-0` → `kubectl wait --for=condition=Ready pod/bookings-db-0` → `psql … WHERE guest_name='Capstone Reviewer'` | Pod recreated (`condition met`); row still present: `4 \| Capstone Reviewer \| 501 (1 row)`. `db-pvc` `Bound` 1Gi RWO `hostpath` | ✅ |
| 8 | Dashboard panel | Grafana "Bookings Platform" dashboard during `bash scripts/curl-loop.sh http://localhost/api/version 120` | Not captured yet: screenshot to `evidence/grafana-dashboard.png` | ⏳ Pending |

### Pre-flight checks (same session)

| Check | Command | Result |
|---|---|---|
| Repository layout | `verify-lab20.sh --layout` | `layout: passed=32 failed=0` |
| Compose file valid | `docker compose config --quiet` | `compose ok` |
| Swarm stack valid | `docker compose -f swarm-stack.yml config --quiet` | `stack ok` |
| Raw manifests valid | `kubectl apply --dry-run=client -f k8s/` | all objects `configured (dry run)` |
| Chart lints | `helm lint chart` | `1 chart(s) linted, 0 chart(s) failed` (INFO: icon recommended) |
| Rendered image tag | `helm template bookings chart \| grep 'bookings-api:'` | `image: "gaddepradeep/bookings-api:ae62caa"` |
| Starting state | `kubectl -n argocd get application bookings-platform` · `kubectl get pods` | `Synced Healthy`; 4 api, 2 web, `bookings-db-0`, Redis master + replica Running; `db-init` and `status-report` Jobs Completed |

## Walkthrough exercised
- **Routing:** `/api` through the Ingress confirmed (stage 5). `/` was used for the booking form (stage 6). ✅
- **Configuration** (ConfigMap values in `/api/config`): ⏳ not captured. Run `curl -s http://localhost/api/config`.
- **Secrets** (`dbPasswordSource`): ⏳ not captured. Same `/api/config` call.
- **Persistence:** stage 7. ✅
- **Recovery:** the StatefulSet recreated `bookings-db-0` after deletion and it reached Ready. ✅
- Full scripted run: ⏳ `bash scripts/capstone-walkthrough.sh | tee evidence/walkthrough.log`

## Acceptance criteria review
| Criterion | Met? | Notes / gaps / trade-offs |
|---|---|---|
| Hardened non-root image, scanned in CI | ✅ (with gap) | `verify-lab20`: "api/Dockerfile runs as a non-root USER"; running pod reports `"uid":1000`. Trivy runs with `--exit-code 0`, so findings don't fail the build (known gap). CI run URL still to attach. |
| Compose, Swarm and Kubernetes definitions all present | ✅ | Layout 32/32; `compose ok`, `stack ok`, `kubectl apply --dry-run=client` clean. |
| Published semantic-version and commit-SHA tags | ⚠️ Partly | SHA tag `ae62caa` pulled from Docker Hub. `v1.0.0` is referenced in `k8s/` and for `web`, but was not checked on Docker Hub in this session. CI publishes **linux/amd64 only**: a plain `docker pull` on Apple Silicon fails with `no matching manifest for linux/arm64/v8`. |
| Chart installs cleanly; values drive every environment setting | ⚠️ Partly | `helm lint` passes; changing `api.tag` in `values.yaml` changed the rendered image and the cluster. The rendered template still carries `# TODO: build from imageRegistry, api.image, api.tag`, so the image line should be confirmed as fully built from values. |
| Git is the only way changes reach the cluster | ✅ (app) | The new version reached the cluster only through commit `4ff16b7` and an Argo CD sync of that revision. Trade-off: the Redis release `bookings-cache` (`redis-28.3.16`, revision 3) is installed with Helm outside Argo CD. |
| Data survives database pod deletion | ✅ | Stage 7: booking id 4 survived deletion of `bookings-db-0`; data on PVC `db-pvc`. |
| Metrics visible on the dashboard | ⏳ Pending | Stage 8 screenshot still to capture. |

### Observations
- The API `message` still reads "Bookings API v2 - rolled out by Swarm" from an earlier lab. It's cosmetic, but you could update the ConfigMap value for the capstone.
- Argo CD's revision is the deploy commit (`4ff16b7`), while the image tag is the build commit (`ae62caa`). This is expected with the manual tag-bump flow.

## Still to do before tagging
```bash
gh run list --workflow ci.yml --commit ae62caa          # stage 2: run URL, all steps green
docker manifest inspect gaddepradeep/bookings-api:ae62caa   # optional: confirm platforms
#   Docker Hub tags page: https://hub.docker.com/r/gaddepradeep/bookings-api/tags
curl -s http://localhost/api/config                     # Configuration + Secrets evidence
bash scripts/capstone-walkthrough.sh | tee evidence/walkthrough.log
bash scripts/curl-loop.sh http://localhost/api/version 120   # stage 8: screenshot Grafana
git add CAPSTONE-VERIFICATION.md evidence/ && git commit -m "Lab 20: capstone evidence" && git push origin main
git tag capstone-final && git push origin capstone-final
```

Repository tag: `capstone-final` (⏳ not created yet)
