#!/usr/bin/env bash
#
# backup.sh — create a timestamped compressed backup of a folder.
#
# Author : Pranav Gupta (Roll 260160024)
# Course : BCA (AI & DS), K.R. Mangalam University
# Usage  : ./ShellScripts/backup.sh <source-folder>
# Output : ~/DeveloperPortfolio_Backups/backup_YYYY-MM-DD_HH-MM-SS.tar.gz
#          ~/DeveloperPortfolio_Backups/backup.log
# ---------------------------------------------------------------------------

set -uo pipefail

# 1. Require exactly one argument.
if [[ $# -lt 1 ]]; then
  echo "Usage: ./backup.sh <folder>"
  exit 1
fi

SOURCE="${1%/}"
BACKUP_DIR="$HOME/DeveloperPortfolio_Backups"
LOG_FILE="$BACKUP_DIR/backup.log"

# 2. The source must be an existing directory.
if [[ ! -d "$SOURCE" ]]; then
  echo "Error: folder does not exist: $SOURCE" >&2
  mkdir -p "$BACKUP_DIR"
  printf '%s | FAILED  | source=%s | reason=folder not found\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" "$SOURCE" >>"$LOG_FILE"
  exit 1
fi

# Resolve a Windows junction or symbolic link to its real directory so the
# archive contains the folder contents instead of only the link entry.
SOURCE="$(cd "$SOURCE" && pwd -P)"

# 3. Build the timestamped archive name required by the brief.
mkdir -p "$BACKUP_DIR"
TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
ARCHIVE_NAME="backup_${TIMESTAMP}.tar.gz"
ARCHIVE="$BACKUP_DIR/$ARCHIVE_NAME"
PARENT="$(dirname "$SOURCE")"
BASE="$(basename "$SOURCE")"

# 4. Create the archive. Keep the source folder name inside the archive.
if tar -czf "$ARCHIVE" -C "$PARENT" "$BASE" 2>/dev/null; then
  SIZE="$(du -h "$ARCHIVE" | awk '{print $1}')"

  echo "Backup completed successfully."
  echo "Archive : $ARCHIVE_NAME"
  echo "Location: ~/DeveloperPortfolio_Backups"
  echo "Size    : $SIZE"
  echo "Log     : ~/DeveloperPortfolio_Backups/backup.log"

  # 5. Append one log line with timestamp and result.
  printf '%s | SUCCESS | source=%s | archive=%s | size=%s\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" "$SOURCE" "$ARCHIVE_NAME" "$SIZE" >>"$LOG_FILE"
else
  echo "Error: backup failed for $SOURCE" >&2
  rm -f "$ARCHIVE"
  printf '%s | FAILED  | source=%s | reason=tar error\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" "$SOURCE" >>"$LOG_FILE"
  exit 1
fi
