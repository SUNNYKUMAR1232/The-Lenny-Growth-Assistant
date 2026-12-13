# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS frontend-build
WORKDIR /frontend
COPY frontend/package*.json ./
RUN npm ci --no-audit --no-fund
COPY frontend ./
ARG NEXT_PUBLIC_API_BASE_URL=/api
ENV NEXT_PUBLIC_API_BASE_URL=$NEXT_PUBLIC_API_BASE_URL NEXT_TELEMETRY_DISABLED=1
RUN npm run build

FROM node:22-bookworm-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-pip curl git \
    && rm -rf /var/lib/apt/lists/*

COPY backend/requirements.txt /app/backend/requirements.txt
RUN pip3 install --break-system-packages -r /app/backend/requirements.txt

COPY backend /app/backend
COPY skills /app/skills
COPY render-start.sh /app/render-start.sh
COPY --from=frontend-build /frontend/public /app/frontend/public
COPY --from=frontend-build /frontend/.next/standalone /app/frontend
COPY --from=frontend-build /frontend/.next/static /app/frontend/.next/static
COPY scripts/start-combined.sh /app/start-combined.sh

RUN useradd --create-home --uid 10001 appuser \
    && mkdir -p /app/data/transcripts \
    && chmod +x /app/render-start.sh /app/start-combined.sh \
    && chown -R appuser:appuser /app

ENV TRANSCRIPTS_DIR=/app/data/transcripts \
    SKILLS_DIR=/app/skills

USER appuser

EXPOSE 3000

CMD ["/app/start-combined.sh"]
