#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR=""
FOREGROUND="false"
BIND_HOST="127.0.0.1"
URL_HOST=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir) PROJECT_DIR="${2:-}"; shift 2 ;;
    --host) BIND_HOST="${2:-}"; shift 2 ;;
    --url-host) URL_HOST="${2:-}"; shift 2 ;;
    --foreground|--no-daemon) FOREGROUND="true"; shift ;;
    --background|--daemon) FOREGROUND="false"; shift ;;
    *) echo "{\"error\":\"Unknown argument: $1\"}"; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_DIR" ]]; then
  echo '{"error":"missing --project-dir"}'
  exit 1
fi

if [[ -z "$URL_HOST" ]]; then
  if [[ "$BIND_HOST" == "127.0.0.1" || "$BIND_HOST" == "localhost" ]]; then
    URL_HOST="localhost"
  else
    URL_HOST="$BIND_HOST"
  fi
fi

SESSION_ID="$$-$(date +%s)"
SESSION_DIR="${PROJECT_DIR}/.skillforge/brainstorm/${SESSION_ID}"
STATE_DIR="${SESSION_DIR}/state"
mkdir -p "${SESSION_DIR}/content" "${STATE_DIR}"

export BRAINSTORM_DIR="$SESSION_DIR"
export BRAINSTORM_HOST="$BIND_HOST"
export BRAINSTORM_URL_HOST="$URL_HOST"

if [[ "$FOREGROUND" == "true" ]]; then
  node "$(dirname "$0")/server.cjs"
  exit $?
fi

nohup node "$(dirname "$0")/server.cjs" > "${STATE_DIR}/server.log" 2>&1 &
SERVER_PID=$!
echo "$SERVER_PID" > "${STATE_DIR}/server.pid"

for _ in {1..50}; do
  if [[ -f "${STATE_DIR}/server-info" ]]; then
    cat "${STATE_DIR}/server-info"
    exit 0
  fi
  sleep 0.1
done

echo '{"error":"Server failed to start within 5 seconds"}'
exit 1
