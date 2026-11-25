#!/usr/bin/env bash
# scripts/curl-loop.sh URL [SECONDS] — request URL twice a second, print status codes,
# and count failures. Used for rolling updates (Lab 7) and load generation (Lab 16, 20).
URL="${1:-http://localhost:3000/api/version}"
DURATION="${2:-60}"
end=$(( $(date +%s) + DURATION ))
ok=0; fail=0
while [ "$(date +%s)" -lt "$end" ]; do
  code=$(curl -s -o /dev/null -m 2 -w '%{http_code}' "$URL")
  if [ "$code" = "200" ]; then ok=$((ok+1)); else fail=$((fail+1)); echo "  dropped: HTTP $code"; fi
  sleep 0.5
done
echo "requests ok=$ok failed=$fail"
