#!/usr/bin/env bash
set -e

python -m alembic upgrade head

if [ "$(python -m app.scripts.corpus_stats --count 2>/dev/null || echo 0)" = "0" ]; then
  python -m app.scripts.download_transcripts
  python -m app.scripts.ingest --limit "${INGEST_LIMIT:-25}"
fi

exec uvicorn app.main:app --host 0.0.0.0 --port "${PORT:-8000}"
