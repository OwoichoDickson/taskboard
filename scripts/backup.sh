#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."
source .env

BACKUP_DIR="$HOME/backups"
KEEP=7
file="$BACKUP_DIR/taskboard_$(date '+%Y%m%d_%H%M%S').sql.gz"

mkdir -p "$BACKUP_DIR"
pg_dump --clean --if-exists "$DATABASE_URL" | gzip > "$file.tmp"
mv "$file.tmp" "$file"
echo "Backup saved: $file"

ls -1t "$BACKUP_DIR"/taskboard_*.sql.gz | tail -n +$((KEEP + 1)) | xargs -r rm --
