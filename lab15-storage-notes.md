# Lab 15 — Storage Notes (bookings-platform)

Student name:
Cluster context (kubectl config current-context):

## Section 1 — StorageClass (Part 1)
Default class name: ____
Provisioner: ____
Reclaim policy: ____
Volume binding mode: ____
Allow volume expansion: ____
Annotation that marks it default: ____
PVs that existed before the claim: ____

## Section 2 — Claim and volume (Part 2)
Claim name / namespace: ____
Requested capacity and access mode: ____
Status sequence observed (e.g. Pending -> Bound): ____
Bound PV name: ____
PV source type and path: ____
PV reclaim policy: ____

## Section 3 — Access mode justification (Part 2)
Why ReadWriteOnce fits PostgreSQL: ____
Why not ReadWriteMany: ____
How would you scale the database instead: ____

## Section 4 — Durability test (Parts 3-4)
Evidence of the mount (describe pod ClaimName, df mount point, pgdata listing): ____
Rows inserted through the ingress (ids and guest names): ____
Pod UID before delete: ____
Pod UID after delete: ____
Claim volume name before / after: ____
Rows present after delete: ____
What happened to the rows in Lab 14 (emptyDir), and why is it different now: ____

## Section 5 — Claim, class and driver (Part 5)
Chain (fill in real names):
pod ____ -> volume ____ -> PVC ____ -> PV ____ -> StorageClass ____ -> provisioner ____
Output of kubectl get csidrivers: ____
Is the provisioner a CSI driver? ____
What a CSI driver would do for this claim on a cloud cluster: ____
What `kubectl delete pvc db-pvc` would do under this reclaim policy (do not run it): ____
