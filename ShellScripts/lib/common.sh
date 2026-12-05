#!/usr/bin/env bash
#
# common.sh - shared helpers for the DeveloperPortfolio shell toolkit.
#
# This file is meant to be sourced, not executed:
#
#   source "$(dirname "$0")/lib/common.sh"
#
# It provides coloured logging, command checks and small utilities so the
# individual scripts stay focused on their actual job.
# ---------------------------------------------------------------------------

# Colour only when stdout is a terminal. Redirected output stays clean.
if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'
  C_RED=$'\033[0;31m'
  C_GREEN=$'\033[0;32m'
  C_YELLOW=$'\033[0;33m'
  C_BLUE=$'\033[0;34m'
  C_BOLD=$'\033[1m'
else
  C_RESET=""
  C_RED=""
  C_GREEN=""
  C_YELLOW=""
  C_BLUE=""
  C_BOLD=""
fi

# Log to stderr so a script's data output on stdout can be piped safely.
log_info()  { printf '%s[INFO]%s  %s\n' "$C_BLUE"   "$C_RESET" "$*" >&2; }
log_ok()    { printf '%s[ OK ]%s  %s\n' "$C_GREEN"  "$C_RESET" "$*" >&2; }
log_warn()  { printf '%s[WARN]%s  %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
log_error() { printf '%s[FAIL]%s  %s\n' "$C_RED"    "$C_RESET" "$*" >&2; }

# Print an error and exit with a controlled status.
die() {
  log_error "$*"
  exit 1
}

# Fail early with a readable message if a dependency is missing.
require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

# Timestamps used in filenames and report headers.
timestamp()     { date '+%Y-%m-%d %H:%M:%S'; }
stamp_compact() { date '+%Y%m%d_%H%M%S'; }

# Portable true/false parsing for flags.
is_true() {
  case "${1,,}" in
    1|true|yes|y|on) return 0 ;;
    *) return 1 ;;
  esac
}

# Human-readable size of a path in bytes, KB, MB or GB (no GNU-only flags).
human_size() {
  local path="$1" bytes
  bytes=$(du -sk "$path" 2>/dev/null | awk '{print $1 * 1024}')
  [[ -z "$bytes" ]] && { printf 'unknown'; return; }
  awk -v b="$bytes" 'BEGIN {
    if (b >= 1073741824) printf "%.1f GB", b / 1073741824;
    else if (b >= 1048576) printf "%.1f MB", b / 1048576;
    else if (b >= 1024) printf "%.1f KB", b / 1024;
    else printf "%d B", b;
  }'
}

# Read a single value from /proc without caring whether the file exists.
proc_value() {
  [[ -r "$1" ]] || { printf ''; return; }
  awk -v key="$2" '$1 == key ":" {print $2; exit}' "$1"
}
