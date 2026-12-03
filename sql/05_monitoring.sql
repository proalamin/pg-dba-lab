\echo '--- 1. Database size ---'
SELECT pg_size_pretty(pg_database_size(current_database())) AS database_size;

\echo '--- 2. Biggest tables (data + indexes) ---'
SELECT relname AS table_name,
       pg_size_pretty(pg_total_relation_size(relid)) AS total_size,
       pg_size_pretty(pg_relation_size(relid))       AS table_only,
       pg_size_pretty(pg_indexes_size(relid))        AS indexes
FROM pg_catalog.pg_statio_user_tables
ORDER BY pg_total_relation_size(relid) DESC;

\echo '--- 3. Connections by state ---'
SELECT state, COUNT(*) AS connections
FROM pg_stat_activity
WHERE datname = current_database()
GROUP BY state;

\echo '--- 4. Cache hit ratio (should be above 99%) ---'
SELECT round(100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0), 2) AS cache_hit_percent
FROM pg_stat_database
WHERE datname = current_database();

\echo '--- 5. Index usage (idx_scan = 0 means the index may be unused) ---'
SELECT relname AS table_name, indexrelname AS index_name, idx_scan
FROM pg_stat_user_indexes
ORDER BY idx_scan ASC;

\echo '--- 6. Dead rows (tables that may need VACUUM) ---'
SELECT relname AS table_name, n_live_tup, n_dead_tup, last_autovacuum
FROM pg_stat_user_tables
ORDER BY n_dead_tup DESC;

\echo '--- 7. Queries running longer than 1 minute ---'
SELECT pid, now() - query_start AS running_for, state, left(query, 80) AS query
FROM pg_stat_activity
WHERE state <> 'idle'
  AND now() - query_start > interval '1 minute';
