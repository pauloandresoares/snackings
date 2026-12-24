#!/usr/bin/env bash
# Headless validation: import (fails on script/import errors) + typed compile + unit tests + boot smoke run.
# Usage: tools/test.sh [test-filter]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
LOG="$(mktemp)"; trap 'rm -f "$LOG"' EXIT

echo "==> Import"
"$GODOT" --headless --path "$ROOT/game" --import >"$LOG" 2>&1 || true
if grep -E "SCRIPT ERROR|Parse Error|ERROR:" "$LOG" | head -20 | grep .; then
  echo "Import reported errors" >&2; exit 1
fi

echo "==> Tests"
status=0
"$GODOT" --headless --path "$ROOT/game" --script res://tests/run_tests.gd -- "${1:-}" >"$LOG" 2>&1 || status=$?
grep -E "^(FAIL|TESTS)|SCRIPT ERROR|Parse Error" "$LOG" | tail -40
[ "$status" -eq 0 ] || { echo "Tests failed (exit $status)" >&2; exit "$status"; }
# A script error aborts the test method without a failed assertion, so it has to fail the run by itself.
if grep -q "SCRIPT ERROR" "$LOG"; then echo "A test stopped on a script error" >&2; exit 1; fi

echo "==> Smoke run (main scene)"
"$GODOT" --headless --path "$ROOT/game" --quit-after 60 >"$LOG" 2>&1
grep -q SNK_BOOT "$LOG" || { tail -20 "$LOG"; echo "Scene did not boot" >&2; exit 1; }
if grep -E "SCRIPT ERROR|Parse Error|ERROR:" "$LOG" | grep -v "resources still in use at exit" | grep .; then exit 1; fi
echo "OK"
