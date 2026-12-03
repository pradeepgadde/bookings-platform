# scripts/capstone-walkthrough.ps1 - PowerShell twin of capstone-walkthrough.sh (Lab 20).
# Exercises ROUTING | CONFIGURATION | SECRETS | PERSISTENCE | RECOVERY; prints PASS/FAIL per check.
#   .\scripts\capstone-walkthrough.ps1                          # ingress at http://localhost
#   .\scripts\capstone-walkthrough.ps1 -Base http://localhost -Ns default | Tee-Object evidence\walkthrough.log
# Needs kubectl on PATH (Docker Desktop installs it). Deletes bookings-db-0 and one api pod on purpose.
param([string]$Base = "http://localhost", [string]$Ns = "default")

$script:pass = 0; $script:fail = 0
function Ok($m)      { "  PASS  $m"; $script:pass++ }
function Bad($m)     { "  FAIL  $m"; $script:fail++ }
function Info($m)    { "        $m" }
function Section($m) { ""; "== $m ==" }
function K           { kubectl -n $Ns @args }
function Get-Json($path) {
  try { Invoke-RestMethod -Uri "$Base$path" -TimeoutSec 5 } catch { $null }
}

"Bookings Platform walkthrough - base URL $Base, namespace $Ns"
"kubectl context: $(kubectl config current-context)"

# 1. ROUTING
Section "ROUTING  (app-ingress: / -> web:80, /api -> api:3000)"
try { $page = (Invoke-WebRequest -Uri "$Base/" -UseBasicParsing -TimeoutSec 5).Content } catch { $page = "" }
if ($page -match '<title>Bookings Platform</title>') { Ok "/ is served by the web tier (index.html)" }
else { Bad "/ did not return the Bookings Platform page - check: kubectl -n $Ns get ingress app-ingress" }
$ver = Get-Json "/api/version"
if ($ver -and $ver.service -eq "bookings-api") {
  Ok "/api/version is served by the api tier"
  Info "version=$($ver.version)  host=$($ver.host)  uid=$($ver.uid)"
} else { Bad "/api/version did not answer with service bookings-api" }
$hosts = 1..8 | ForEach-Object { (Get-Json "/api/version").host } | Sort-Object -Unique
Info "pods that answered 8 requests: $($hosts -join ' ') (the Service spreads requests across ready pods)"

# 2. CONFIGURATION
Section "CONFIGURATION  (ConfigMap app-config -> environment of every api pod)"
$cfg = Get-Json "/api/config"
$wantLevel = K get configmap app-config -o jsonpath='{.data.LOG_LEVEL}'
$wantTtl   = K get configmap app-config -o jsonpath='{.data.CACHE_TTL}'
Info "app-config: LOG_LEVEL=$wantLevel CACHE_TTL=$wantTtl   /api/config: logLevel=$($cfg.logLevel) cacheTtl=$($cfg.cacheTtl)"
if ($cfg -and $wantLevel -eq $cfg.logLevel -and "$wantTtl" -eq "$($cfg.cacheTtl)") {
  Ok "running settings match the ConfigMap (dbHost=$($cfg.dbHost), redisHost=$($cfg.redisHost))"
} else { Bad "running settings do not match app-config - was the ConfigMap changed without a rollout?" }

# 3. SECRETS
Section "SECRETS  (Secret app-secrets -> DB_PASSWORD; only its source is ever shown)"
$src = "$($cfg.dbPasswordSource)"
if ($src -like "env:*" -or $src -like "file:*") { Ok "dbPasswordSource=$src (the API found the password)" }
else { Bad "dbPasswordSource=$src - the api pods received no database password" }
$b64 = K get secret app-secrets -o jsonpath='{.data.DB_PASSWORD}'
$pw = if ($b64) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64)) } else { "" }
$bodies = ((Get-Json "/api/config") | ConvertTo-Json) + ((Get-Json "/api/version") | ConvertTo-Json)
if ($pw -and -not $bodies.Contains($pw)) { Ok "the password value appears in no API response" }
else { Bad "could not read app-secrets, or the password value leaked into an API response" }
Remove-Variable pw

# 4. PERSISTENCE
Section "PERSISTENCE  (StatefulSet bookings-db, claim db-pvc)"
$guest = "Walkthrough $(Get-Date -Format HHmmss)"
$body = @{ guest_name = $guest; room = "777"; nights = 1 } | ConvertTo-Json
try { $row = Invoke-RestMethod -Method Post -Uri "$Base/api/bookings" -ContentType "application/json" -Body $body -TimeoutSec 10 }
catch { $row = $null }
if (-not $row) { Bad "POST /api/bookings failed - skipping the persistence checks" }
else {
  $id = $row.id
  Info "created booking id=$id guest=""$guest"""
  $oldUid = K get pod bookings-db-0 -o jsonpath='{.metadata.uid}'
  Info "deleting pod bookings-db-0 (uid $oldUid) ..."
  K delete pod bookings-db-0 --wait=true | Out-Null
  $newUid = ""
  foreach ($i in 1..60) {
    $newUid = K get pod bookings-db-0 -o jsonpath='{.metadata.uid}' 2>$null
    if ($newUid -and $newUid -ne $oldUid) { break }
    Start-Sleep -Seconds 2
  }
  K wait --for=condition=Ready pod/bookings-db-0 --timeout=180s | Out-Null
  Info "new bookings-db-0 uid $newUid"
  $count = (K exec bookings-db-0 -- psql -U bookings -d bookings -tAc "SELECT count(*) FROM bookings WHERE id=$id AND guest_name='$guest'" 2>$null)
  if ("$count".Trim() -eq "1") { Ok "row $id is still in PostgreSQL after the pod was replaced" }
  else { Bad "row $id not found in the new bookings-db-0 (psql returned '$count') - is db-pvc Bound?" }
  $seen = $false
  foreach ($i in 1..30) {
    $list = Get-Json "/api/bookings"
    if ($list | Where-Object { $_.id -eq $id }) { $seen = $true; break }
    Start-Sleep -Seconds 3
  }
  if ($seen) { Ok "GET /api/bookings returns row $id again (api readiness recovered)" }
  else { Bad "GET /api/bookings did not return row $id within 90 s - check: kubectl -n $Ns get pods" }
}

# 5. RECOVERY
Section "RECOVERY  (Deployment bookings-api keeps its declared replica count)"
$want = K get deployment bookings-api -o jsonpath='{.spec.replicas}'
$victim = K get pods -l app=bookings-api -o jsonpath='{.items[0].metadata.name}'
Info "deleting pod $victim (declared replicas: $want) ..."
K delete pod $victim --wait=false | Out-Null
$served = 0; $tried = 0; $done = $false
foreach ($i in 1..40) {
  $tried++
  try { if ((Invoke-WebRequest -Uri "$Base/api/version" -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200) { $served++ } } catch { }
  $names = (K get pods -l app=bookings-api --field-selector=status.phase=Running -o jsonpath='{.items[*].metadata.name}') -split ' '
  $ready = K get deployment bookings-api -o jsonpath='{.status.readyReplicas}'
  if ("$ready" -eq "$want" -and ($names -notcontains $victim)) { $done = $true; break }
  Start-Sleep -Seconds 3
}
if ($done) { Ok "the ReplicaSet replaced $victim; $ready/$want replicas ready ($($names -join ' '))" }
else { Bad "bookings-api did not return to $want ready replicas in 120 s (ready=$ready)" }
if ($served -eq $tried) { Ok "/api/version answered 200 on all $tried requests during the replacement" }
else { Bad "/api/version failed $($tried - $served) of $tried requests during the replacement" }

""
"walkthrough: $($script:pass) passed, $($script:fail) failed"
if ($script:fail -gt 0) { exit 1 }
