#!/usr/bin/env bash
set -e

python -m alembic upgrade head

if [ ! -d "$TRANSCRIPTS_DIR" ] || [ -z "$(find "$TRANSCRIPTS_DIR" -type f -name '*.md' -print -quit)" ]; then
  make transcripts
fi

python -m app.scripts.ingest --limit "${INGEST_LIMIT:-25}"

exec uvicorn app.main:app --host 0.0.0.0 --port "${PORT:-10000}"
