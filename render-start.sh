#!/usr/bin/env bash
set -e

export PYTHONPATH=/app/backend

python -m alembic upgrade head

mkdir -p "$TRANSCRIPTS_DIR"

if [ -z "$(find "$TRANSCRIPTS_DIR" -type f -name '*.md' -print -quit 2>/dev/null)" ]; then
  git clone --depth 1 \
    https://github.com/ChatPRD/lennys-podcast-transcripts.git \
    "$TRANSCRIPTS_DIR"
fi

python -m app.scripts.ingest --limit "${INGEST_LIMIT:-25}"

exec uvicorn app.main:app \
  --host 0.0.0.0 \
  --port "${PORT:-10000}"
