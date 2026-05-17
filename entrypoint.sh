#!/bin/sh

set -x

echo "[${TARGET_NAME:-default}] Checking localtunnel..."
which lt
lt --version

echo "[${TARGET_NAME:-default}] Starting localtunnel on port $TUNNEL_PORT (tunnel to local service)..."
lt --port $TUNNEL_PORT > /tmp/lt.log 2>&1 &
LT_PID=$!

echo "[${TARGET_NAME:-default}] Waiting 10s for tunnel to establish..."
sleep 10

echo "[${TARGET_NAME:-default}] Checking localtunnel status..."
if ! kill -0 $LT_PID 2>/dev/null; then
  echo "localtunnel exited unexpectedly"
  cat /tmp/lt.log
  exit 1
fi

echo "[${TARGET_NAME:-default}] localtunnel is running, PID: $LT_PID"
cat /tmp/lt.log

TM_URL=$(cat /tmp/lt.log | grep -oE 'https://[a-zA-Z0-9.-]+\.(localtunnel\.me|loca\.lt)' | head -1)

if [ -z "$TM_URL" ]; then
  echo "Failed to extract URL from logs"
  cat /tmp/lt.log
  kill $LT_PID 2>/dev/null || true
  exit 1
fi

DOMAIN=$(echo "$TM_URL" | sed 's|https://||')
export TARGET_DOMAIN="$DOMAIN"

echo "========================================"
echo "[${TARGET_NAME:-default}] Tunnel: $TM_URL"
echo "[${TARGET_NAME:-default}] Routes to local port: $TUNNEL_PORT"
echo "[${TARGET_NAME:-default}] Proxy listening on: $LISTEN_PORT"
echo "========================================"

exec node server.js