#!/usr/bin/env bash
#
# capture_commands.sh — capture the Q1 Linux command evidence.
#
# Author : Pranav Gupta (Roll 260160024)
# Course : BCA (AI & DS), K.R. Mangalam University
# Usage  : ./Linux/capture_commands.sh
# Output : Linux/commands_output.txt
#
# The script is deliberately portable: it runs on a normal Linux machine and
# also on Git Bash (MSYS2) on Windows. Where a Linux-only command is missing,
# it prints a clearly labelled compatibility fallback instead of failing.
# ---------------------------------------------------------------------------

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$SCRIPT_DIR/commands_output.txt"

# A small, human-readable memory table used only when `free` is unavailable.
free_fallback() {
  if [[ ! -r /proc/meminfo ]]; then
    echo "free: command not found and /proc/meminfo is unavailable"
    return 1
  fi

  echo "free: command not found in this environment; values read from /proc/meminfo"
  echo "               total        used        free      shared  buff/cache   available"
  awk '
    /^MemTotal:/     { t=$2 }
    /^MemFree:/      { f=$2 }
    /^MemAvailable:/ { a=$2; have_a=1 }
    /^Buffers:/      { b=$2 }
    /^Cached:/       { c=$2 }
    /^Shmem:/        { s=$2 }
    /^SwapTotal:/    { st=$2 }
    /^SwapFree:/     { sf=$2 }
    END {
      # Git Bash exposes only a small /proc/meminfo; estimate available memory
      # from free + reclaimable cache when MemAvailable is absent.
      cache = b + c;
      if (!have_a) a = f + cache;
      if (a > t) a = t;
      used = t - a;
      printf "Mem:      %10.1fGi %10.1fGi %10.1fGi %10.1fGi %10.1fGi %10.1fGi\n",
             t/1048576, used/1048576, f/1048576, s/1048576, cache/1048576, a/1048576;
      printf "Swap:     %10.1fGi %10.1fGi %10.1fGi\n",
             st/1048576, (st-sf)/1048576, sf/1048576;
    }
  ' /proc/meminfo
}

{
  echo "======================================================================"
  echo " DeveloperPortfolio — Q1 Linux Command Outputs"
  echo " Student : Pranav Gupta (260160024), BCA (AI & DS), Section C"
  echo " Host    : $(hostname 2>/dev/null || echo unknown)"
  echo " Shell   : ${SHELL:-bash} ($(bash --version 2>/dev/null | head -n 1))"
  echo " Date    : $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "======================================================================"
  echo

  echo "\$ ls -la ~"
  ls -la ~ 2>&1
  echo

  echo "\$ ps aux | head -10"
  ps aux 2>&1 | head -10
  echo

  echo "\$ df -h"
  df -h 2>&1
  echo

  echo "\$ free -h"
  if command -v free >/dev/null 2>&1; then
    free -h 2>&1
  else
    free_fallback
  fi
  echo

  echo "======================================================================"
  echo " End of captured output — $(date '+%Y-%m-%d %H:%M:%S')"
  echo "======================================================================"
} >"$OUT" 2>&1

echo "Wrote $OUT"
