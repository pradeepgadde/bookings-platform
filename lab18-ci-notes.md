# Lab 18 — CI pipeline notes (bookings-platform)

Student name:

## 1. Repository
- GitHub repository URL: https://github.com/<YOURHANDLE>/bookings-platform
- Default branch:
- Feature branch pushed:
- Release tag pushed (git ls-remote --tags origin):
- Authentication used (HTTPS token with repo+workflow scopes / SSH key):

## 2. Secrets (names only — NEVER values)
- Repository secret 1:
- Repository secret 2:
- Docker Hub token permission:
- Token search result (Part 3, step 3 — git grep for the Docker Hub token prefix):

## 3. Pipeline runs
- Pull request run URL:
- Steps skipped on the pull request run, and why:
- Main run URL (green):
- Commit short SHA (git rev-parse --short=7 HEAD) : 7c019bf
- Image published on Docker Hub: <DOCKERHUB_USER>/bookings-api:<sha>

## 4. Deliberate failures
| # | Change made | Failing step | First ERROR line | Fix commit SHA |
|---|---|---|---|---|
| 1 | COPY -> COPPY | | | |
| 2 | FROM node -> FROM nod | | | |

## 5. Which stage catches which failure
| Failure | Stage / step that catches it |
|---|---|
| Misspelt Dockerfile instruction | |
| Base image tag that does not exist | |
| Broken chart template | |
| Missing DOCKERHUB_TOKEN secret | |
| HIGH/CRITICAL vulnerability (with --exit-code 1) | |
