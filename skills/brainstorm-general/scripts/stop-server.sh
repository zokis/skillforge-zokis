#!/usr/bin/env bash
set -euo pipefail

SESSION_DIR="${1:-}"
if [[ -z "$SESSION_DIR" ]]; then
  echo '{"error":"Usage: stop-server.sh <session-dir>"}'
  exit 1
fi

STATE_DIR="${SESSION_DIR}/state"
PID_FILE="${STATE_DIR}/server.pid"
STOP_FILE="${STATE_DIR}/server-stopped"

if [[ -f "$PID_FILE" ]]; then
  pid="$(cat "$PID_FILE")"
  kill "$pid" 2>/dev/null || true
  for _ in {1..20}; do
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.1
  done
  if kill -0 "$pid" 2>/dev/null; then
    kill -9 "$pid" 2>/dev/null || true
    sleep 0.1
  fi
  rm -f "$PID_FILE" "${STATE_DIR}/server.log"
fi

touch "$STOP_FILE"
if [[ "$SESSION_DIR" == /tmp/* ]]; then
  rm -rf "$SESSION_DIR"
fi
echo '{"status":"stopped"}'
