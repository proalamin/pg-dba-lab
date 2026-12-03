# PostgreSQL DBA Lab

A hands-on PostgreSQL administration project: schema design, test data, query tuning with indexes, user access control, health monitoring, and automated backup with restore testing.

Tested on PostgreSQL 16 (Linux).

## What it covers

| Area | File |
|---|---|
| Schema design (tables, PK/FK, constraints, view, SQL function) | `sql/01_schema.sql` |
| Test data (50k customers, 200k orders, 600k order items) | `sql/02_seed.sql` |
| Index tuning with `EXPLAIN ANALYZE` (before / after) | `sql/03_indexes_explain.sql` |
| Roles and access control (`app_user`, `report_user`) | `sql/04_roles_security.sql` |
| Health monitoring (size, connections, cache hit, index usage, dead rows) | `sql/05_monitoring.sql` |
| Automated backup (`pg_dump`, verification, retention, cron) | `scripts/backup.sh` |
| Restore test (row counts compared with the original) | `scripts/restore_test.sh` |

## Run it

```bash
createdb dba_lab
psql -d dba_lab -f sql/01_schema.sql
psql -d dba_lab -f sql/02_seed.sql
psql -d dba_lab -f sql/03_indexes_explain.sql
psql -d dba_lab -f sql/04_roles_security.sql   # run as superuser
psql -d dba_lab -f sql/05_monitoring.sql

chmod +x scripts/*.sh
./scripts/backup.sh
./scripts/restore_test.sh
```

Daily backup at 02:00 with cron:

```
0 2 * * * /path/to/pg_dba_lab/scripts/backup.sh >> $HOME/pg_backups/backup.log 2>&1
```

## Results

Run `sql/03_indexes_explain.sql` and fill in your own numbers from the `Execution Time` line of each plan.

| Query | Before index | After index |
|---|---|---|
| `orders WHERE customer_id = 12345` | Seq Scan, 18.39 ms | Index Scan, 0.04 ms |
| `orders WHERE order_date` in one month | Seq Scan, 12.30 ms | Index Scan, 1.48 ms |

Backup: database size 91 MB, dump file size 8.4 MB. Restore test: PASSED (row counts compared for all 4 tables).

## Notes

- Passwords in `04_roles_security.sql` are placeholders. Change them.
- Keep real passwords in `~/.pgpass`, never inside scripts.
