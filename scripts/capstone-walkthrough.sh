#!/usr/bin/env bash
# scripts/capstone-walkthrough.sh — Lab 20 scripted demonstration of the Bookings Platform.
#
# Exercises, in order:  ROUTING · CONFIGURATION · SECRETS · PERSISTENCE · RECOVERY
# Every check prints PASS or FAIL; the script exits non-zero if any check failed.
#
# Usage (from bookings-platform/):
#   bash scripts/capstone-walkthrough.sh                    # ingress at http://localhost
#   bash scripts/capstone-walkthrough.sh http://localhost | tee evidence/walkthrough.log
#   NS=default bash scripts/capstone-walkthrough.sh         # namespace Argo CD deploys into
#
# Needs: kubectl (pointing at docker-desktop), curl, grep, sed, base64.
# It DELETES pod bookings-db-0 and one bookings-api pod on purpose: the StatefulSet and
# the Deployment must bring them back. Nothing else in the cluster is changed.
set -uo pipefail

BASE="${1:-http://localhost}"
NS="${NS:-default}"
pass=0; fail=0

k()       { kubectl -n "$NS" "$@"; }
ok()      { echo "  PASS  $1"; pass=$((pass+1)); }
bad()     { echo "  FAIL  $1"; fail=$((fail+1)); }
info()    { echo "        $1"; }
section() { echo; echo "== $1 =="; }
# field KEY — print the value of "KEY" from one line of JSON on stdin (string or number)
field()   { grep -o "\"$1\":[^,}]*" | head -1 | sed -e "s/^\"$1\"://" -e 's/^"//' -e 's/"$//'; }

echo "Bookings Platform walkthrough — base URL $BASE, namespace $NS"
echo "kubectl context: $(kubectl config current-context 2>/dev/null || echo unknown)"

# ── 1. ROUTING ────────────────────────────────────────────────────────────────
section "ROUTING  (app-ingress: / -> web:80, /api -> api:3000)"
if curl -s -m 5 "$BASE/" | grep -q '<title>Bookings Platform</title>'; then
  ok "/ is served by the web tier (index.html)"
else
  bad "/ did not return the Bookings Platform page — check: kubectl -n $NS get ingress app-ingress"
fi
ver_json=$(curl -s -m 5 "$BASE/api/version")
if echo "$ver_json" | grep -q '"service":"bookings-api"'; then
  ok "/api/version is served by the api tier"
  info "version=$(echo "$ver_json" | field version)  host=$(echo "$ver_json" | field host)  uid=$(echo "$ver_json" | field uid)"
else
  bad "/api/version did not answer with service bookings-api (got: ${ver_json:-nothing})"
fi
hosts=$(for i in 1 2 3 4 5 6 7 8; do curl -s -m 3 "$BASE/api/version" | field host; done | sort -u | tr '\n' ' ')
info "pods that answered 8 requests: $hosts(the Service spreads requests across ready pods)"

# ── 2. CONFIGURATION ──────────────────────────────────────────────────────────
section "CONFIGURATION  (ConfigMap app-config -> environment of every api pod)"
cfg_json=$(curl -s -m 5 "$BASE/api/config")
want_level=$(k get configmap app-config -o jsonpath='{.data.LOG_LEVEL}' 2>/dev/null)
want_ttl=$(k get configmap app-config -o jsonpath='{.data.CACHE_TTL}' 2>/dev/null)
got_level=$(echo "$cfg_json" | field logLevel)
got_ttl=$(echo "$cfg_json" | field cacheTtl)
info "app-config: LOG_LEVEL=$want_level CACHE_TTL=$want_ttl   /api/config: logLevel=$got_level cacheTtl=$got_ttl"
if [ -n "$want_level" ] && [ "$want_level" = "$got_level" ] && [ "$want_ttl" = "$got_ttl" ]; then
  ok "running settings match the ConfigMap (dbHost=$(echo "$cfg_json" | field dbHost), redisHost=$(echo "$cfg_json" | field redisHost))"
else
  bad "running settings do not match app-config — was the ConfigMap changed without a rollout?"
fi

# ── 3. SECRETS ────────────────────────────────────────────────────────────────
section "SECRETS  (Secret app-secrets -> DB_PASSWORD; only its source is ever shown)"
src=$(echo "$cfg_json" | field dbPasswordSource)
case "$src" in
  env:*|file:*) ok "dbPasswordSource=$src (the API found the password)";;
  *)            bad "dbPasswordSource=${src:-missing} — the api pods received no database password";;
esac
pw=$(k get secret app-secrets -o jsonpath='{.data.DB_PASSWORD}' 2>/dev/null | base64 --decode 2>/dev/null)
if [ -n "$pw" ] && ! curl -s -m 5 "$BASE/api/config" "$BASE/api/version" | grep -qF "$pw"; then
  ok "the password value appears in no API response"
else
  bad "could not read app-secrets, or the password value leaked into an API response"
fi
unset pw

# ── 4. PERSISTENCE ────────────────────────────────────────────────────────────
section "PERSISTENCE  (StatefulSet bookings-db, claim db-pvc)"
guest="Walkthrough $(date +%H%M%S)"
post=$(curl -s -m 10 -X POST "$BASE/api/bookings" -H 'Content-Type: application/json' \
       -d "{\"guest_name\":\"$guest\",\"room\":\"777\",\"nights\":1}")
id=$(echo "$post" | field id)
if [ -z "$id" ]; then
  bad "POST /api/bookings failed (got: ${post:-nothing}) — skipping the persistence checks"
else
  info "created booking id=$id guest=\"$guest\""
  old_uid=$(k get pod bookings-db-0 -o jsonpath='{.metadata.uid}')
  info "deleting pod bookings-db-0 (uid $old_uid) ..."
  k delete pod bookings-db-0 --wait=true >/dev/null
  new_uid=""
  for i in $(seq 1 60); do
    new_uid=$(k get pod bookings-db-0 -o jsonpath='{.metadata.uid}' 2>/dev/null)
    [ -n "$new_uid" ] && [ "$new_uid" != "$old_uid" ] && break
    sleep 2
  done
  k wait --for=condition=Ready pod/bookings-db-0 --timeout=180s >/dev/null 2>&1
  info "new bookings-db-0 uid $new_uid on claim $(k get pod bookings-db-0 -o jsonpath='{.spec.volumes[0].persistentVolumeClaim.claimName}')"
  rows=$(k exec bookings-db-0 -- psql -U bookings -d bookings -tAc \
         "SELECT count(*) FROM bookings WHERE id=$id AND guest_name='$guest'" 2>/dev/null | tr -d '[:space:]')
  if [ "$rows" = "1" ]; then
    ok "row $id is still in PostgreSQL after the pod was replaced"
  else
    bad "row $id not found in the new bookings-db-0 (psql returned '${rows:-nothing}') — is db-pvc Bound?"
  fi
  seen=""
  for i in $(seq 1 30); do
    if curl -s -m 5 "$BASE/api/bookings" | grep -q "\"id\":$id,"; then seen=yes; break; fi
    sleep 3
  done
  if [ -n "$seen" ]; then ok "GET /api/bookings returns row $id again (api readiness recovered)"
  else bad "GET /api/bookings did not return row $id within 90 s — check: kubectl -n $NS get pods"; fi
fi

# ── 5. RECOVERY ───────────────────────────────────────────────────────────────
section "RECOVERY  (Deployment bookings-api keeps its declared replica count)"
want=$(k get deployment bookings-api -o jsonpath='{.spec.replicas}')
victim=$(k get pods -l app=bookings-api -o jsonpath='{.items[0].metadata.name}')
info "deleting pod $victim (declared replicas: $want) ..."
k delete pod "$victim" --wait=false >/dev/null
served=0; tried=0; ready=""
for i in $(seq 1 40); do
  tried=$((tried+1))
  [ "$(curl -s -o /dev/null -m 3 -w '%{http_code}' "$BASE/api/version")" = "200" ] && served=$((served+1))
  names=$(k get pods -l app=bookings-api --field-selector=status.phase=Running -o jsonpath='{.items[*].metadata.name}')
  ready=$(k get deployment bookings-api -o jsonpath='{.status.readyReplicas}')
  if [ "${ready:-0}" = "$want" ] && ! echo " $names " | grep -q " $victim "; then break; fi
  sleep 3
done
if [ "${ready:-0}" = "$want" ] && ! echo " $names " | grep -q " $victim "; then
  ok "the ReplicaSet replaced $victim; $ready/$want replicas ready ($names)"
else
  bad "bookings-api did not return to $want ready replicas in 120 s (ready=${ready:-0})"
fi
if [ "$served" -eq "$tried" ]; then ok "/api/version answered 200 on all $tried requests during the replacement"
else bad "/api/version failed $((tried-served)) of $tried requests during the replacement"; fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo
echo "walkthrough: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
