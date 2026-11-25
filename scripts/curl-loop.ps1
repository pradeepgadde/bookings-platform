# scripts/curl-loop.ps1 -Url URL -Seconds N — PowerShell twin of curl-loop.sh
param([string]$Url = "http://localhost:3000/api/version", [int]$Seconds = 60)
$end = (Get-Date).AddSeconds($Seconds); $ok = 0; $fail = 0
while ((Get-Date) -lt $end) {
  try { $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 2
        if ($r.StatusCode -eq 200) { $ok++ } else { $fail++; "  dropped: HTTP $($r.StatusCode)" } }
  catch { $fail++; "  dropped: $($_.Exception.Message)" }
  Start-Sleep -Milliseconds 500
}
"requests ok=$ok failed=$fail"
