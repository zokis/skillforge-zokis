#!/usr/bin/env bash
# Runs every tests/test_*.sh file. Exits non-zero if any of them fail.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

falhou=0
for test_file in tests/test_*.sh; do
  [[ -f "$test_file" ]] || continue
  echo "=== $test_file ==="
  if bash "$test_file"; then
    echo "  PASS"
  else
    echo "  FAIL"
    falhou=$((falhou + 1))
  fi
done

if (( falhou > 0 )); then
  echo
  echo "$falhou test file(s) failed"
  exit 1
fi
echo
echo "All tests passed"
