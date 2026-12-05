#!/usr/bin/env sh
set -eu

# Render assigns $PORT (default 10000) to the single public web process (gateway).
GATEWAY_PORT="${PORT:-8000}"

# Cap V8 heap per Node process so 7 processes fit inside Render's 512 MB limit.
export NODE_OPTIONS="--max-old-space-size=64"

# Internal service-to-service URLs inside the single container
export AUTH_SERVICE_URL="http://127.0.0.1:8001"
export PROJECT_SERVICE_URL="http://127.0.0.1:8002"
export FILE_SERVICE_URL="http://127.0.0.1:8003"
export AI_SERVICE_URL="http://127.0.0.1:8004"
export TERMINAL_SERVICE_URL="http://127.0.0.1:8005"
export PAYMENT_SERVICE_URL="http://127.0.0.1:8006"

PIDS=""

cleanup() {
  for pid in $PIDS; do
    kill "$pid" 2>/dev/null || true
  done
}
trap cleanup INT TERM EXIT

start_service() {
  name="$1"
  dir="$2"
  svc_port="$3"
  (
    cd "/app/$dir"
    PORT="$svc_port" exec node index.js
  ) &
  pid=$!
  PIDS="$PIDS $pid"
  echo "Started $name on port $svc_port (pid $pid)"
}

start_service "auth"     "services/auth"     8001
start_service "project"  "services/project"  8002
start_service "file"     "services/file"     8003
start_service "ai"       "services/ai"       8004
start_service "terminal" "services/terminal" 8005
start_service "payment"  "services/payment"  8006

# Run gateway in the foreground on Render's $PORT
cd /app/gateway
echo "Starting gateway on port $GATEWAY_PORT"
PORT="$GATEWAY_PORT" exec node index.js
