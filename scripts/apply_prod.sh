#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${GS_DB_URL:-}" ]]; then
  echo "GS_DB_URL is not set" >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
psql "$GS_DB_URL" -v ON_ERROR_STOP=1 -f "$ROOT_DIR/sql/001_schema.sql"
psql "$GS_DB_URL" -v ON_ERROR_STOP=1 -f "$ROOT_DIR/sql/002_views.sql"
psql "$GS_DB_URL" -v ON_ERROR_STOP=1 -f "$ROOT_DIR/sql/003_seed.sql"
