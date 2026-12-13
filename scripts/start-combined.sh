#!/usr/bin/env bash
set -euo pipefail

export PYTHONPATH=/app/backend
export PORT=8000
python3 -m alembic upgrade head
python3 -m uvicorn app.main:app --host 127.0.0.1 --port 8000 &
backend_pid=$!
frontend_pid=''

cleanup() { kill "$backend_pid" "$frontend_pid" 2>/dev/null || true; }
trap cleanup INT TERM EXIT

cd /app/frontend
node server.js &
frontend_pid=$!
wait -n "$backend_pid" "$frontend_pid"
