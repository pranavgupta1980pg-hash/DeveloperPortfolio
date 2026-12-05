#!/usr/bin/env bash
#
# backup_home.sh - timestamped, checksummed, rotating backup of a directory.
#
# Usage:
#   ./backup_home.sh -s ~/Documents -d ~/backups -k 5
#   ./backup_home.sh -s ./sample_data -d ./sample_output/backups -n
#
# Exit codes: 0 success, 1 runtime error, 2 usage error.
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

usage() {
  cat <<'EOF'
backup_home.sh - create a timestamped tar.gz backup and rotate old copies

Usage:
  ./backup_home.sh [options]

Options:
  -s, --source DIR     Directory to back up      (default: $HOME/Documents)
  -d, --dest DIR       Where archives are stored (default: $HOME/backups)
  -k, --keep N         Keep the newest N archives (default: 5)
  -n, --dry-run        Show what would happen, change nothing
  -h, --help           Show this help and exit

Behaviour:
  * Archive name: backup_<folder>_<YYYYmmdd_HHMMSS>.tar.gz
  * A SHA-256 checksum is written next to each archive.
  * .git, node_modules, .venv, __pycache__, *.tmp and *.log are excluded.
  * Rotation runs after a successful archive, never before.

Examples:
  ./backup_home.sh -s "$HOME/Documents" -d "$HOME/backups" -k 7
  ./backup_home.sh -s ./sample_data -d ./sample_output/backups --dry-run
EOF
}

SRC="${HOME}/Documents"
DEST="${HOME}/backups"
KEEP=5
DRY_RUN=0
EXCLUDES=(".git" "node_modules" ".venv" "__pycache__" "*.tmp" "*.log")

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--source) [[ $# -ge 2 ]] || die "option $1 needs a directory"; SRC="$2"; shift 2 ;;
    -d|--dest)   [[ $# -ge 2 ]] || die "option $1 needs a directory"; DEST="$2"; shift 2 ;;
    -k|--keep)   [[ $# -ge 2 ]] || die "option $1 needs a number"; KEEP="$2"; shift 2 ;;
    -n|--dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

[[ "$KEEP" =~ ^[0-9]+$ ]] || die "--keep must be a whole number, got: $KEEP"
[[ "$KEEP" -ge 1 ]] || die "--keep must be at least 1"

SRC="${SRC%/}"
[[ -d "$SRC" ]] || die "source directory does not exist: $SRC"

BASE="$(basename "$SRC")"
PARENT="$(dirname "$SRC")"
STAMP="$(stamp_compact)"
ARCHIVE_NAME="backup_${BASE}_${STAMP}.tar.gz"
ARCHIVE="$DEST/$ARCHIVE_NAME"

FILE_COUNT="$(find "$SRC" -type f 2>/dev/null | wc -l | tr -d ' ')"
SRC_SIZE="$(human_size "$SRC")"

log_info "Source      : $SRC ($FILE_COUNT files, $SRC_SIZE)"
log_info "Destination : $DEST"
log_info "Archive     : $ARCHIVE_NAME"
log_info "Keep newest : $KEEP archive(s)"

if [[ "$DRY_RUN" -eq 1 ]]; then
  log_warn "Dry run - nothing will be written."
  printf 'Would run:\n  tar -czf %q -C %q %q' "$ARCHIVE" "$PARENT" "$BASE"
  for pattern in "${EXCLUDES[@]}"; do printf ' --exclude=%q' "$BASE/$pattern"; done
  printf '\n'
  exit 0
fi

mkdir -p "$DEST"
[[ -w "$DEST" ]] || die "destination is not writable: $DEST"

TAR_ARGS=(--exclude="${BASE}/.git" --exclude="${BASE}/node_modules"
          --exclude="${BASE}/.venv" --exclude="${BASE}/__pycache__"
          --exclude="${BASE}/*.tmp" --exclude="${BASE}/*.log")

cleanup_on_error() {
  log_error "Backup failed; removing partial archive."
  rm -f "$ARCHIVE" "$ARCHIVE.sha256"
}
trap cleanup_on_error ERR

log_info "Creating archive..."
tar -czf "$ARCHIVE" -C "$PARENT" "${TAR_ARGS[@]}" "$BASE"

# Checksum: sha256sum on Linux/Git Bash, shasum on macOS.
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$DEST" && sha256sum "$ARCHIVE_NAME" >"$ARCHIVE_NAME.sha256")
elif command -v shasum >/dev/null 2>&1; then
  (cd "$DEST" && shasum -a 256 "$ARCHIVE_NAME" >"$ARCHIVE_NAME.sha256")
else
  log_warn "No SHA-256 tool found; skipping checksum."
fi

log_ok "Archive created: $ARCHIVE ($(human_size "$ARCHIVE"))"
[[ -f "$ARCHIVE.sha256" ]] && log_ok "Checksum: $(cut -d' ' -f1 "$ARCHIVE.sha256")"

# ---------------------------------------------------------------------------
# Rotation: newest KEEP archives survive.
# ---------------------------------------------------------------------------
shopt -s nullglob
archives=("$DEST"/backup_"$BASE"_*.tar.gz)
shopt -u nullglob

if (( ${#archives[@]} > KEEP )); then
  # Sort newest first, drop the first KEEP, delete the rest.
  mapfile -t doomed < <(ls -1t "${archives[@]}" | tail -n +$((KEEP + 1)))
  for old in "${doomed[@]}"; do
    rm -f "$old" "$old.sha256"
    log_info "Rotated out: $(basename "$old")"
  done
else
  log_info "Rotation: nothing to remove (${#archives[@]} of $KEEP kept)."
fi

log_ok "Backup finished at $(timestamp)"
