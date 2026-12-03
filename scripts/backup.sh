#!/usr/bin/env bash

set -euo pipefail

DB_NAME="${DB_NAME:-dba_lab}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/pg_backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
STAMP="$(date +%Y%m%d_%H%M%S)"
FILE="$BACKUP_DIR/${DB_NAME}_${STAMP}.dump"

mkdir -p "$BACKUP_DIR"

echo "[$(date '+%F %T')] Backup started: $DB_NAME"

pg_dump -Fc -d "$DB_NAME" -f "$FILE"

if pg_restore --list "$FILE" > /dev/null; then
    echo "[$(date '+%F %T')] Backup OK: $FILE ($(du -h "$FILE" | cut -f1))"
else
    echo "[$(date '+%F %T')] ERROR: backup file is corrupt: $FILE" >&2
    exit 1
fi

find "$BACKUP_DIR" -name "${DB_NAME}_*.dump" -type f -mtime +"$RETENTION_DAYS" -print -delete
echo "[$(date '+%F %T')] Cleanup done (kept last $RETENTION_DAYS days)"
