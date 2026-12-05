#!/usr/bin/env bash
#
# health_check.sh - check HTTP endpoints plus local disk/memory thresholds.
#
# Usage:
#   ./health_check.sh
#   ./health_check.sh --no-network -o reports/health.txt
#
# Exit codes: 0 all OK, 1 warning, 2 critical, 3 usage error.
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

usage() {
  cat <<'EOF'
health_check.sh - HTTP and local resource health check

Usage:
  ./health_check.sh [options]

Options:
  -u, --url URL        Add an endpoint to check (repeatable)
  -t, --timeout SEC    Per-request timeout          (default: 10)
  -w, --warn-ms MS     Slow-response warning limit  (default: 4000)
  -r, --retries N      Curl retries per endpoint    (default: 2)
      --no-network     Skip HTTP checks, local only
  -o, --output FILE    Also write the report to FILE
  -h, --help           Show this help and exit

Default endpoints:
  https://api.github.com
  https://github.com
  https://raw.githubusercontent.com

Exit codes:
  0  everything OK
  1  at least one warning (slow response, 4xx, disk/memory >= 85%)
  2  at least one critical failure (5xx, no connection, disk/memory >= 95%)
EOF
}

ENDPOINTS=()
TIMEOUT=10
WARN_MS=4000
RETRIES=2
NETWORK=1
OUT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u|--url)       [[ $# -ge 2 ]] || die "option $1 needs a URL"; ENDPOINTS+=("$2"); shift 2 ;;
    -t|--timeout)   [[ $# -ge 2 ]] || die "option $1 needs seconds"; TIMEOUT="$2"; shift 2 ;;
    -w|--warn-ms)   [[ $# -ge 2 ]] || die "option $1 needs milliseconds"; WARN_MS="$2"; shift 2 ;;
    -r|--retries)   [[ $# -ge 2 ]] || die "option $1 needs a number"; RETRIES="$2"; shift 2 ;;
    --no-network)   NETWORK=0; shift ;;
    -o|--output)    [[ $# -ge 2 ]] || die "option $1 needs a file"; OUT="$2"; shift 2 ;;
    -h|--help)      usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

if [[ ${#ENDPOINTS[@]} -eq 0 ]]; then
  ENDPOINTS=("https://api.github.com" "https://github.com" "https://raw.githubusercontent.com")
fi

[[ "$TIMEOUT" =~ ^[0-9]+$ ]] || die "--timeout must be a whole number"
[[ "$WARN_MS" =~ ^[0-9]+$ ]] || die "--warn-ms must be a whole number"
[[ "$RETRIES" =~ ^[0-9]+$ ]] || die "--retries must be a whole number"

WARNINGS=0
CRITICALS=0

TMP="$(mktemp "${TMPDIR:-/tmp}/health_check.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

{
  printf '=%.0s' {1..70}; printf '\n HEALTH CHECK - %s\n' "$(timestamp)"; printf '=%.0s' {1..70}; printf '\n'
  printf '%-46s %-8s %-9s %s\n' "TARGET" "STATUS" "TIME" "HTTP"
  printf '%-46s %-8s %-9s %s\n' "----------------------------------------------" "------" "--------" "----"

  # -------------------------------------------------------------------------
  # Local resource checks (always run).
  # -------------------------------------------------------------------------
  DISK_PCT="$(df -Pk / 2>/dev/null | awk 'NR==2 {
    for (i = 1; i <= NF; i++) if ($i ~ /%$/) {gsub("%", "", $i); print $i}
  }')"
  if [[ -n "$DISK_PCT" ]]; then
    if (( DISK_PCT >= 95 )); then
      STATUS="CRIT"; CRITICALS=$((CRITICALS + 1))
    elif (( DISK_PCT >= 85 )); then
      STATUS="WARN"; WARNINGS=$((WARNINGS + 1))
    else
      STATUS="OK"
    fi
    printf '%-46s %-8s %-9s %s\n' "disk usage (/)" "$STATUS" "${DISK_PCT}%" "-"
  fi

  MEM_TOTAL="$(proc_value /proc/meminfo MemTotal)"
  MEM_FREE="$(proc_value /proc/meminfo MemFree)"
  if [[ -n "$MEM_TOTAL" && -n "$MEM_FREE" && "$MEM_TOTAL" -gt 0 ]]; then
    MEM_PCT="$(awk -v t="$MEM_TOTAL" -v f="$MEM_FREE" 'BEGIN {printf "%d", (t-f)*100/t}')"
    if (( MEM_PCT >= 95 )); then
      STATUS="CRIT"; CRITICALS=$((CRITICALS + 1))
    elif (( MEM_PCT >= 85 )); then
      STATUS="WARN"; WARNINGS=$((WARNINGS + 1))
    else
      STATUS="OK"
    fi
    printf '%-46s %-8s %-9s %s\n' "memory usage" "$STATUS" "${MEM_PCT}%" "-"
  fi

  # -------------------------------------------------------------------------
  # HTTP checks.
  # -------------------------------------------------------------------------
  if [[ "$NETWORK" -eq 1 ]]; then
    require_cmd curl
    for url in "${ENDPOINTS[@]}"; do
      result="$(curl -sS -L -o /dev/null \
        --max-time "$TIMEOUT" --retry "$RETRIES" --retry-delay 1 \
        -w '%{http_code} %{time_total}' "$url" 2>/dev/null)" || result="000 0"

      code="${result%% *}"
      seconds="${result##* }"
      ms="$(awk -v s="$seconds" 'BEGIN {printf "%d", s * 1000}')"

      if [[ "$code" == "000" ]]; then
        STATUS="CRIT"; CRITICALS=$((CRITICALS + 1))
      elif [[ "$code" =~ ^5 ]]; then
        STATUS="CRIT"; CRITICALS=$((CRITICALS + 1))
      elif [[ "$code" =~ ^4 ]]; then
        STATUS="WARN"; WARNINGS=$((WARNINGS + 1))
      elif (( ms > WARN_MS )); then
        STATUS="WARN"; WARNINGS=$((WARNINGS + 1))
      else
        STATUS="OK"
      fi

      printf '%-46s %-8s %-9s %s\n' "$url" "$STATUS" "${ms}ms" "$code"
    done
  else
    printf '%-46s %-8s %-9s %s\n' "HTTP checks" "SKIP" "-" "--no-network"
  fi

  printf '=%.0s' {1..70}; printf '\n'
  printf 'SUMMARY: %s warning(s), %s critical(s)\n' "$WARNINGS" "$CRITICALS"

  if (( CRITICALS > 0 )); then
    printf 'RESULT: CRITICAL\n'
  elif (( WARNINGS > 0 )); then
    printf 'RESULT: WARNING\n'
  else
    printf 'RESULT: OK\n'
  fi
} >"$TMP"

cat "$TMP"
if [[ -n "$OUT" ]]; then
  mkdir -p "$(dirname "$OUT")"
  cp "$TMP" "$OUT"
  log_ok "Report also written to $OUT"
fi

if (( CRITICALS > 0 )); then exit 2; fi
if (( WARNINGS > 0 )); then exit 1; fi
exit 0
