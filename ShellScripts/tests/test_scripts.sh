#!/usr/bin/env bash
#
# test_scripts.sh - self-tests for the shell toolkit, with no external
# framework. Run it after any change:
#
#   ./tests/test_scripts.sh
#
# Exit code 0 means every test passed.
# ---------------------------------------------------------------------------

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/shelltests.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

PASS=0
FAIL=0

pass() { PASS=$((PASS + 1)); printf '  [PASS] %s\n' "$1"; }
fail() { FAIL=$((FAIL + 1)); printf '  [FAIL] %s\n' "$1"; [[ -n "${2:-}" ]] && printf '         %s\n' "$2"; }

assert_exit() {
  local desc="$1" expected="$2"; shift 2
  "$@" >"$TMP/out.txt" 2>&1
  local actual=$?
  if [[ "$actual" -eq "$expected" ]]; then
    pass "$desc"
  else
    fail "$desc" "expected exit $expected, got $actual: $(head -n 2 "$TMP/out.txt" | tr '\n' ' ')"
  fi
}

assert_contains() {
  local desc="$1" needle="$2" file="$3"
  if grep -qF -- "$needle" "$file" 2>/dev/null; then
    pass "$desc"
  else
    fail "$desc" "missing text: $needle"
  fi
}

assert_file() {
  local desc="$1" path="$2"
  if [[ -f "$path" ]]; then pass "$desc"; else fail "$desc" "not found: $path"; fi
}

printf 'Running shell toolkit tests\n'
printf 'Script directory: %s\n\n' "$SCRIPT_DIR"

# ---------------------------------------------------------------------------
printf 'Syntax checks\n'
for script in "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/lib/*.sh; do
  [[ -e "$script" ]] || continue
  if bash -n "$script" 2>"$TMP/syntax.txt"; then
    pass "bash -n $(basename "$script")"
  else
    fail "bash -n $(basename "$script")" "$(cat "$TMP/syntax.txt")"
  fi
done

if command -v shellcheck >/dev/null 2>&1; then
  for script in "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/lib/*.sh; do
    [[ -e "$script" ]] || continue
    if shellcheck -S warning "$script" >"$TMP/sc.txt" 2>&1; then
      pass "shellcheck $(basename "$script")"
    else
      fail "shellcheck $(basename "$script")" "$(head -n 3 "$TMP/sc.txt" | tr '\n' ' ')"
    fi
  done
else
  printf '  [SKIP] shellcheck not installed\n'
fi

# ---------------------------------------------------------------------------
printf '\nsystem_info.sh\n'
assert_exit "help exits 0" 0 "$SCRIPT_DIR/system_info.sh" --help
assert_exit "unknown option exits 1" 1 "$SCRIPT_DIR/system_info.sh" --bogus
assert_exit "writes report" 0 "$SCRIPT_DIR/system_info.sh" -o "$TMP/system.md"
assert_file "report file exists" "$TMP/system.md"
assert_contains "report has header" "SYSTEM INFORMATION" "$TMP/system.md"
assert_exit "JSON mode exits 0" 0 "$SCRIPT_DIR/system_info.sh" --json
assert_contains "JSON has host field" '"host"' "$TMP/out.txt"

# ---------------------------------------------------------------------------
printf '\nbackup_home.sh\n'
assert_exit "dry run exits 0" 0 "$SCRIPT_DIR/backup_home.sh" \
  -s "$SCRIPT_DIR/sample_data" -d "$TMP/backups" --dry-run
if compgen -G "$TMP/backups/*.tar.gz" >/dev/null; then
  fail "dry run creates no archive"
else
  pass "dry run creates no archive"
fi

assert_exit "real backup exits 0" 0 "$SCRIPT_DIR/backup_home.sh" \
  -s "$SCRIPT_DIR/sample_data" -d "$TMP/backups" -k 2
if compgen -G "$TMP/backups/*.tar.gz" >/dev/null; then
  pass "archive created"
else
  fail "archive created"
fi
if compgen -G "$TMP/backups/*.sha256" >/dev/null; then
  pass "checksum created"
else
  fail "checksum created"
fi

assert_exit "missing source exits 1" 1 "$SCRIPT_DIR/backup_home.sh" \
  -s "$TMP/does-not-exist" -d "$TMP/backups"
assert_exit "bad keep value exits 1" 1 "$SCRIPT_DIR/backup_home.sh" \
  -s "$SCRIPT_DIR/sample_data" -d "$TMP/backups" -k zero

# ---------------------------------------------------------------------------
printf '\nlog_analyzer.sh\n'
assert_exit "analyses sample log" 0 "$SCRIPT_DIR/log_analyzer.sh" \
  -f "$SCRIPT_DIR/sample_data/access.log" -t 50 -o "$TMP/log.txt"
assert_file "report file exists" "$TMP/log.txt"
assert_contains "has title" "ACCESS LOG ANALYSIS" "$TMP/log.txt"
assert_contains "has error rate" "Error rate" "$TMP/log.txt"
assert_contains "has top paths" "TOP 5 REQUESTED PATHS" "$TMP/log.txt"
assert_exit "missing file exits 3" 3 "$SCRIPT_DIR/log_analyzer.sh" -f "$TMP/nope.log"
assert_exit "non-log file exits 3" 3 "$SCRIPT_DIR/log_analyzer.sh" -f "$SCRIPT_DIR/README.md"
assert_exit "JSON mode exits 0" 0 "$SCRIPT_DIR/log_analyzer.sh" \
  -f "$SCRIPT_DIR/sample_data/access.log" --json
if command -v python >/dev/null 2>&1; then
  if python -c "import json,sys; json.load(open(sys.argv[1]))" "$TMP/out.txt" 2>/dev/null; then
    pass "JSON output parses"
  else
    fail "JSON output parses"
  fi
fi

# Threshold behaviour: 0% threshold should fail on any error.
assert_exit "threshold breach exits 1" 1 "$SCRIPT_DIR/log_analyzer.sh" \
  -f "$SCRIPT_DIR/sample_data/access.log" -t 0

# ---------------------------------------------------------------------------
printf '\nlog_cleanup.sh\n'
mkdir -p "$TMP/logs"
printf 'old\n' >"$TMP/logs/old.log"
printf 'new\n' >"$TMP/logs/new.log"
touch -t 202001010000 "$TMP/logs/old.log"

assert_exit "dry run exits 0" 0 "$SCRIPT_DIR/log_cleanup.sh" -d "$TMP/logs" -a 7
assert_file "dry run keeps old file" "$TMP/logs/old.log"

assert_exit "delete exits 0" 0 "$SCRIPT_DIR/log_cleanup.sh" -d "$TMP/logs" -a 7 --yes
if [[ -f "$TMP/logs/old.log" ]]; then
  fail "old file deleted"
else
  pass "old file deleted"
fi
if [[ -f "$TMP/logs/new.log" ]]; then
  pass "new file preserved"
else
  fail "new file preserved"
fi
assert_exit "missing directory exits 1" 1 "$SCRIPT_DIR/log_cleanup.sh" -d "$TMP/no-dir"

# ---------------------------------------------------------------------------
printf '\nhealth_check.sh\n'
assert_exit "local-only check exits 0" 0 "$SCRIPT_DIR/health_check.sh" --no-network
assert_contains "report has summary" "SUMMARY:" "$TMP/out.txt"
assert_exit "timeout validation exits 1" 1 "$SCRIPT_DIR/health_check.sh" --timeout abc

# ---------------------------------------------------------------------------
printf '\n============================================\n'
printf 'RESULT: %s passed, %s failed\n' "$PASS" "$FAIL"
printf '============================================\n'

[[ "$FAIL" -eq 0 ]]
