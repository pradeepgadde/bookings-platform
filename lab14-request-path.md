# Lab 14 — Request Path Notes (bookings-platform)

Student name:
Cluster context (kubectl config current-context):

## Section 1 — NodePort and load spreading (Part 2)
api-nodeport PORT(S) from `kubectl get svc api-nodeport`: ____
Node port identified: ____
Result of `curl http://localhost:30080/api/version`: ____
Result of curling the api ClusterIP from the host: ____
Distinct `host` values seen in six requests: ____
Matching pod names from `kubectl get pods -l app=bookings-api`: ____

## Section 2 — Ingress (Part 3)
Ingress controller Service EXTERNAL-IP and PORT(S): ____
`kubectl get ingress app-ingress` line: ____
http://localhost/ returned: ____
http://localhost/api/bookings returned: ____

## Section 3 — Endpoints diagnosis (Part 4)
Endpoints of api (healthy): ____
Readiness test — symptom / cause / fix: ____
Broken selector — symptom / cause / fix: ____
Why did api-nodeport keep working during the selector test? ____

## Section 4 — Request path diagram (Part 5)
Replace every ____ with your real values. Mark `[kube-proxy]` on each hop where kube-proxy rules act.

```
PATH A  browser -> Ingress
  browser --> localhost:80 --> Service ingress-nginx-controller (type ____)
          --> controller pod ____ (IP ____)
          --> [/api]  pod ____ (IP ____:3000)      picked from EndpointSlice of Service ____
          --> [/]     pod ____ (IP ____:80)        picked from EndpointSlice of Service ____

PATH B  host -> NodePort
  curl --> localhost:____ --> node port on the node ____ --> pod ____ (IP ____:3000)

PATH C  debug pod -> ClusterIP
  tmp pod --> DNS api.default.svc.cluster.local = ____ --> ____:3000 ____ --> pod ____ (IP ____:3000)
```

## Section 5 — Where a service mesh sidecar would sit (conceptual, nothing installed)
Draw `[sidecar]` boxes on the diagram above, then answer:
Which pods would receive a sidecar proxy? ____
Retries — which hop, and which proxy performs them? ____
Mutual TLS — between which two components? ____
Traffic splitting — where would a 90/10 split between two API versions be decided? ____
Why does the API code not change? ____
How does the sidecar relate to kube-proxy and the Service? ____
