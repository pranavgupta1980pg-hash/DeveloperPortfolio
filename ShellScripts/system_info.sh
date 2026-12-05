#!/usr/bin/env bash
#
# system_info.sh - one-page system report for a support ticket or README.
#
# Usage:
#   ./system_info.sh                 # print to the terminal
#   ./system_info.sh -o report.md    # also write a Markdown file
#   ./system_info.sh --json          # machine-readable output
#
# Exit codes: 0 success, 2 usage error.
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

usage() {
  cat <<'EOF'
system_info.sh - collect a one-page system report

Usage:
  ./system_info.sh [options]

Options:
  -o, --output FILE   Write the report to FILE as well as stdout
      --json          Print JSON instead of the human-readable report
  -h, --help          Show this help and exit

Examples:
  ./system_info.sh
  ./system_info.sh -o reports/system_$(date +%F).md
  ./system_info.sh --json | jq .memory.used_percent
EOF
}

OUT=""
JSON=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -o|--output)
      [[ $# -ge 2 ]] || die "option $1 needs a file name"
      OUT="$2"; shift 2 ;;
    --json) JSON=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

# ---------------------------------------------------------------------------
# Collect every value once. Missing files fall back to "unknown".
# ---------------------------------------------------------------------------
HOST="$(hostname 2>/dev/null || echo unknown)"
USER_NAME="$(whoami 2>/dev/null || echo unknown)"
OS_NAME="$(uname -s 2>/dev/null || echo unknown)"
KERNEL="$(uname -r 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"
CPUS="$(nproc 2>/dev/null || echo unknown)"
CPU_MODEL="$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null || echo unknown)"
[[ -z "$CPU_MODEL" ]] && CPU_MODEL="unknown"

UPTIME_SECONDS="$(awk '{print int($1)}' /proc/uptime 2>/dev/null || echo 0)"
UPTIME_HUMAN="$(awk -v s="$UPTIME_SECONDS" 'BEGIN {
  printf "%dd %dh %dm", int(s/86400), int((s%86400)/3600), int((s%3600)/60)
}')"

MEM_TOTAL_KB="$(proc_value /proc/meminfo MemTotal)"
MEM_FREE_KB="$(proc_value /proc/meminfo MemFree)"
if [[ -n "$MEM_TOTAL_KB" && -n "$MEM_FREE_KB" && "$MEM_TOTAL_KB" -gt 0 ]]; then
  MEM_USED_PCT="$(awk -v t="$MEM_TOTAL_KB" -v f="$MEM_FREE_KB" 'BEGIN {printf "%.1f", (t-f)*100/t}')"
  MEM_TOTAL_MB="$((MEM_TOTAL_KB / 1024))"
  MEM_FREE_MB="$((MEM_FREE_KB / 1024))"
else
  MEM_USED_PCT="unknown"; MEM_TOTAL_MB="unknown"; MEM_FREE_MB="unknown"
fi

read -r DISK_SIZE DISK_AVAIL DISK_PCT < <(df -Ph / 2>/dev/null | awk 'NR==2 {
  for (i = 1; i <= NF; i++) if ($i ~ /%$/) {gsub("%", "", $i); print $(i-3), $(i-1), $i}
}')
[[ -z "$DISK_PCT" ]] && DISK_PCT="unknown"
[[ -z "$DISK_SIZE" ]] && DISK_SIZE="unknown"
[[ -z "$DISK_AVAIL" ]] && DISK_AVAIL="unknown"

LOAD_AVG="$(awk '{print $1", "$2", "$3}' /proc/loadavg 2>/dev/null || echo unknown)"
PROC_COUNT="$(ps -e 2>/dev/null | wc -l | tr -d ' ')"
GIT_VERSION="$(git --version 2>/dev/null || echo 'not installed')"
PYTHON_VERSION="$(python --version 2>&1 || python3 --version 2>&1 || echo 'not installed')"
SHELL_VERSION="$(bash --version 2>/dev/null | head -n 1 || echo unknown)"
NOW="$(timestamp)"

# ---------------------------------------------------------------------------
# Render.
# ---------------------------------------------------------------------------
render_json() {
  # Simple, dependency-free JSON. Values are escaped for quotes and backslashes.
  json_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
  cat <<EOF
{
  "generated_at": "$(json_escape "$NOW")",
  "host": "$(json_escape "$HOST")",
  "user": "$(json_escape "$USER_NAME")",
  "os": "$(json_escape "$OS_NAME")",
  "kernel": "$(json_escape "$KERNEL")",
  "architecture": "$(json_escape "$ARCH")",
  "cpu": { "cores": "$(json_escape "$CPUS")", "model": "$(json_escape "$CPU_MODEL")" },
  "uptime": { "seconds": $UPTIME_SECONDS, "human": "$(json_escape "$UPTIME_HUMAN")" },
  "memory": { "total_mb": "$MEM_TOTAL_MB", "free_mb": "$MEM_FREE_MB", "used_percent": "$MEM_USED_PCT" },
  "disk": { "size": "$(json_escape "$DISK_SIZE")", "available": "$(json_escape "$DISK_AVAIL")", "used_percent": "$DISK_PCT" },
  "load_average": "$(json_escape "$LOAD_AVG")",
  "processes": $PROC_COUNT,
  "toolchain": {
    "shell": "$(json_escape "$SHELL_VERSION")",
    "git": "$(json_escape "$GIT_VERSION")",
    "python": "$(json_escape "$PYTHON_VERSION")"
  }
}
EOF
}

render_text() {
  cat <<EOF
$(printf '=%.0s' {1..62})
 SYSTEM INFORMATION
$(printf '=%.0s' {1..62})
Generated : $NOW
Host      : $HOST
User      : $USER_NAME
OS        : $OS_NAME
Kernel    : $KERNEL
Arch      : $ARCH
Uptime    : $UPTIME_HUMAN

CPU
  Model   : $CPU_MODEL
  Cores   : $CPUS
  Load    : $LOAD_AVG  (1, 5, 15 min)

MEMORY
  Total   : ${MEM_TOTAL_MB} MB
  Free    : ${MEM_FREE_MB} MB
  Used    : ${MEM_USED_PCT}%

DISK (/)
  Size    : $DISK_SIZE
  Free    : $DISK_AVAIL
  Used    : ${DISK_PCT}%

PROCESSES
  Running : $((PROC_COUNT > 0 ? PROC_COUNT - 1 : 0))

TOOLCHAIN
  Shell   : $SHELL_VERSION
  Git     : $GIT_VERSION
  Python  : $PYTHON_VERSION
$(printf '=%.0s' {1..62})
EOF
}

TMP="$(mktemp "${TMPDIR:-/tmp}/system_info.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

if [[ "$JSON" -eq 1 ]]; then
  render_json >"$TMP"
else
  render_text >"$TMP"
fi

cat "$TMP"
if [[ -n "$OUT" ]]; then
  mkdir -p "$(dirname "$OUT")"
  cp "$TMP" "$OUT"
  log_ok "Report also written to $OUT"
fi
