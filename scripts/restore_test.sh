#!/usr/bin/env bash

set -euo pipefail

DB_NAME="${DB_NAME:-dba_lab}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/pg_backups}"
TEST_DB="${DB_NAME}_restore_test"
FILE="${1:-$(ls -t "$BACKUP_DIR"/${DB_NAME}_*.dump | head -n 1)}"

echo "Restoring $FILE into temporary database $TEST_DB"

dropdb --if-exists "$TEST_DB"
createdb "$TEST_DB"
pg_restore --no-owner -d "$TEST_DB" "$FILE"

for t in customers products orders order_items; do
    a=$(psql -At -d "$DB_NAME" -c "SELECT COUNT(*) FROM $t")
    b=$(psql -At -d "$TEST_DB" -c "SELECT COUNT(*) FROM $t")
    if [ "$a" = "$b" ]; then
        echo "  $t: $a rows - match"
    else
        echo "  $t: original=$a restored=$b - MISMATCH" >&2
        dropdb "$TEST_DB"
        exit 1
    fi
done

dropdb "$TEST_DB"
echo "Restore test PASSED"
