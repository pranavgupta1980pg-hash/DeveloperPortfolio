#!/usr/bin/env bash
#
# run_all.sh - execute every script against the bundled sample data.
#
# This is the one command a reviewer needs in order to reproduce the Q2
# evidence. It writes everything to sample_output/ so the repository stays
# clean and the committed evidence can be compared with a fresh run.
#
# Usage:
#   ./run_all.sh                 # includes HTTP checks
#   ./run_all.sh --skip-network  # local checks only
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

SKIP_NETWORK=0
for arg in "$@"; do
  case "$arg" in
    --skip-network) SKIP_NETWORK=1 ;;
    -h|--help)
      echo "Usage: ./run_all.sh [--skip-network]"
      exit 0 ;;
    *) die "unknown option: $arg" ;;
  esac
done

OUT="$SCRIPT_DIR/sample_output"
mkdir -p "$OUT/backups" "$OUT/logs" "$OUT/reports"

# Create three deliberately old log files so log_cleanup has real work to do.
for i in 1 2 3; do
  printf '2026-11-01 03:00:00 INFO  demo log %s\n' "$i" >"$OUT/logs/app_${i}.log"
  touch -t 202611010300 "$OUT/logs/app_${i}.log"
done

STATUS=0

banner() {
  printf '\n%s>>> %s%s\n' "$C_BOLD" "$1" "$C_RESET"
}

banner "1/5  system_info.sh"
"$SCRIPT_DIR/system_info.sh" -o "$OUT/reports/system_report.md"

banner "2/5  backup_home.sh"
"$SCRIPT_DIR/backup_home.sh" \
  -s "$SCRIPT_DIR/sample_data" \
  -d "$OUT/backups" \
  -k 3

banner "3/5  log_analyzer.sh"
"$SCRIPT_DIR/log_analyzer.sh" \
  -f "$SCRIPT_DIR/sample_data/access.log" \
  -n 5 \
  -t 50 \
  -o "$OUT/reports/log_report.txt" || STATUS=$?

banner "4/5  log_cleanup.sh (dry run)"
"$SCRIPT_DIR/log_cleanup.sh" -d "$OUT/logs" -a 7 || STATUS=$?

banner "5/5  health_check.sh"
if [[ "$SKIP_NETWORK" -eq 1 ]]; then
  "$SCRIPT_DIR/health_check.sh" --no-network -o "$OUT/reports/health_report.txt" || STATUS=$?
else
  "$SCRIPT_DIR/health_check.sh" -o "$OUT/reports/health_report.txt" || STATUS=$?
fi

banner "DONE"
log_info "Output directory: $OUT"
find "$OUT" -type f | sort | sed 's/^/  /'

# Exit 1 from health_check means "warning", not "broken". Only a critical
# result (2) or an analyzer failure should fail the whole run.
if [[ "$STATUS" -eq 1 ]]; then
  log_warn "Completed with warnings (exit 1). See sample_output/reports/."
  STATUS=0
fi
log_ok "All scripts finished (worst exit status: $STATUS)"
exit "$STATUS"
