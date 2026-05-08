#!/usr/bin/env bash
# Tests for scripts/lint.sh. Each test calls lint with --target <fixture>
# and checks the exit code.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LINT="$REPO_ROOT/scripts/lint.sh"

assert_exit() {
  local expected="$1"; shift
  local label="$1"; shift
  "$@" >/dev/null 2>&1
  local actual=$?
  if [[ "$actual" -eq "$expected" ]]; then
    echo "  ok: $label (exit $actual)"
  else
    echo "  FAIL: $label (expected $expected, got $actual)"
    return 1
  fi
}

falhas=0

assert_exit 0 "valid skill passes" \
  "$LINT" --target "$REPO_ROOT/tests/fixtures/valid" || falhas=$((falhas+1))

assert_exit 1 "missing name fails" \
  "$LINT" --target "$REPO_ROOT/tests/fixtures/missing-name" || falhas=$((falhas+1))

assert_exit 1 "name mismatch fails" \
  "$LINT" --target "$REPO_ROOT/tests/fixtures/name-mismatch" || falhas=$((falhas+1))

assert_exit 1 "TODO in body fails" \
  "$LINT" --target "$REPO_ROOT/tests/fixtures/todo-body" || falhas=$((falhas+1))

assert_exit 1 "empty description fails" \
  "$LINT" --target "$REPO_ROOT/tests/fixtures/empty-description" || falhas=$((falhas+1))

assert_exit 0 "default target lints all skills/" \
  "$LINT" || falhas=$((falhas+1))

exit $falhas
