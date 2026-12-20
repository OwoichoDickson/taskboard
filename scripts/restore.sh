#!/usr/bin/env bash
set -euo pipefail

file=$(realpath "${1:?Usage: restore.sh BACKUP_FILE}")
cd "$(dirname "$0")/.."
source .env

gunzip -c "$file" | psql "$DATABASE_URL" -v ON_ERROR_STOP=1 --single-transaction --quiet
echo "Restored from: $file"
