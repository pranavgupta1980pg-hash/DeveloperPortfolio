#!/usr/bin/env bash
#
# log_analyzer.sh - summarise an Apache/Nginx combined access log.
#
# Usage:
#   ./log_analyzer.sh -f sample_data/access.log -n 5
#   ./log_analyzer.sh -f access.log -t 10 --json
#
# Exit codes: 0 OK, 1 error-rate threshold exceeded, 2 usage error, 3 bad input.
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

usage() {
  cat <<'EOF'
log_analyzer.sh - turn an access log into a readable report

Usage:
  ./log_analyzer.sh [options]

Options:
  -f, --file FILE      Access log to analyse   (default: sample_data/access.log)
  -n, --top N          Show the top N entries  (default: 5)
  -t, --threshold PCT  Fail if error rate > PCT (default: 50)
  -o, --output FILE    Also write the report to FILE
      --json           Print a JSON summary instead
  -h, --help           Show this help and exit

Expected format (Apache/Nginx "combined"):
  IP - - [dd/Mon/yyyy:HH:MM:SS +0000] "METHOD /path HTTP/1.1" status bytes ...

Exit codes:
  0  analysis completed, error rate within threshold
  1  analysis completed, error rate above threshold
  2  usage error
  3  file missing, empty, or not an access log
EOF
}

FILE="$SCRIPT_DIR/sample_data/access.log"
TOP=5
THRESHOLD=50
OUT=""
JSON=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--file)      [[ $# -ge 2 ]] || die "option $1 needs a file"; FILE="$2"; shift 2 ;;
    -n|--top)       [[ $# -ge 2 ]] || die "option $1 needs a number"; TOP="$2"; shift 2 ;;
    -t|--threshold) [[ $# -ge 2 ]] || die "option $1 needs a number"; THRESHOLD="$2"; shift 2 ;;
    -o|--output)    [[ $# -ge 2 ]] || die "option $1 needs a file"; OUT="$2"; shift 2 ;;
    --json)         JSON=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

[[ "$TOP" =~ ^[0-9]+$ && "$TOP" -ge 1 ]] || die "--top must be a positive number"
[[ "$THRESHOLD" =~ ^[0-9]+([.][0-9]+)?$ ]] || die "--threshold must be a number"

# ---------------------------------------------------------------------------
# Validate the input before doing any work.
# ---------------------------------------------------------------------------
[[ -f "$FILE" ]] || { log_error "file not found: $FILE"; exit 3; }
[[ -s "$FILE" ]] || { log_error "file is empty: $FILE"; exit 3; }
grep -q 'HTTP/' "$FILE" || { log_error "not an access log (no HTTP/ token): $FILE"; exit 3; }

TOTAL="$(wc -l <"$FILE" | tr -d ' ')"
UNIQUE_IPS="$(awk '{ips[$1]=1} END {print length(ips)+0}' "$FILE")"
TIME_RANGE="$(awk 'NR==1 {first=$4} {last=$4} END {
  gsub(/^\[/, "", first); gsub(/^\[/, "", last);
  print first "  ->  " last
}' "$FILE")"

read -r C2 C3 C4 C5 COTHER < <(awk '
  $9 ~ /^2/ {a++; next}
  $9 ~ /^3/ {b++; next}
  $9 ~ /^4/ {c++; next}
  $9 ~ /^5/ {d++; next}
  {e++}
  END {printf "%d %d %d %d %d\n", a+0, b+0, c+0, d+0, e+0}
' "$FILE")

ERRORS=$((C4 + C5 + COTHER))
ERROR_RATE="$(awk -v e="$ERRORS" -v t="$TOTAL" 'BEGIN {printf "%.2f", (t ? e*100/t : 0)}')"
TOTAL_BYTES="$(awk '$10 ~ /^[0-9]+$/ {s+=$10} END {printf "%d", s+0}' "$FILE")"
TOTAL_MB="$(awk -v b="$TOTAL_BYTES" 'BEGIN {printf "%.1f", b/1048576}')"

# ---------------------------------------------------------------------------
# Render the report to a temporary file so it can go to stdout and a file.
# ---------------------------------------------------------------------------
TMP="$(mktemp "${TMPDIR:-/tmp}/log_analyzer.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

if [[ "$JSON" -eq 1 ]]; then
  cat >"$TMP" <<EOF
{
  "file": "$(printf '%s' "$FILE" | sed 's/\\/\\\\/g; s/"/\\"/g')",
  "requests": $TOTAL,
  "unique_ips": $UNIQUE_IPS,
  "status_classes": { "2xx": $C2, "3xx": $C3, "4xx": $C4, "5xx": $C5, "other": $COTHER },
  "error_requests": $ERRORS,
  "error_rate_percent": $ERROR_RATE,
  "bytes_served": $TOTAL_BYTES,
  "megabytes_served": $TOTAL_MB,
  "top_n": $TOP
}
EOF
else
  {
    printf '=%.0s' {1..64}; printf '\n ACCESS LOG ANALYSIS\n'; printf '=%.0s' {1..64}; printf '\n'
    printf 'File        : %s\n' "$FILE"
    printf 'Requests    : %s\n' "$TOTAL"
    printf 'Unique IPs  : %s\n' "$UNIQUE_IPS"
    printf 'Time range  : %s\n' "$TIME_RANGE"
    printf 'Data served : %s MB (%s bytes)\n' "$TOTAL_MB" "$TOTAL_BYTES"
    printf '\n'

    printf 'TOP %s CLIENT IPs\n' "$TOP"
    printf '  %-8s %s\n' "COUNT" "IP"
    awk '{print $1}' "$FILE" | sort | uniq -c | sort -k1,1nr | head -n "$TOP" |
      while read -r count ip; do printf '  %-8s %s\n' "$count" "$ip"; done || true
    printf '\n'

    printf 'STATUS CODES\n'
    printf '  %-8s %-8s %s\n' "CLASS" "COUNT" "SHARE"
    awk -v t="$TOTAL" '{
      cls = substr($9,1,1) "xx";
      c[cls]++;
    } END {
      for (k in c) printf "  %-8s %-8s %.1f%%\n", k, c[k], (t ? c[k]*100/t : 0);
    }' "$FILE" | sort
    printf '\n'

    printf 'ERRORS\n'
    printf '  4xx: %-6s 5xx: %-6s other: %-6s\n' "$C4" "$C5" "$COTHER"
    printf '  Error rate: %s%% (%s of %s requests)\n' "$ERROR_RATE" "$ERRORS" "$TOTAL"
    printf '\n'

    printf 'TOP %s REQUESTED PATHS\n' "$TOP"
    printf '  %-8s %s\n' "COUNT" "PATH"
    awk -F'"' 'NF >= 3 {split($2, a, " "); if (a[2] != "") print a[2]}' "$FILE" |
      sort | uniq -c | sort -k1,1nr | head -n "$TOP" |
      while read -r count path; do printf '  %-8s %s\n' "$count" "$path"; done || true
    printf '\n'

    printf 'REQUESTS BY HOUR (UTC)\n'
    awk -F'[][]' '{
      split($2, p, ":");
      if (p[2] != "") h[p[2]]++;
    } END {
      for (k in h) printf "%s %d\n", k, h[k];
    }' "$FILE" | sort |
      while read -r hour count; do
        bar="$(printf '%*s' "$count" '' | tr ' ' '#')"
        printf '  %s:00  %-50s %s\n' "$hour" "$bar" "$count"
      done
    printf '=%.0s' {1..64}; printf '\n'

    if awk -v r="$ERROR_RATE" -v t="$THRESHOLD" 'BEGIN {exit !(r > t)}'; then
      printf 'RESULT: FAIL - error rate %s%% exceeds threshold %s%%\n' "$ERROR_RATE" "$THRESHOLD"
    else
      printf 'RESULT: OK - error rate %s%% is within threshold %s%%\n' "$ERROR_RATE" "$THRESHOLD"
    fi
  } >"$TMP"
fi

cat "$TMP"
if [[ -n "$OUT" ]]; then
  mkdir -p "$(dirname "$OUT")"
  cp "$TMP" "$OUT"
  log_ok "Report also written to $OUT"
fi

if awk -v r="$ERROR_RATE" -v t="$THRESHOLD" 'BEGIN {exit !(r > t)}'; then
  exit 1
fi
exit 0
