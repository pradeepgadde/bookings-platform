# Lab 17 — Landscape note (bookings-platform)

Student name:

## 1. Placing the packaging and delivery projects
Source: the cloud native landscape site (search each project, open its card).

| Project | Category > Subcategory | Maturity level | Problem it was created to solve | Where it appears in this course |
|---|---|---|---|---|
| Helm | | | | |
| Argo CD | | | | |
| Flux | | | | |
| Harbor | | | | |
| Prometheus | | | | |
| Kubernetes | | | | |

One more project you found in the same subcategories, with its level:

## 2. How a project moves between levels
In three or four sentences: what evidence (adopters, contributors, governance, security audit) moved one of the
projects above to its current level?

## 3. Release lifecycle (Part 2 evidence)
helm list row for bookings-cache:
helm history bookings-cache (paste):

```
```

## 4. Chart (Parts 3–4 evidence)
Objects rendered by helm template (kind counts):
Differences between k8s/api-deployment.yaml and the rendered version:
-
-
Prometheus kubernetes-pods pool after installing release bookings (up / total):
