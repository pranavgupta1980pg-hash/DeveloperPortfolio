#!/usr/bin/env bash
#
# sysinfo.sh — formatted system information report.
#
# Author : Pranav Gupta (Roll 260160024)
# Course : BCA (AI & DS), K.R. Mangalam University
# Usage  : ./ShellScripts/sysinfo.sh
# Output : formatted report on stdout (redirect it to sysinfo_output.txt)
#
# Works on Linux and on Git Bash (MSYS2) on Windows. Linux commands are used
# first; clearly labelled fallbacks are used only when a command is missing.
# ---------------------------------------------------------------------------

set -u

NAME="Pranav Gupta"
ROLL="260160024"
SECTION="C"
COURSE="BCA (AI & DS)"
UNIVERSITY="K.R. Mangalam University"
LINE="======================================================================"

echo "$LINE"
echo "                 DEVELOPER SYSTEM INFORMATION REPORT"
echo "$LINE"
echo " Name       : $NAME"
echo " Roll No.   : $ROLL (Section $SECTION)"
echo " Course     : $COURSE"
echo " University : $UNIVERSITY"
echo " Generated  : $(date '+%A, %d %B %Y, %I:%M:%S %p %Z')"
echo "$LINE"

# ---------------------------------------------------------------------------
# CPU
# ---------------------------------------------------------------------------
echo
echo "CPU"
if command -v lscpu >/dev/null 2>&1; then
  CPU_MODEL="$(lscpu | awk -F': +' '/^Model name/{print $2; exit}')"
  CPU_CORES="$(lscpu | awk -F': +' '/^CPU\(s\)/{print $2; exit}')"
  CPU_CORES_PER_SOCKET="$(lscpu | awk -F': +' '/^Core\(s\) per socket/{print $2; exit}')"
  CPU_SOCKETS="$(lscpu | awk -F': +' '/^Socket\(s\)/{print $2; exit}')"
  CPU_THREADS="$(lscpu | awk -F': +' '/^Thread\(s\) per core/{print $2; exit}')"
  CPU_PHYSICAL="$(( ${CPU_CORES_PER_SOCKET:-0} * ${CPU_SOCKETS:-1} ))"
  echo "  Model      : ${CPU_MODEL:-unknown}"
  echo "  Cores      : ${CPU_PHYSICAL:-unknown} physical (${CPU_THREADS:-?} thread(s) per core)"
  echo "  Logical CPUs: ${CPU_CORES:-unknown}"
elif [[ -r /proc/cpuinfo ]]; then
  CPU_MODEL="$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//')"
  CPU_CORES="$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo)"
  echo "  Model      : ${CPU_MODEL:-unknown}"
  echo "  Logical CPUs: ${CPU_CORES:-unknown}"
elif command -v powershell.exe >/dev/null 2>&1; then
  echo "  Source     : Windows CIM fallback (lscpu is not available in Git Bash)"
  powershell.exe -NoProfile -Command \
    "Get-CimInstance Win32_Processor | ForEach-Object { '  Model      : ' + \$_.Name; '  Cores      : ' + \$_.NumberOfCores + ' physical / ' + \$_.NumberOfLogicalProcessors + ' logical' }" \
    2>/dev/null
else
  echo "  Model      : unavailable"
  echo "  Logical CPUs: unknown"
fi

# ---------------------------------------------------------------------------
# Memory
# ---------------------------------------------------------------------------
echo
echo "MEMORY"
if command -v free >/dev/null 2>&1; then
  read -r MEM_TOTAL MEM_USED MEM_FREE MEM_AVAILABLE <<<"$(free -h | awk '/^Mem:/{print $2, $3, $4, $7}')"
  MEM_PERCENT="$(free | awk '/^Mem:/{printf "%.1f", ($3/$2)*100}')"
  echo "  Total      : ${MEM_TOTAL:-unknown}"
  echo "  Used       : ${MEM_USED:-unknown} (${MEM_PERCENT:-?}%)"
  echo "  Free       : ${MEM_FREE:-unknown}"
  echo "  Available  : ${MEM_AVAILABLE:-unknown}"
elif [[ -r /proc/meminfo ]]; then
  read -r MEM_TOTAL_KB MEM_FREE_KB MEM_AVAILABLE_KB <<<"$(awk '
    /^MemTotal:/     {t=$2}
    /^MemFree:/      {f=$2}
    /^MemAvailable:/ {a=$2; found=1}
    /^Buffers:/      {b=$2}
    /^Cached:/       {c=$2}
    END {
      if (!found) a = f + b + c;
      if (a > t) a = t;
      print t, f, a}' /proc/meminfo)"
  MEM_TOTAL="$(awk -v k="$MEM_TOTAL_KB" 'BEGIN{printf "%.1f GiB", k/1048576}')"
  MEM_FREE="$(awk -v k="$MEM_FREE_KB" 'BEGIN{printf "%.1f GiB", k/1048576}')"
  MEM_AVAILABLE="$(awk -v k="$MEM_AVAILABLE_KB" 'BEGIN{printf "%.1f GiB", k/1048576}')"
  MEM_USED="$(awk -v t="$MEM_TOTAL_KB" -v a="$MEM_AVAILABLE_KB" 'BEGIN{printf "%.1f GiB", (t-a)/1048576}')"
  MEM_PERCENT="$(awk -v t="$MEM_TOTAL_KB" -v a="$MEM_AVAILABLE_KB" 'BEGIN{printf "%.1f", ((t-a)/t)*100}')"
  echo "  Source     : /proc/meminfo (available estimated from free + cache)"
  echo "  Total      : $MEM_TOTAL"
  echo "  Used       : $MEM_USED (${MEM_PERCENT}%)"
  echo "  Free       : $MEM_FREE"
  echo "  Available  : $MEM_AVAILABLE"
else
  echo "  Memory information is unavailable on this host."
fi

# ---------------------------------------------------------------------------
# Top 3 processes by CPU
# ---------------------------------------------------------------------------
echo
echo "TOP 3 PROCESSES BY CPU USAGE"
if ps aux 2>/dev/null | head -n 1 | grep -q '%CPU'; then
  # Linux / macOS: header plus the three busiest processes.
  ps aux 2>/dev/null | sort -k3 -nr | head -n 4
elif command -v powershell.exe >/dev/null 2>&1; then
  echo "  Source: Windows process table (ps aux has no CPU column in Git Bash)"
  powershell.exe -NoProfile -Command \
    "Get-Process | Sort-Object CPU -Descending | Select-Object -First 3 Name,Id,CPU,@{Name='MemoryMB';Expression={[math]::Round(\$_.WorkingSet64/1MB,1)}} | Format-Table -AutoSize" \
    2>/dev/null
else
  echo "  Process CPU information is unavailable on this host."
fi

echo
echo "$LINE"
echo " Report generated successfully."
echo "$LINE"
