#!/usr/bin/env bash
#
# log_cleanup.sh - delete old log files safely, with a dry run by default.
#
# Usage:
#   ./log_cleanup.sh -d ./logs -a 7            # preview only
#   ./log_cleanup.sh -d ./logs -a 7 --yes      # actually delete
#
# Exit codes: 0 success, 1 runtime error, 2 usage error.
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

usage() {
  cat <<'EOF'
log_cleanup.sh - remove old log files from a directory

Usage:
  ./log_cleanup.sh [options]

Options:
  -d, --dir DIR        Directory to scan          (default: ./logs)
  -a, --age DAYS       Older than DAYS days        (default: 7)
  -p, --pattern GLOB   File pattern to match       (default: *.log)
  -y, --yes            Delete for real (without this it is a dry run)
  -h, --help           Show this help and exit

Safety:
  * Dry run is the default; --yes is required to delete anything.
  * Only regular files matching the pattern and older than the age are touched.
  * Each deleted path is printed as it happens.

Examples:
  ./log_cleanup.sh -d ./logs -a 30
  ./log_cleanup.sh -d ./logs -a 30 --yes
  ./log_cleanup.sh -d ./logs -a 14 -p '*.log.gz' --yes
EOF
}

TARGET_DIR="./logs"
DAYS=7
PATTERN="*.log"
DELETE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -d|--dir)     [[ $# -ge 2 ]] || die "option $1 needs a directory"; TARGET_DIR="$2"; shift 2 ;;
    -a|--age)     [[ $# -ge 2 ]] || die "option $1 needs a number"; DAYS="$2"; shift 2 ;;
    -p|--pattern) [[ $# -ge 2 ]] || die "option $1 needs a pattern"; PATTERN="$2"; shift 2 ;;
    -y|--yes)     DELETE=1; shift ;;
    -h|--help)    usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

[[ "$DAYS" =~ ^[0-9]+$ ]] || die "--age must be a whole number, got: $DAYS"
[[ -d "$TARGET_DIR" ]] || die "directory not found: $TARGET_DIR"

log_info "Scanning : $TARGET_DIR"
log_info "Pattern  : $PATTERN"
log_info "Older than: $DAYS day(s)"

# Collect matches into an array so we can count and size them before deleting.
shopt -s nullglob
matches=("$TARGET_DIR"/$PATTERN)
shopt -u nullglob

# find applies the age test; the glob list above is only a quick existence hint.
mapfile -t old_files < <(find "$TARGET_DIR" -type f -name "$PATTERN" -mtime +"$DAYS" 2>/dev/null | sort)

if [[ ${#old_files[@]} -eq 0 ]]; then
  log_ok "Nothing to clean up; 0 files older than $DAYS day(s)."
  if [[ ${#matches[@]} -gt 0 ]]; then
    log_info "${#matches[@]} matching file(s) exist but are newer than the cutoff."
  fi
  exit 0
fi

TOTAL_KB=0
for file in "${old_files[@]}"; do
  size_kb="$(du -k "$file" 2>/dev/null | awk '{print $1}')"
  TOTAL_KB=$((TOTAL_KB + ${size_kb:-0}))
done

log_warn "Found ${#old_files[@]} file(s), $((TOTAL_KB / 1024)) MB total:"
for file in "${old_files[@]}"; do
  printf '  %s\n' "$file"
done

if [[ "$DELETE" -ne 1 ]]; then
  log_warn "DRY RUN - no files deleted. Re-run with --yes to delete."
  exit 0
fi

DELETED=0
for file in "${old_files[@]}"; do
  rm -f -- "$file"
  printf '  deleted: %s\n' "$file"
  DELETED=$((DELETED + 1))
done

log_ok "Cleanup complete: $DELETED file(s) deleted, $((TOTAL_KB / 1024)) MB reclaimed."
