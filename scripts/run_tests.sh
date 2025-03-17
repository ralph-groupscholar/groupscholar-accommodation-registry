#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${GS_DB_URL:-}" ]]; then
  echo "GS_DB_URL is not set" >&2
  exit 1
fi

psql "$GS_DB_URL" -v ON_ERROR_STOP=1 -f "$(dirname "$0")/../sql/004_tests.sql"
